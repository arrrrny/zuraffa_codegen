/// The `ZFA008` UI/store contract-skew audit (issues #70, #737, #838).
///
/// [BoundaryHygieneAuditor] proves one Dart file at a time, but a dynamic-UI
/// screen is a contract spread over three artifacts that must agree:
///
///  * the `UiScreenDocument` JSON (`*_screen.json`) the `dynamic_ui` plugin
///    emits: every node carries a `contractId` selector and binding URIs
///    (`store:<Entity>/<key>/<pointer>`, `store-query:<Entity>?…`,
///    `ui:<pointer>`, `domain:<pointer>` — the grammar `zuraffa_ui`'s
///    `ZfaBindingUri` parses);
///  * the codec registry (`*_ui_codec_registry.dart`) emitted beside it,
///    mapping every rendered `contractId` to its node type;
///  * the application models those URIs address: `@ZorphyEntity` principal
///    types and their fields (the static shape of `ZfaTypeRegistry`'s
///    descriptors), and `@ZorphyState` fields for `domain:` pointers.
///
/// Skew is a disagreement *between* those artifacts, so this audit owns the
/// tree-level reading: a binding that names an entity, field or local param
/// the tree never declares, an unknown scheme, a duplicated or missing
/// `contractId`, or a registry entry the document does not render. A tree with
/// no screen document finds nothing.
///
/// Pointers are checked at their root segment only: `/orders/items/price`
/// proves `orders` is a declared field, not that `items.price` exists below
/// it. Nested resolution is the runtime `ZfaBindingResolver`'s job, against
/// the registered descriptor it has and this audit does not.
library;

import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

/// One `ZFA008` finding: the repo-relative [path] it is attributed to and the
/// [message] naming the disagreement.
typedef ContractSkewFinding = ({String path, String message});

/// Audits [root] for UI/store contract skew.
final class ContractSkewAudit {
  /// Creates the audit over [root].
  const ContractSkewAudit({required this.root});

  /// The tree root to audit.
  final String root;

  /// Generated builder output: not hand-written, and not a contract source.
  static final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

  /// The node fields whose value is a binding URI.
  static const List<String> _bindingFields = <String>['bind', 'compareAtBind'];

  /// Every skew finding in the tree, sorted by `(path, message)`.
  List<ContractSkewFinding> findings() {
    final screens = _screenFiles();
    if (screens.isEmpty) return const [];
    final models = _ModelIndex.scan(root);
    final out = <ContractSkewFinding>[];
    for (final screen in screens) {
      _auditScreen(screen, models, out);
    }
    out.sort((a, b) {
      final byPath = a.path.compareTo(b.path);
      return byPath != 0 ? byPath : a.message.compareTo(b.message);
    });
    return List.unmodifiable(out);
  }

  /// The `*_screen.json` documents under `lib/`, sorted.
  List<File> _screenFiles() {
    final lib = Directory(p.join(root, 'lib'));
    if (!lib.existsSync()) return const [];
    final files =
        lib
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('_screen.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  void _auditScreen(
    File file,
    _ModelIndex models,
    List<ContractSkewFinding> out,
  ) {
    final path = _relative(root, file.path);
    final Object? decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } on FormatException {
      out.add((path: path, message: 'the screen document is not valid JSON'));
      return;
    }
    if (decoded is! Map<String, Object?>) {
      out.add((
        path: path,
        message: 'the screen document is not a JSON object',
      ));
      return;
    }
    final params = decoded['initialLocalParams'];
    final localParams = params is Map
        ? params.keys.map((key) => '$key').toSet()
        : const <String>{};
    final contractIds = <String>{};
    _walkNodes(decoded, (node) {
      final contractId = node['contractId'];
      if (contractId is! String || contractId.isEmpty) {
        out.add((
          path: path,
          message: 'a node declares no non-empty contractId',
        ));
      } else if (!contractIds.add(contractId)) {
        out.add((
          path: path,
          message: 'contractId "$contractId" is declared more than once',
        ));
      }
      for (final field in _bindingFields) {
        final binding = node[field];
        if (binding is String && binding.isNotEmpty) {
          _auditBinding(path, binding, models, localParams, out);
        }
      }
    });
    _auditCodecRegistry(file, path, contractIds, out);
  }

