/// The declarative spec behind one `zfa make dynamic_ui` step.
///
/// A consumer describes a `zuraffa_ui` v8 screen as a JSON node tree; this
/// class normalizes it into a [UiScreenDocument] wire map with a
/// **deterministic `contractId` on every node** (an explicit `contractId`
/// wins, otherwise the id is the parent's id plus the node's stable key).
/// The same input always produces byte-identical output (zuraffa_codegen#637).
library;

import 'dart:convert';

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

  /// The codec registry class name.
  String get registryClass {
    final override = registryClassName;
    if (override != null) return override;
    final base = _pascal(fileStem);
    // A digit-leading screen id would otherwise emit invalid Dart
    // (`9livesUiCodecRegistry`); prefix a non-letter stem with `Screen`.
    final safe = RegExp('^[A-Za-z_]').hasMatch(base) ? base : 'Screen$base';
    return '${safe}UiCodecRegistry';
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
        normalized[entry.key] = [
          for (final item in value)
            if (_isNode(item))
              _normalizeNode(
                _asNode(item),
                parentContractId: contractId,
                key: _childKey(_asNode(item), entry.key, occurrences),
              )
            else
              item,
        ];
      } else {
        normalized[entry.key] = value;
      }
    }
    normalized['contractId'] = contractId;
    return normalized;
  }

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
