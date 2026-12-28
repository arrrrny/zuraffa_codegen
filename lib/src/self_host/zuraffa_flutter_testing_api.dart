part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingApi on ZuraffaFlutterTestingEmitter {
  /// The E2E facade's part bodies in emission order (issue #1865), grouped so
  /// that flattening them reproduces the pre-split single library's builder
  /// order exactly — the losslessness reference.
  List<({String name, List<Spec> specs})> get apiPartGroups => [
    (
      name: 'zfa_e2e_driver_model.dart',
      specs: [_rectClass(), _nodeClass(), _treeDiffClass()],
    ),
    (
      name: 'zfa_e2e_driver_errors.dart',
      specs: [
        _timeoutClass(),
        _protocolErrorClass(),
        _unavailableClass(),
        _failureClass(),
      ],
    ),
    (
      name: 'zfa_e2e_driver_store.dart',
      specs: [_storeClass(), _uiInterface(), _driverInterface()],
    ),
    (
      name: 'zfa_e2e_driver_channel.dart',
      specs: [
        _channelDriver(),
        _extensionUiClass(),
        _numberHelper(),
        _textOfHelper(),
        _sameNodeHelper(),
        _stringListHelper(),
      ],
    ),
  ];

  /// The reassembled single E2E facade source from [apiPartGroups] (issue
  /// #1865) — must equal the pre-split single facade byte-for-byte.
  String apiSingleSource(String coreVersion) {
    final imports = <Directive>[
      Directive.import('dart:async'),
      Directive.import('package:zuraffa_core/zuraffa_core.dart'),
    ];
    final bodies = <Spec>[for (final group in apiPartGroups) ...group.specs];
    return _file(coreVersion, _library(imports, bodies));
  }

  /// The `zfa_e2e_driver.dart` facade split into a parent plus part siblings
  /// (issue #1865): every emitted part is <=600 LOC and the reassembled single
  /// library is byte-identical to the pre-split facade. The groups partition
  /// the emitter's builder order, so reassembling the parts in parent order
  /// reproduces the original single file exactly.
  Map<String, String> _apiFiles(String coreVersion) {
    const parent = 'lib/src/testing/zfa_e2e_driver.dart';
    final imports = <Directive>[
      Directive.import('dart:async'),
      Directive.import('package:zuraffa_core/zuraffa_core.dart'),
    ];
    final groups = <String, List<Spec>>{
      for (final group in apiPartGroups) group.name: group.specs,
    };
    final parentLibrary = Library((lib) {
      lib.directives.addAll(imports);
      lib.directives.addAll([
        for (final name in groups.keys) Directive.part(name),
      ]);
    });
    final files = <String, String>{parent: _file(coreVersion, parentLibrary)};
    for (final entry in groups.entries) {
      files['lib/src/testing/${entry.key}'] =
          "part of 'zfa_e2e_driver.dart';\n\n"
          '${CodeBuilderFactory.emit(_library(const <Directive>[], entry.value))}';
    }
    return files;
  }

  Class _rectClass() => _finalClass(
    'ZfaE2eRect',
    docs: ['/// One rectangle in logical pixels, as the UI tree reports it.'],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('left', required: true),
          _thisNamed('top', required: true),
          _thisNamed('width', required: true),
          _thisNamed('height', required: true),
        ],
      ),
    ],
    fields: [
      _field('left', 'double', docs: ['/// The left edge.']),
      _field('top', 'double', docs: ['/// The top edge.']),
      _field('width', 'double', docs: ['/// The width.']),
      _field('height', 'double', docs: ['/// The height.']),
    ],
    methods: [
      // Lenient by design (never rejects; the zero-rectangle fallback is the
      // documented behavior), so a strict/tolerant mode cannot change the
      // result — the mode parameter is dropped rather than left dead (review
      // finding 1: "honor the mode or drop the parameter").
      _method(
        'fromWire',
        static: true,
        returns: 'ZorphyBoundaryResult<ZfaE2eRect>',
        required: [_positional('json', 'Object?')],
        docs: [
          '/// Strict Zorro wire codec. Accepts the map form or the array form; '
              'the legacy zero-rectangle fallback on malformed input is preserved.',
        ],
        body: r'''
    if (json is Map<String, Object?>) {
      return BoundaryOk<ZfaE2eRect>(
        ZfaE2eRect(
          left: _number(json['left']),
          top: _number(json['top']),
          width: _number(json['width']),
          height: _number(json['height']),
        ),
      );
    }
    if (json is List<Object?> && json.length >= 4) {
      return BoundaryOk<ZfaE2eRect>(
        ZfaE2eRect(
          left: _number(json[0]),
          top: _number(json[1]),
          width: _number(json[2]),
          height: _number(json[3]),
        ),
      );
    }
    return BoundaryOk<ZfaE2eRect>(
      const ZfaE2eRect(left: 0, top: 0, width: 0, height: 0),
    );''',
      ),
      _method(
        'toWire',
        returns: 'Map<String, Object?>',
        docs: ['/// The wire form.'],
        body: r'''
    return <String, Object?>{
      'left': left,
      'top': top,
      'width': width,
      'height': height,
    };''',
      ),
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""    return 'ZfaE2eRect($left, $top, $width x $height)';""",
      ),
    ],
  );

  Class _nodeClass() => _finalClass(
    'ZfaE2eNode',
    docs: ['/// One contract-addressed node of the live UI tree.'],
    constructors: [
      _constructor(
        constant: true,
        required: [_thisNamed('contractId', required: true)],
        optional: [
          _thisNamed('text'),
          _thisNamed('value'),
          _thisNamed('enabled', defaultTo: 'true'),
          _thisNamed('visible', defaultTo: 'true'),
          _thisNamed('bounds'),
          _thisNamed('children', defaultTo: 'const <ZfaE2eNode>[]'),
        ],
      ),
    ],
    fields: [
      _field(
        'contractId',
        'String',
        docs: ['/// The stable contract id the app addresses this node by.'],
      ),
      _field(
        'text',
        'String?',
        docs: ['/// The resolved text, when the node renders one.'],
      ),
      _field(
        'value',
        'Object?',
        docs: ['/// The resolved value, when the node carries one.'],
      ),
      _field(
        'enabled',
        'bool',
        docs: ['/// Whether the node accepts interaction.'],
      ),
      _field('visible', 'bool', docs: ['/// Whether the node is on screen.']),
      _field(
        'bounds',
        'ZfaE2eRect?',
        docs: ['/// The node\'s bounds, when the backend reports them.'],
      ),
      _field(
        'children',
        'List<ZfaE2eNode>',
        docs: ['/// The child nodes, in tree order.'],
      ),
    ],
    methods: [
      _method(
        'flattened',
        getter: true,
        syncStar: true,
        returns: 'Iterable<ZfaE2eNode>',
        docs: [
          '/// Every node of this subtree, depth first, this one included.',
        ],
        body: r'''
    yield this;
    for (final child in children) {
      yield* child.flattened;
    }''',
      ),
      _method(
        'find',
        returns: 'ZfaE2eNode?',
        required: [_positional('contractId', 'String')],
        docs: ['/// The node carrying [contractId], or `null`.'],
        body: r'''
    for (final node in flattened) {
      if (node.contractId == contractId) return node;
    }
    return null;''',
      ),
      // Lenient by design (never rejects; the legacy fallbacks are documented),
      // so mode cannot change the result — dropped rather than left dead
      // (review finding 1). `fallbackId` stays: it is behavior.
      _method(
        'fromWire',
        static: true,
        returns: 'ZorphyBoundaryResult<ZfaE2eNode>',
        required: [_positional('json', 'Object?')],
        optional: [_named('fallbackId', 'String', defaultTo: "''")],
        docs: [
          '/// Strict Zorro wire codec. Decodes the recursive tree, preserving '
              'the legacy fallbacks: a child map key becomes its `fallbackId`, '
              'malformed bounds fall back to a zero rectangle, and an absent '
              '`bounds` stays `null`.',
        ],
        body: r'''
    if (json is! Map<String, Object?>) {
      return BoundaryOk<ZfaE2eNode>(ZfaE2eNode(contractId: fallbackId));
    }
    final declared = json['contractId'];
    final rawChildren = json['children'];
    final children = <ZfaE2eNode>[];
    if (rawChildren is List<Object?>) {
      for (final child in rawChildren) {
        children.add(ZfaE2eNode.fromWire(child).getOrThrow());
      }
    } else if (rawChildren is Map<String, Object?>) {
      for (final entry in rawChildren.entries) {
        children.add(
          ZfaE2eNode.fromWire(entry.value, fallbackId: entry.key).getOrThrow(),
        );
      }
    }
    final rawBounds = json['bounds'];
    return BoundaryOk<ZfaE2eNode>(
      ZfaE2eNode(
        contractId: declared is String && declared.isNotEmpty
            ? declared
            : fallbackId,
        text: _textOf(json),
        value: json['value'],
        enabled: json['enabled'] != false,
        visible: json['visible'] != false,
        bounds: rawBounds == null ? null : ZfaE2eRect.fromWire(rawBounds).getOrThrow(),
        children: children,
      ),
    );''',
      ),
      _method(
        'toWire',
        returns: 'Map<String, Object?>',
        docs: ['/// The wire form.'],
        body: r'''
    return <String, Object?>{
      'contractId': contractId,
      if (text != null) 'text': text,
      if (value != null) 'value': value,
      'enabled': enabled,
      'visible': visible,
      if (bounds != null) 'bounds': bounds!.toWire(),
      if (children.isNotEmpty)
        'children': <Object?>[for (final child in children) child.toWire()],
    };''',
      ),
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""    return 'ZfaE2eNode($contractId, text: $text)';""",
      ),
    ],
  );

  Class _treeDiffClass() => _finalClass(
    'ZfaE2eTreeDiff',
    docs: [
      '/// The structural difference between two UI trees, by contract id.',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('added', required: true),
          _thisNamed('removed', required: true),
          _thisNamed('changed', required: true),
        ],
      ),
      _constructor(
        name: 'between',
        factory: true,
        required: [
          _positional('before', 'ZfaE2eNode'),
          _positional('after', 'ZfaE2eNode'),
        ],
        body: r'''
    final beforeById = <String, ZfaE2eNode>{
      for (final node in before.flattened) node.contractId: node,
    };
    final afterById = <String, ZfaE2eNode>{
      for (final node in after.flattened) node.contractId: node,
    };
    final added = <String>[
      for (final id in afterById.keys)
        if (!beforeById.containsKey(id)) id,
    ]..sort();
    final removed = <String>[
      for (final id in beforeById.keys)
        if (!afterById.containsKey(id)) id,
    ]..sort();
    final changed = <String>[];
    for (final entry in afterById.entries) {
      final previous = beforeById[entry.key];
      if (previous == null) continue;
      if (!_sameZfaE2eNode(previous, entry.value)) {
        changed.add(entry.key);
      }
    }
    changed.sort();
    return ZfaE2eTreeDiff(
      added: added,
      removed: removed,
      changed: changed,
    );''',
      ),
    ],
    fields: [
      _field(
        'added',
        'List<String>',
        docs: ['/// The contract ids present only in the newer tree.'],
      ),
      _field(
        'removed',
        'List<String>',
        docs: ['/// The contract ids present only in the older tree.'],
      ),
      _field(
        'changed',
        'List<String>',
        docs: [
          '/// The contract ids present in both whose resolved state moved.',
        ],
      ),
    ],
    methods: [
      _method(
        'isEmpty',
        returns: 'bool',
        docs: ['/// Whether the two trees are structurally equal.'],
        body: '    return added.isEmpty && removed.isEmpty && changed.isEmpty;',
      ),
      _method(
        'fromWire',
        static: true,
        returns: 'ZorphyBoundaryResult<ZfaE2eTreeDiff>',
        required: [_positional('json', 'Object?')],
        optional: [
          _named('mode', 'ZorphyWireMode', defaultTo: 'ZorphyWireMode.strict'),
        ],
        docs: [
          '/// Zorro wire codec for the diff id lists. Strict '
              '([ZorphyWireMode.strict], the default) rejects a non-map, a '
              'non-list id list, or a non-string element with a [BoundaryErr]; '
              'tolerant ([ZorphyWireMode.tolerant]) is lenient — it drops '
              'non-string elements and reads a malformed envelope as empty id '
              'lists. Well-formed input round-trips through [toWire] '
              'byte-for-byte.',
        ],
        body: r'''
    if (mode == ZorphyWireMode.strict) {
      if (json is! Map<String, Object?>) {
        return BoundaryErr<ZfaE2eTreeDiff>(
          targetType: 'ZfaE2eTreeDiff',
          violations: [
            FieldViolation(
              path: '',
              expected: 'a map with added/removed/changed',
              actual: json.runtimeType.toString(),
              code: 'type_mismatch',
            ),
          ],
        );
      }
      for (final key in const <String>['added', 'removed', 'changed']) {
        final list = json[key];
        if (list is! List<Object?>) {
          return BoundaryErr<ZfaE2eTreeDiff>(
            targetType: 'ZfaE2eTreeDiff',
            violations: [
              FieldViolation(
                path: '/$key',
                expected: 'a list of strings',
                actual: 'non-list',
                code: 'type_mismatch',
              ),
            ],
          );
        }
        for (final item in list) {
          if (item is! String) {
            return BoundaryErr<ZfaE2eTreeDiff>(
              targetType: 'ZfaE2eTreeDiff',
              violations: [
                FieldViolation(
                  path: '/$key',
                  expected: 'a list of strings',
                  actual: item.runtimeType.toString(),
                  code: 'type_mismatch',
                ),
              ],
            );
          }
        }
      }
      return BoundaryOk<ZfaE2eTreeDiff>(
        ZfaE2eTreeDiff(
          added: _stringList(json['added']),
          removed: _stringList(json['removed']),
          changed: _stringList(json['changed']),
        ),
      );
    }
    // Tolerant: the pre-mode lenient policy — drop non-string elements and
    // read a malformed envelope as empty id lists instead of rejecting.
    final lenientMap =
        json is Map<String, Object?> ? json : const <String, Object?>{};
    return BoundaryOk<ZfaE2eTreeDiff>(
      ZfaE2eTreeDiff(
        added: _stringList(lenientMap['added']),
        removed: _stringList(lenientMap['removed']),
        changed: _stringList(lenientMap['changed']),
      ),
    );''',
      ),
      _method(
        'toWire',
        returns: 'Map<String, Object?>',
        docs: ['/// The wire form.'],
        body: r'''
    return <String, Object?>{
      'added': added,
      'removed': removed,
      'changed': changed,
    };''',
      ),
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""
    return 'ZfaE2eTreeDiff(added: $added, removed: $removed, '
        'changed: $changed)';""",
      ),
    ],
  );
}
