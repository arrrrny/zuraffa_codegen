part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingApi on ZuraffaFlutterTestingEmitter {
  /// The E2E facade's part bodies in emission order (issue #1865), grouped so
  /// that flattening them reproduces the pre-split single library's builder
  /// order exactly — the losslessness reference.
  List<({String name, List<Spec> specs})> get apiPartGroups => [
    (
      name: 'zfa_e2e_driver_model.dart',
      // The facade-side driver logic: the `flattened`/`find` extension, the
      // structural tree diff, and the strict-codec wire adapters that preserve
      // the legacy wire shape (list-or-map bounds, map-key fallbackId children,
      // the #1927 resolvedText precedence, the omitted-empty-children encode,
      // the non-map default) around the Zorphy archetypes emitted in the parent.
      specs: _modelHelpers(),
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
        _textOfHelper(),
        _stringListHelper(),
      ],
    ),
  ];

  /// The three e2e DTOs as Zorphy archetypes (AGENTS.md rule 7, ZFA010): the
  /// generated siblings carry the strict wire codecs (`fromWire(..., mode:
  /// ZorphyWireMode.strict)` / `toWire()`) and the value equality, and the
  /// facade-side helpers in the model part preserve the legacy wire shape
  /// around them. Emitted in the facade parent (a library — zorphy generates
  /// the siblings only for archetypes in a library, not a part file).
  List<Spec> _dtoArchetypes() => [
    _rectArchetype(),
    _nodeArchetype(),
    _treeDiffArchetype(),
  ];

  /// The reassembled single E2E facade source from [apiPartGroups] plus the
  /// parent archetypes (issue #1865 / #1998) — must equal the reassembled
  /// split byte-for-byte.
  String apiSingleSource(String coreVersion) {
    final imports = <Directive>[
      Directive.import('dart:async'),
      // The library names only zorphy surfaces (`@ZorphyValue`, and `Field`
      // in the generated part, issue #1998): nothing here uses a kernel type,
      // so the annotation package alone supplies every symbol. The core
      // umbrella would be an `unnecessary_import` (and hides `Field` from
      // dev.72, zuraffa_core#2618).
      Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
    ];
    final bodies = <Spec>[
      ..._dtoArchetypes(),
      for (final group in apiPartGroups) ...group.specs,
    ];
    return _file(coreVersion, _library(imports, bodies));
  }

  /// The `zfa_e2e_driver.dart` facade split into a parent plus part siblings
  /// (issue #1865): the parent carries the DTO archetypes and declares the
  /// Zorphy-generated `zfa_e2e_driver.zorphy.dart` sibling (issue #1998); every
  /// emitted part is <=600 LOC and the reassembled single library is
  /// byte-identical to the pre-split facade.
  Map<String, String> _apiFiles(String coreVersion) {
    // Issue #2422: one source of truth — the facade parent path is the
    // emitter's `apiPath`, so a mutant corrupting the constant moves the
    // emitted path instead of passing silently through a hardcoded duplicate.
    const parent = ZuraffaFlutterTestingEmitter.apiPath;
    final imports = <Directive>[
      Directive.import('dart:async'),
      // The library names only zorphy surfaces (`@ZorphyValue`, and `Field`
      // in the generated part, issue #1998): nothing here uses a kernel type,
      // so the annotation package alone supplies every symbol. The core
      // umbrella would be an `unnecessary_import` (and hides `Field` from
      // dev.72, zuraffa_core#2618).
      Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
    ];
    final groups = <String, List<Spec>>{
      for (final group in apiPartGroups) group.name: group.specs,
    };
    final parentLibrary = Library((lib) {
      lib.directives.addAll(imports);
      lib.directives.addAll([
        for (final name in groups.keys) Directive.part(name),
        // The Zorphy-generated siblings of the parent-body archetypes (#1998);
        // `zfa self-host emit` generates them via `zorphy build`.
        Directive.part('zfa_e2e_driver.zorphy.dart'),
      ]);
      lib.body.addAll(_dtoArchetypes());
    });
    final files = <String, String>{parent: _file(coreVersion, parentLibrary)};
    for (final entry in groups.entries) {
      files['lib/src/testing/${entry.key}'] =
          "part of 'zfa_e2e_driver.dart';\n\n"
          '${CodeBuilderFactory.emit(_library(const <Directive>[], entry.value))}';
    }
    return files;
  }

  /// `@ZorphyValue()` — the annotation with its empty argument list (the
  /// archetype must be invoked; the bare type does not compile).
  Expression _zorphyValueAnnotation() =>
      InvokeExpression.newOf(refer('ZorphyValue'), const <Expression>[]);

  Class _rectArchetype() => Class((c) {
    c
      ..name = r'$ZfaE2eRect'
      ..docs.add(
        '/// One rectangle in logical pixels, as the UI tree reports it.',
      )
      ..fields.addAll([
        _field('left', 'double', docs: ['/// The left edge.']),
        _field('top', 'double', docs: ['/// The top edge.']),
        _field('width', 'double', docs: ['/// The width.']),
        _field('height', 'double', docs: ['/// The height.']),
      ]);
    c.annotations.add(_zorphyValueAnnotation());
    c.constructors.add(
      _constructor(
        constant: true,
        required: [
          _thisNamed('left', required: true),
          _thisNamed('top', required: true),
          _thisNamed('width', required: true),
          _thisNamed('height', required: true),
        ],
      ),
    );
  });

  Class _nodeArchetype() => Class((c) {
    c
      ..name = r'$ZfaE2eNode'
      ..docs.add('/// One contract-addressed node of the live UI tree.')
      ..fields.addAll([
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
      ]);
    c.annotations.add(_zorphyValueAnnotation());
    c.constructors.add(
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
    );
  });

  Class _treeDiffArchetype() => Class((c) {
    c
      ..name = r'$ZfaE2eTreeDiff'
      ..docs.addAll([
        '/// The structural difference between two UI trees, by contract id.',
      ])
      ..fields.addAll([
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
      ]);
    c.annotations.add(_zorphyValueAnnotation());
    c.constructors.add(
      _constructor(
        constant: true,
        required: [
          _thisNamed('added', required: true),
          _thisNamed('removed', required: true),
          _thisNamed('changed', required: true),
        ],
      ),
    );
  });

  /// The facade-side driver logic for the archetypes (issue #1998): traversal
  /// as an extension (the generated concrete cannot carry hand-written
  /// members) and the strict-codec wire adapters as a helper class, preserving
  /// the exact legacy wire shape around the generated `fromWire`/`toWire`.
  List<Spec> _modelHelpers() => [_flattenedExtension(), _wireCodecClass()];

  Extension _flattenedExtension() => Extension((e) {
    e
      ..name = 'ZfaE2eNodeFlattened'
      ..on = refer('ZfaE2eNode')
      ..docs.add(
        '/// Tree traversal over the generated `ZfaE2eNode` (issue #1998: the '
        'DTO is a Zorphy archetype, so traversal lives in an extension).',
      )
      ..methods.add(
        _method(
          'flattened',
          getter: true,
          syncStar: true,
          returns: 'Iterable<ZfaE2eNode>',
          docs: [
            '/// Every node of this subtree, depth first, this one included.',
          ],
          body: '\n      yield this;\n      for (final child in children) {\n        yield* child.flattened;\n      }',
        ),
      )
      ..methods.add(
        _method(
          'find',
          returns: 'ZfaE2eNode?',
          docs: ['/// The node carrying [contractId], or `null`.'],
          required: [_positional('contractId', 'String')],
          body: '\n      for (final node in flattened) {\n        if (node.contractId == contractId) return node;\n      }\n      return null;',
        ),
      );
  });

  Class _wireCodecClass() => Class((c) {
    c
      ..name = 'ZfaE2eWireCodec'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// Strict Zorphy wire adapters for the e2e DTOs (issue #1998).',
        '///',
        '/// Decoding uses the generated strict `fromWire`; encoding re-emits the',
        '/// exact legacy wire shape (nulls and the empty-`children` key omitted,',
        '/// bounds via the generated strict rect `toWire`, children recursive) so',
        '/// the emitted protocol is byte-compatible with the pre-#1998 emitter.',
      ]);
    c.methods.addAll([
      _method(
        'decodeNode',
        static: true,
        returns: 'ZfaE2eNode',
        docs: [
          '/// Strict decode of one UI tree node from the wire, preserving the',
          '/// legacy tolerant shapes (issue #1998): a non-map answer defaults to',
          '/// the defensive node, a map-key `children` map applies the key as',
          '/// fallbackId, a list or map `bounds` normalizes to the strict map,',
          '/// and the #1927 `resolvedText` precedence feeds the effective',
          '/// `text`. Anything the strict codec rejects throws',
          '/// `ZfaE2eProtocolError`.',
        ],
        required: [_positional('raw', 'Object?')],
        optional: [_named('fallbackId', 'String', defaultTo: "''")],
        body: r'''
    if (raw is! Map<String, Object?>) {
      return ZfaE2eNode(contractId: fallbackId);
    }
    final normalized = _normalizeNodeWire(raw, fallbackId);
    final decoded = ZfaE2eNode.fromWire(normalized, mode: ZorphyWireMode.strict);
    return switch (decoded) {
      BoundaryOk<ZfaE2eNode>(:final value) => value,
      BoundaryErr<ZfaE2eNode>(:final violations) => throw ZfaE2eProtocolError(
          'ZfaE2eNode',
          normalized,
          detail: 'boundary violations: $violations',
        ),
    };''',
      ),
      _method(
        'treeDiffBetween',
        static: true,
        returns: 'ZfaE2eTreeDiff',
        docs: [
          '/// The structural diff between two trees, by contract id (issue',
          '/// #2121: a structural node equality replaces the generated `==`',
          '/// for the changed computation, because the generated `==` compares',
          '/// `value` with `==`, which is identity for a Map/List).',
        ],
        required: [
          _positional('before', 'ZfaE2eNode'),
          _positional('after', 'ZfaE2eNode'),
        ],
        body: '\n    final beforeById = <String, ZfaE2eNode>{\n      for (final node in before.flattened) node.contractId: node,\n    };\n    final afterById = <String, ZfaE2eNode>{\n      for (final node in after.flattened) node.contractId: node,\n    };\n    final added = <String>[\n      for (final id in afterById.keys)\n        if (!beforeById.containsKey(id)) id,\n    ]..sort();\n    final removed = <String>[\n      for (final id in beforeById.keys)\n        if (!afterById.containsKey(id)) id,\n    ]..sort();\n    final changed = <String>[];\n    for (final entry in afterById.entries) {\n      final previous = beforeById[entry.key];\n      if (previous != null && !_sameZfaE2eNode(previous, entry.value)) {\n        changed.add(entry.key);\n      }\n    }\n    changed.sort();\n    return ZfaE2eTreeDiff(\n      added: added,\n      removed: removed,\n      changed: changed,\n    );',
      ),
      _method(
        'encodeNode',
        static: true,
        returns: 'Map<String, Object?>',
        docs: [
          '/// Encodes one node to the exact legacy wire shape (issue #1998):',
          '/// nulls and the empty-`children` key are omitted, bounds use the',
          '/// generated strict rect `toWire`, and children recurse through this',
          '/// shim so a leaf carries no `children` key — byte-compatible with',
          '/// the pre-#1998 emitter.',
        ],
        required: [_positional('node', 'ZfaE2eNode')],
        body: r'''
    return <String, Object?>{
      'contractId': node.contractId,
      if (node.text != null) 'text': node.text,
      if (node.value != null) 'value': node.value,
      'enabled': node.enabled,
      'visible': node.visible,
      if (node.bounds != null) 'bounds': node.bounds!.toWire(),
      if (node.children.isNotEmpty)
        'children': <Object?>[
          for (final child in node.children) encodeNode(child),
        ],
    };''',
      ),
      _method(
        '_normalizeNodeWire',
        static: true,
        returns: 'Map<String, Object?>',
        docs: [
          '/// Canonicalizes one legacy node wire map (or a map-children entry) to',
          '/// the strict Zorphy wire shape: contractId fallback, effective text',
          '/// via the #1927 precedence, bounds list-or-map to a coerced map, and',
          '/// a map-key `children` map to a list with the key as fallbackId',
          '/// (recursively). Omitted children stay omitted (the strict codec',
          '/// defaults them to empty).',
        ],
        required: [
          _positional('raw', 'Map<String, Object?>'),
          _positional('fallbackId', 'String'),
        ],
        body: r'''
    final normalized = <String, Object?>{};
    final contractId = raw['contractId'];
    normalized['contractId'] =
        (contractId is String && contractId.isNotEmpty) ? contractId : fallbackId;
    final text = _textOf(raw);
    if (text != null) normalized['text'] = text;
    if (raw.containsKey('value')) normalized['value'] = raw['value'];
    if (raw.containsKey('enabled')) normalized['enabled'] = raw['enabled'];
    if (raw.containsKey('visible')) normalized['visible'] = raw['visible'];
    final rawBounds = raw['bounds'];
    if (rawBounds != null) {
      normalized['bounds'] = _normalizeRectWire(rawBounds);
    }
    final rawChildren = raw['children'];
    if (rawChildren is Map) {
      final children = <Map<String, Object?>>[];
      for (final entry in rawChildren.entries) {
        final key = entry.key;
        if (key is! String) {
          throw ZfaE2eProtocolError('ZfaE2eNode', raw,
              detail: 'children map key must be a String, got ${key.runtimeType}');
        }
        children.add(_normalizeNodeWire(_asMap(entry.value), key));
      }
      normalized['children'] = children;
    } else if (rawChildren is List) {
      normalized['children'] = [
        for (final child in rawChildren) _normalizeNodeWire(_asMap(child), ''),
      ];
    } else if (rawChildren != null) {
      throw ZfaE2eProtocolError('ZfaE2eNode', raw,
          detail: 'children has unsupported shape ${rawChildren.runtimeType}');
    }
    return normalized;''',
      ),
      _method(
        '_asMap',
        static: true,
        returns: 'Map<String, Object?>',
        required: [_positional('value', 'Object?')],
        body: '\n    return value is Map<String, Object?> ? value : <String, Object?>{};',
      ),
      _method(
        '_normalizeRectWire',
        static: true,
        returns: 'Map<String, Object?>',
        docs: [
          '/// Canonicalizes one legacy bounds value (map or list-of-four, the',
          '/// legacy rect wire shapes, non-numeric edges defaulting to zero as',
          '/// the old `_number` did) to the strict rect map.',
        ],
        required: [_positional('raw', 'Object?')],
        body: r'''
    if (raw is Map<String, Object?>) {
      return <String, Object?>{
        'left': _e2eDouble(raw['left']),
        'top': _e2eDouble(raw['top']),
        'width': _e2eDouble(raw['width']),
        'height': _e2eDouble(raw['height']),
      };
    }
    if (raw is List && raw.length >= 4) {
      return <String, Object?>{
        'left': _e2eDouble(raw[0]),
        'top': _e2eDouble(raw[1]),
        'width': _e2eDouble(raw[2]),
        'height': _e2eDouble(raw[3]),
      };
    }
    // Legacy default: an unrecognised bounds shape is a zero rect.
    return const <String, Object?>{
      'left': 0,
      'top': 0,
      'width': 0,
      'height': 0,
    };''',
      ),
      _method(
        '_e2eDouble',
        static: true,
        returns: 'double',
        required: [_positional('value', 'Object?')],
        body: '\n    return value is num ? value.toDouble() : 0;',
      ),
      _method(
        '_sameZfaE2eNode',
        static: true,
        returns: 'bool',
        docs: [
          '/// Structural node equality (issue #2121): the generated `==`',
          '/// compares `value` with `==`, which is identity for a Map/List, so',
          '/// two decodes of equal collection-valued state would false-diff.',
          '/// Compares nodes recursively — scalars, the collection-valued',
          '/// `value` (maps/lists recurse), bounds, and children — so equal',
          '/// collection-valued state is not a contract-ID change.',
        ],
        required: [
          _positional('a', 'ZfaE2eNode'),
          _positional('b', 'ZfaE2eNode'),
        ],
        body: '\n    if (a.contractId != b.contractId ||\n        a.text != b.text ||\n        a.enabled != b.enabled ||\n        a.visible != b.visible) {\n      return false;\n    }\n    if (!_sameZfaE2eValue(a.value, b.value)) return false;\n    if (!_sameZfaE2eBounds(a.bounds, b.bounds)) return false;\n    if (a.children.length != b.children.length) return false;\n    for (var i = 0; i < a.children.length; i++) {\n      if (!_sameZfaE2eNode(a.children[i], b.children[i])) return false;\n    }\n    return true;',
      ),
      _method(
        '_sameZfaE2eValue',
        static: true,
        returns: 'bool',
        docs: [
          '/// Structural equality for a node\'s collection-valued `value`',
          '/// (issue #2121): maps and lists recurse, primitives use `==`.',
        ],
        required: [_positional('a', 'Object?'), _positional('b', 'Object?')],
        body: '\n    if (identical(a, b)) return true;\n    if (a is Map && b is Map) {\n      if (a.length != b.length) return false;\n      for (final entry in a.entries) {\n        if (!b.containsKey(entry.key)) return false;\n        if (!_sameZfaE2eValue(entry.value, b[entry.key])) return false;\n      }\n      return true;\n    }\n    if (a is List && b is List) {\n      if (a.length != b.length) return false;\n      for (var i = 0; i < a.length; i++) {\n        if (!_sameZfaE2eValue(a[i], b[i])) return false;\n      }\n      return true;\n    }\n    return a == b;',
      ),
      _method(
        '_sameZfaE2eBounds',
        static: true,
        returns: 'bool',
        docs: [
          '/// Structural equality for two bounds rects (issue #2121): compares',
          '/// the edges directly so the node equality does not depend on the',
          '/// generated `==` shape.',
        ],
        required: [
          _positional('a', 'ZfaE2eRect?'),
          _positional('b', 'ZfaE2eRect?'),
        ],
        body: '\n    if (a == null || b == null) return a == b;\n    return a.left == b.left &&\n        a.top == b.top &&\n        a.width == b.width &&\n        a.height == b.height;',
      ),
    ]);
  });
}
