/// The declarative spec behind one `zfa make dynamic_ui` step.
///
/// A consumer describes a `zuraffa_ui` v8 screen as a JSON node tree; this
/// class normalizes it into a [UiScreenDocument] wire map with a
/// **deterministic `contractId` on every node** (an explicit `contractId`
/// wins, otherwise the id is the parent's id plus the node's stable key).
/// The same input always produces byte-identical output (zuraffa_codegen#637).
library;

import 'dart:convert';

import '../../core/errors/zfa_misuse_error.dart';

/// One declarative dynamic-UI screen.
class DynamicUiSpec {
  /// Creates a spec.
  ///
  /// [root] is the declarative node tree: every node is a JSON object with a
  /// `nodeType`, an optional `key` (the stable path segment used to derive a
  /// `contractId`) and an optional explicit `contractId`. Child nodes live
  /// under `children` (a list) or any key whose value is a node object or a
  /// list of node objects.
  const DynamicUiSpec({
    required this.screenId,
    required this.title,
    required this.directory,
    required this.root,
    this.schemaVersion = writerSchemaVersion,
    this.initialLocalParams = const {},
    this.registryClassName,
  });

  /// The document protocol version this generator writes.
  static const writerSchemaVersion = 8;

  /// The document's principal key, e.g. `agent.workspace`.
  final String screenId;

  /// The human-readable screen title.
  final String title;

  /// The package-relative directory the screen JSON and codec registry are
  /// written to, e.g. `lib/src/presentation/dynamic_ui`.
  final String directory;

  /// The declarative root node.
  final Map<String, Object?> root;

  /// The document protocol version.
  final int schemaVersion;

  /// Initial local UI state handed to binding resolvers.
  final Map<String, Object?> initialLocalParams;

  /// The codec registry class name, defaulting to `<ScreenId>UiCodecRegistry`.
  final String? registryClassName;

  /// The file stem every artifact of this screen shares.
  String get fileStem =>
      screenId.replaceAll(RegExp('[^A-Za-z0-9]+'), '_').toLowerCase();

  /// The screen document path.
  String get screenPath => '$directory/${fileStem}_screen.json';

  /// The codec registry path.
  String get registryPath => '$directory/${fileStem}_ui_codec_registry.dart';

  /// A Dart class identifier: a letter or underscore, then letters, digits or
  /// underscores — the same shape the make step validates for `registryClass`.
  static final RegExp _registryIdentifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');

  /// The codec registry class name.
  ///
  /// Throws a [ZfaMisuseError] when the resolved name is not a valid Dart class
  /// identifier: emitting one would produce a class that does not compile
  /// (zuraffa_codegen#2156).
  String get registryClass {
    final override = registryClassName;
    final base = _pascal(fileStem);
    // A digit-leading screen id would otherwise emit invalid Dart
    // (`9livesUiCodecRegistry`); prefix a non-letter stem with `Screen`.
    final safe = RegExp('^[A-Za-z_]').hasMatch(base) ? base : 'Screen$base';
    final name = override ?? '${safe}UiCodecRegistry';
    if (!_registryIdentifier.hasMatch(name)) {
      throw ZfaMisuseError(
        'dynamic_ui registryClass "$name" is not a valid Dart class identifier',
        fixHint:
            'pass a registryClassName of letters, digits and underscores '
            '(not starting with a digit), or drop the override to take the '
            'derived name',
      );
    }
    return name;
  }