  /// Visits every real node (a map carrying a string `nodeType`).
  void _walkNodes(Object? node, void Function(Map<String, Object?>) visit) {
    if (node is! Map) return;
    if (node['nodeType'] is String) visit(node.cast<String, Object?>());
    for (final value in node.values) {
      if (value is List) {
        for (final item in value) {
          _walkNodes(item, visit);
        }
      } else {
        _walkNodes(value, visit);
      }
    }
  }

  void _auditBinding(
    String path,
    String binding,
    _ModelIndex models,
    Set<String> localParams,
    List<ContractSkewFinding> out,
  ) {
    final colon = binding.indexOf(':');
    if (colon <= 0) {
      out.add((path: path, message: 'binding "$binding" has no scheme'));
      return;
    }
    final scheme = binding.substring(0, colon);
    final rest = binding.substring(colon + 1);
    switch (scheme) {
      case 'store':
      case 'store-query':
        final head = rest.split('?').first;
        final segments = head.split('/');
        final entity = _decode(segments.first);
        if (entity == null || entity.isEmpty) {
          out.add((
            path: path,
            message: 'binding "$binding" has no entity type',
          ));
          return;
        }
        final fields = models.entities[entity];
        if (fields == null) {
          out.add((
            path: path,
            message:
                'binding "$binding" names entity "$entity", which the tree '
                'never declares as a @ZorphyEntity',
          ));
          return;
        }
        if (scheme != 'store') return;
        if (segments.length < 2 || segments[1].isEmpty) {
          out.add((
            path: path,
            message: 'binding "$binding" has no principal key',
          ));
          return;
        }
        final pointer = segments.skip(2).where((s) => s.isNotEmpty);
        if (pointer.isEmpty) return;
        final field = _decode(pointer.first);
        if (field == null) {
          out.add((
            path: path,
            message:
                'binding "$binding" has a pointer segment that is not '
                'valid percent-encoded text',
          ));
        } else if (!fields.contains(field)) {
          out.add((
            path: path,
            message:
                'binding "$binding" addresses "$entity.$field", which '
                '@ZorphyEntity $entity does not declare',
          ));
        }
      case 'domain':
        final segments = _pointerSegments(rest);
        if (segments.isEmpty) return;
        if (!models.stateFields.contains(segments.first)) {
          out.add((
            path: path,
            message:
                'binding "$binding" addresses state "${segments.first}", '
                'which no @ZorphyState in the tree declares',
          ));
        }
      case 'ui':
        final segments = _pointerSegments(rest);
        if (segments.isEmpty) return;
        if (!localParams.contains(segments.first)) {
          out.add((
            path: path,
            message:
                'binding "$binding" addresses local UI state '
                '"${segments.first}", which the document\'s '
                'initialLocalParams does not declare',
          ));
        }
      default:
        out.add((
          path: path,
          message: 'binding "$binding" uses unknown scheme "$scheme"',
        ));
    }
  }

  /// Cross-checks the codec registry beside [screen], when one exists.
  ///
  /// The registry is emitted with the document by the same plugin, so the two
  /// sets must be equal: a registry entry the document never renders is a
  /// dead codec, and a rendered node with no codec cannot be resolved.
  void _auditCodecRegistry(
    File screen,
    String path,
    Set<String> contractIds,
    List<ContractSkewFinding> out,
  ) {
    final stem = p.basenameWithoutExtension(screen.path);
    const suffix = '_screen';
    if (!stem.endsWith(suffix)) return;
    final registry = File(
      p.join(
        screen.parent.path,
        '${stem.substring(0, stem.length - suffix.length)}'
        '_ui_codec_registry.dart',
      ),
    );
    if (!registry.existsSync()) return;
    final codecs = _codecKeys(registry);
    if (codecs == null) {
      out.add((
        path: path,
        message:
            'the codec registry beside the screen declares no literal '
            '"codecs" map',
      ));
      return;
    }
    for (final key in codecs.difference(contractIds)) {
      out.add((
        path: path,
        message:
            'the codec registry declares "$key", which the screen '
            'document never renders',
      ));
    }
    for (final key in contractIds.difference(codecs)) {
      out.add((
        path: path,
        message:
            'the screen renders "$key", which the codec registry does '
            'not declare',
      ));
    }
  }

