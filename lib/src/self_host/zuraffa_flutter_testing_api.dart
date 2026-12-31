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
          body: r'''
      yield this;
      for (final child in children) {
        yield* child.flattened;
      }''',
        ),
      )
      ..methods.add(
        _method(
          'find',
          returns: 'ZfaE2eNode?',
          docs: ['/// The node carrying [contractId], or `null`.'],
          required: [_positional('contractId', 'String')],
          body: r'''
      for (final node in flattened) {
        if (node.contractId == contractId) return node;
      }
      return null;''',
        ),
      );
  });

}