  /// The normalized UiScreenDocument wire map.
  ///
  /// Throws a [FormatException] on a node without a `nodeType` or a duplicated
  /// `contractId`; the CLI converts that into a usage error.
  Map<String, Object?> document() {
    final normalized = _normalizeNode(
      root,
      parentContractId: screenId,
      key: _segmentOf(root, 'root'),
    );
    final ids = <String>[];
    _collectContractIds(normalized, ids);
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) {
        throw FormatException(
          'dynamic_ui "$screenId" declares contractId "$id" more than once',
        );
      }
    }
    return <String, Object?>{
      'screenId': screenId,
      'title': title,
      'schemaVersion': schemaVersion,
      'root': normalized,
      'initialLocalParams': initialLocalParams,
    };
  }

  /// The documented JSON text, pretty-printed with a trailing newline.
  String screenJson() =>
      '${const JsonEncoder.withIndent('  ').convert(document())}\n';

  /// `contractId → nodeType`, in document order.
  Map<String, String> codecs() {
    final entries = <String, String>{};
    void walk(Object? node) {
      if (node is! Map) return;
      final contractId = node['contractId'];
      final nodeType = node['nodeType'];
      if (contractId is String && nodeType is String) {
        entries[contractId] = nodeType;
      }
      for (final value in node.values) {
        if (value is List) {
          for (final item in value) {
            walk(item);
          }
        } else {
          walk(value);
        }
      }
    }

    walk(document()['root']);
    return entries;
  }

  Map<String, Object?> _normalizeNode(
    Map<String, Object?> node, {
    required String parentContractId,
    required String key,
  }) {
    final nodeType = node['nodeType'];
    if (nodeType is! String || nodeType.trim().isEmpty) {
      throw const FormatException(
        'every dynamic_ui node must declare a non-empty "nodeType"',
      );
    }
    final rawContractId = node['contractId'];
    final explicit = rawContractId is String ? rawContractId.trim() : '';
    final contractId = explicit.isNotEmpty
        ? explicit
        : '$parentContractId.$key';

    final normalized = <String, Object?>{};
    final occurrences = <String, int>{};
    for (final entry in node.entries) {
      // `key` is generator-only: it shapes the contractId path and is never
      // part of the document.
      if (entry.key == 'key') continue;
      final value = entry.value;
      if (entry.key == 'contractId') {
        normalized['contractId'] = contractId;
        continue;
      }
      if (_isNode(value)) {
        normalized[entry.key] = _normalizeNode(
          _asNode(value),
          parentContractId: contractId,
          key: _segmentOf(_asNode(value), entry.key),
        );
      } else if (value is List && value.any(_isNode)) {
        normalized[entry.key] = _normalizeList(
          value,
          parentContractId: contractId,
          parentNodeType: nodeType,
          slot: entry.key,
          occurrences: occurrences,
        );
      } else {
        normalized[entry.key] = value;
      }
    }
    _applyRequiredDefaults(normalized, nodeType, contractId);
    normalized['contractId'] = contractId;
    return normalized;
  }

  /// The layout node types: every one carries a required `children` list.
  static const Set<String> _layoutNodeTypes = {
    'zfa_column_node',
    'zfa_row_node',
    'zfa_stack_node',
    'zfa_grid_node',
    'zfa_card_node',
    'zfa_scroll_node',
    'zfa_responsive_scaffold_node',
  };

  /// Fills the fields the v8 boundary parser requires on a known node type.
  ///
  /// The declarative tree may omit a required field that has an obvious
  /// default (`children` / `items` are empty, an interactive node is
  /// enabled); without it the emitted document is silently invalid
  /// (zuraffa_codegen#648). A field with no safe default is refused here,
  /// where the CLI can report the node, instead of at the consumer's parser.
  /// Unknown node types pass through untouched.
  static void _applyRequiredDefaults(
    Map<String, Object?> node,
    String nodeType,
    String contractId,
  ) {
    if (_layoutNodeTypes.contains(nodeType)) {
      _defaultList(node, 'children', nodeType, contractId);
    } else if (nodeType == 'interactive_ui_node') {
      final enabled = node['enabled'];
      if (enabled == null) {
        node['enabled'] = true;
      } else if (enabled is! bool) {
        throw FormatException(
          '$nodeType "$contractId" "enabled" must be a bool, '
          'got ${enabled.runtimeType}',
        );
      }
    } else if (nodeType == 'collection_ui_node') {
      _defaultList(node, 'items', nodeType, contractId);
    } else if (nodeType == 'slot_ui_node') {
      if (node['slotName'] is! String) {
        throw FormatException(
          '$nodeType "$contractId" must declare a string "slotName", '
          'got ${node['slotName'].runtimeType}',
        );
      }
    } else if (nodeType == 'async_boundary_ui_node') {
      if (node['bind'] is! String) {
        throw FormatException(
          '$nodeType "$contractId" must declare a string "bind", '
          'got ${node['bind'].runtimeType}',
        );
      }
    }
  }

  /// Defaults [node]'s required list field [field] to an empty list, refusing
  /// a present value that is not a list.
  static void _defaultList(
    Map<String, Object?> node,
    String field,
    String nodeType,
    String contractId,
  ) {
    final value = node[field];
    if (value == null) {
      node[field] = <Object?>[];
    } else if (value is! List) {
      throw FormatException(
        '$nodeType "$contractId" "$field" must be a list, '
        'got ${value.runtimeType}',
      );
    }
  }

  /// Normalizes one node list, wrapping an expanding interactive child of a
  /// row in a flexed column.
  ///
  /// A `Row` hands its non-flex children an unbounded main-axis width, and
  /// `layoutChildren` reads `flex` only off a [LayoutUiNode] child, so an
  /// input or slider placed directly under a row asserts with
  /// `BoxConstraints forces an infinite width`. The wrapper is the documented
  /// spec-level workaround, defaulted here so a valid document also lays out
  /// (zuraffa_codegen#648).
  List<Object?> _normalizeList(
    List<Object?> items, {
    required String parentContractId,
    required String parentNodeType,
    required String slot,
    required Map<String, int> occurrences,
  }) {
    final normalized = <Object?>[];
    for (final item in items) {
      if (!_isNode(item)) {
        normalized.add(item);
        continue;
      }
      final node = _asNode(item);
      final key = _childKey(node, slot, occurrences);
      if (_needsFlexBox(node, parentNodeType: parentNodeType, slot: slot)) {
        normalized.add(
          _normalizeNode(
            {
              'nodeType': 'zfa_column_node',
              'key': '$key.flex',
              'flex': 1,
              'children': [node],
            },
            parentContractId: parentContractId,
            key: '$key.flex',
          ),
        );
      } else {
        normalized.add(
          _normalizeNode(node, parentContractId: parentContractId, key: key),
        );
      }
    }
    return normalized;
  }

  /// The interactive renderers that expand along their parent's main axis.
  static const Set<String> _expandingInteractiveTypes = {'input', 'slider'};

  /// Whether [node] needs the flexed-column wrapper under its parent.
  static bool _needsFlexBox(
    Map<String, Object?> node, {
    required String parentNodeType,
    required String slot,
  }) =>
      parentNodeType == 'zfa_row_node' &&
      slot == 'children' &&
      node['nodeType'] == 'interactive_ui_node' &&
      _expandingInteractiveTypes.contains(node['interactiveType']);

  /// The stable path segment of one list child.
  ///
  /// An explicit `key` wins; otherwise the segment is the node type, with a
  /// `-<n>` suffix from the second occurrence on, so reordering two identical
  /// siblings still yields the same ids.
  static String _childKey(
    Map<String, Object?> node,
    String slot,
    Map<String, int> occurrences,
  ) {
    final explicit = node['key'];
    if (explicit is String && explicit.trim().isNotEmpty) {
      return explicit.trim();
    }
    final base = '$slot.${_kebab('${node['nodeType']}')}';
    final index = occurrences.update(
      base,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return index == 1 ? base : '$base-$index';
  }

  /// The path segment one node contributes: its explicit `key`, else
  /// [fallback].
  static String _segmentOf(Map<String, Object?> node, String fallback) {
    final key = node['key'];
    return key is String && key.trim().isNotEmpty ? key.trim() : fallback;
  }

  static bool _isNode(Object? value) =>
      value is Map && value['nodeType'] is String;

  static Map<String, Object?> _asNode(Object? value) =>
      Map<String, Object?>.from(value! as Map);

  static void _collectContractIds(Object? node, List<String> ids) {
    if (node is! Map) return;
    // Only real nodes carry an id: an opaque data map is copied verbatim and
    // its `contractId` key is plain data, never a node identity.
    if (node['nodeType'] is String) {
      final contractId = node['contractId'];
      if (contractId is String) ids.add(contractId);
    }
    for (final value in node.values) {
      if (value is List) {
        for (final item in value) {
          _collectContractIds(item, ids);
        }
      } else {
        _collectContractIds(value, ids);
      }
    }
  }

  static String _kebab(String value) =>
      value.replaceAll(RegExp('[^A-Za-z0-9]+'), '-').toLowerCase();

  static String _pascal(String value) => value
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join();
}