  /// The `contractId` keys of the `codecs` map literal in [registry], or
  /// `null` when the file declares none.
  Set<String>? _codecKeys(File registry) {
    final unit = parseString(
      content: registry.readAsStringSync(),
      path: registry.path,
      throwIfDiagnostics: false,
    ).unit;
    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      for (final member
          in declaration.body.members.whereType<FieldDeclaration>()) {
        if (member.fields.variables.any((v) => v.name.lexeme != 'codecs')) {
          continue;
        }
        final initializer = member.fields.variables.first.initializer;
        if (initializer is! SetOrMapLiteral || initializer.isSet) continue;
        final keys = <String>{};
        var literal = true;
        for (final element in initializer.elements) {
          if (element is! MapLiteralEntry || element.key is! StringLiteral) {
            literal = false;
            continue;
          }
          keys.add((element.key as StringLiteral).stringValue ?? '');
        }
        if (literal) return keys;
      }
    }
    return null;
  }

  /// The non-empty segments of a JSON Pointer, leading `/` optional.
  static List<String> _pointerSegments(String pointer) {
    if (pointer.isEmpty) return const [];
    final normalized = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    return normalized
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList();
  }

  /// Percent-decodes [segment], or `null` when it is not valid encoding.
  ///
  /// [Uri.decodeComponent] reports invalid escapes as `ArgumentError` and
  /// invalid UTF-8 byte sequences (`%FF`, `%C3`) as `FormatException`; both
  /// mean the same thing here, and neither may escape `findings()`.
  static String? _decode(String segment) {
    try {
      return Uri.decodeComponent(segment);
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    }
  }

  static String _relative(String root, String path) =>
      p.relative(path, from: root).replaceAll(r'\', '/');
}

/// The static shape of the app's zorphy models: `@ZorphyEntity` principal
/// types and their fields, plus every `@ZorphyState` field.
final class _ModelIndex {
  const _ModelIndex({required this.entities, required this.stateFields});

  /// Entity type name → its declared field names.
  final Map<String, Set<String>> entities;

  /// Every field name declared by a `@ZorphyState` class in the tree.
  final Set<String> stateFields;

  static _ModelIndex scan(String root) {
    final entities = <String, Set<String>>{};
    final stateFields = <String>{};
    final lib = Directory(p.join(root, 'lib'));
    if (lib.existsSync()) {
      final files =
          lib
              .listSync(recursive: true)
              .whereType<File>()
              .where(
                (file) =>
                    file.path.endsWith('.dart') &&
                    !ContractSkewAudit._generatedPart.hasMatch(file.path),
              )
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final unit = parseString(
          content: file.readAsStringSync(),
          path: file.path,
          throwIfDiagnostics: false,
        ).unit;
        for (final declaration
            in unit.declarations.whereType<ClassDeclaration>()) {
          final isEntity = _hasAnnotation(declaration, 'ZorphyEntity');
          final isState = _hasAnnotation(declaration, 'ZorphyState');
          if (!isEntity && !isState) continue;
          final name = declaration.namePart.typeName.lexeme.replaceFirst(
            RegExp(r'^\$'),
            '',
          );
          final fields = _fieldsOf(declaration);
          if (isEntity) {
            (entities[name] ??= <String>{}).addAll(fields);
          }
          if (isState) stateFields.addAll(fields);
        }
      }
    }
    return _ModelIndex(entities: entities, stateFields: stateFields);
  }

  static bool _hasAnnotation(ClassDeclaration declaration, String name) =>
      declaration.metadata.any((annotation) {
        final written = annotation.name.toString();
        return written == name || written.endsWith('.$name');
      });

  static Set<String> _fieldsOf(ClassDeclaration declaration) {
    final fields = <String>{};
    for (final member in declaration.body.members) {
      if (member is FieldDeclaration) {
        for (final variable in member.fields.variables) {
          fields.add(variable.name.lexeme);
        }
      } else if (member is MethodDeclaration && member.isGetter) {
        fields.add(member.name.lexeme);
      }
    }
    return fields;
  }
}
