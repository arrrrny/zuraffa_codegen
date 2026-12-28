part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingTestFixtures on ZuraffaFlutterTestingEmitter {
  Class _productClass() => _finalClass(
    '_Product',
    docs: [
      '/// One product, in the shape a generated entity descriptor encodes.',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('id', required: true),
          _thisNamed('name', required: true),
        ],
      ),
    ],
    fields: [_field('id', 'String'), _field('name', 'String')],
    methods: [
      _method(
        'toWire',
        returns: 'Map<String, Object?>',
        body: r"""
    return <String, Object?>{'id': id, 'name': name};""",
      ),
      _method(
        'fromWire',
        static: true,
        returns: '_Product',
        required: [_positional('wire', 'Map<String, Object?>')],
        body: r"""
    return _Product(
      id: wire['id']! as String,
      name: wire['name']! as String,
    );""",
      ),
    ],
  );

  Field _productsConstant() => _field(
    '_products',
    'ZfaE2eStore<_Product>',
    assignment: r"""
ZfaE2eStore<_Product>(
  name: 'Product',
  encode: (product) => product.toWire(),
  decode: _Product.fromWire,
)""",
  );

  Class _fakeAppClass() => _finalClass(
    '_FakeApp',
    docs: ['/// The app-side state plane, shared by both backends.'],
    constructors: [_constructor()],
    fields: [
      _field(
        'stores',
        'Map<String, List<Map<String, Object?>>>',
        assignment: '<String, List<Map<String, Object?>>>{}',
      ),
      _mutableField(
        'route',
        'String',
        docs: ['/// The route the harness reports.'],
        assignment: "'/'",
      ),
      _mutableField(
        'pendingTasks',
        'int',
        docs: ['/// The pending tasks the harness reports.'],
        assignment: '0',
      ),
    ],
    methods: [
      _method(
        'call',
        async: true,
        returns: 'Future<Map<String, Object?>>',
        required: [_positional('extension', 'String')],
        optional: [
          Parameter((p) {
            p
              ..name = 'request'
              ..type = refer('Map<String, Object?>')
              ..defaultTo = Code('const <String, Object?>{}');
          }),
        ],
        body: r'''
    switch (extension) {
      case 'describe':
        return <String, Object?>{
          'route': route,
          'storeTypes': stores.keys.toList(),
          'pendingTasks': <String>[if (pendingTasks > 0) 'sync'],
        };
      case 'store.seed':
        final store = request['store']! as String;
        final records = request['records']! as List<Object?>;
        final bucket = stores.putIfAbsent(store, () => <Map<String, Object?>>[]);
        for (final record in records) {
          bucket.add(record! as Map<String, Object?>);
        }
        return <String, Object?>{'store': store, 'seeded': records.length};
      case 'query':
        final store = request['store']! as String;
        final records = stores[store] ?? const <Map<String, Object?>>[];
        return <String, Object?>{
          'store': store,
          'total': records.length,
          'records': <Object?>[
            for (final record in records)
              <String, Object?>{'key': record['id'], 'value': record},
          ],
        };
      case 'dispatch':
        return <String, Object?>{
          'accepted': true,
          'intent': request['intent'],
        };
      case 'navigate':
        route = request['name']! as String;
        return <String, Object?>{'ok': true};
      case 'task.waitIdle':
        return <String, Object?>{
          'idle': true,
          'taskName': request['taskName'],
          'elapsedMs': 0,
        };
      default:
        throw UnsupportedError('extension $extension');
    }''',
      ),
    ],
  );

  Class _fakeVmClientClass() => _finalClass(
    '_FakeVmClient',
    interfaces: ['ZfaVmServiceClient'],
    docs: [
      '/// The one fake of the VM backend: a VM client that answers from the',
      '/// same app and widget tree the in-process backend drives.',
    ],
    constructors: [
      _constructor(
        required: [_thisPositional('_app'), _thisPositional('_widget')],
      ),
    ],
    fields: [
      _field('_app', '_FakeApp'),
      _field('_widget', 'ZfaWidgetE2eDriver'),
      _mutableField('closed', 'bool', assignment: 'false'),
    ],
    methods: [
      _method(
        'isolates',
        async: true,
        returns: 'Future<List<ZfaVmIsolate>>',
        annotations: ['override'],
        body: r'''
    return const <ZfaVmIsolate>[
      ZfaVmIsolate(
        id: 'isolates/1',
        name: 'main',
        extensionRPCs: <String>['ext.zuraffa.describe', 'ext.zuraffa.ui.act'],
      ),
    ];''',
      ),
      _method(
        'callExtension',
        async: true,
        returns: 'Future<Map<String, Object?>>',
        annotations: ['override'],
        required: [
          _positional('isolateId', 'String'),
          _positional('method', 'String'),
          _positional('args', 'Map<String, Object?>'),
        ],
        body: r'''
    final extension = method.startsWith('ext.zuraffa.')
        ? method.substring('ext.zuraffa.'.length)
        : method;
    final payload = args['request'];
    if (payload is! String) {
      throw StateError(
        'expected JSON-string args["request"] for $method, '
        'got ${payload.runtimeType}',
      );
    }
    final decoded = jsonDecode(payload);
    final request = decoded is Map<String, Object?>
        ? decoded
        : const <String, Object?>{};
    if (extension == 'tree' ||
        extension.startsWith('ui.')) {
      return _callUi(extension, request);
    }
    return _app.call(extension, request);''',
      ),
      _method(
        '_callUi',
        async: true,
        returns: 'Future<Map<String, Object?>>',
        required: [
          _positional('extension', 'String'),
          _positional('args', 'Map<String, Object?>'),
        ],
        body: r'''
    switch (extension) {
      case 'tree':
        return <String, Object?>{'tree': (await _widget.ui.tree()).toWire()};
      case 'ui.query':
        final contractId = args['contractId']! as String;
        final node = (await _widget.ui.tree()).find(contractId);
        return <String, Object?>{
          'result': <String, Object?>{
            'contractId': contractId,
            'text': node?.text,
            'found': node != null,
          },
        };
      case 'ui.act':
        final action = args['action']! as String;
        final target = args['target'] as String?;
        switch (action) {
          case 'tap':
            await _widget.ui.tap(target!);
          case 'enterText':
            await _widget.ui.enterText(target!, args['text']! as String);
          case 'toggle':
            await _widget.ui.toggle(target!);
          case 'select':
            await _widget.ui.select(target!, args['option']! as String);
          case 'scrollIntoView':
            await _widget.ui.scrollTo(target!);
          case 'waitFor':
            await _widget.ui.waitFor(target!);
          case 'waitIdle':
            await _widget.ui.waitIdle();
          default:
            throw UnsupportedError('action $action');
        }
        return <String, Object?>{
          'action': action,
          'target': target,
          'result': <String, Object?>{'ok': true},
        };
      default:
        throw UnsupportedError('extension $extension');
    }''',
      ),
      _method(
        'close',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        body: '    closed = true;',
      ),
    ],
  );

  Class _harnessClass() => Class((c) {
    c
      ..name = '_Harness'
      ..modifier = ClassModifier.final$
      ..extend = refer('StatefulWidget')
      ..docs.add(
        '/// A tiny app exercising every contract the E2E suite touches.',
      );
    c.constructors.add(
      _constructor(
        constant: true,
        optional: [
          Parameter(
            (p) => p
              ..name = 'key'
              ..named = true
              ..toSuper = true,
          ),
        ],
      ),
    );
    c.methods.add(
      _method(
        'createState',
        returns: 'State<_Harness>',
        annotations: ['override'],
        body: '    return _HarnessState();',
      ),
    );
  });

  Class _harnessStateClass() => Class((c) {
    c
      ..name = '_HarnessState'
      ..modifier = ClassModifier.final$
      ..extend = refer('State<_Harness>');
    c.fields.addAll([
      _mutableField('count', 'int', assignment: '0'),
      _mutableField('active', 'bool', assignment: 'false'),
      _mutableField('color', 'String', assignment: "'red'"),
    ]);
    c.methods.add(
      _method(
        'build',
        returns: 'Widget',
        annotations: ['override'],
        required: [_positional('context', 'BuildContext')],
        body: r'''
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              Text('$count', key: const ValueKey<String>('zfa:label.count')),
              ElevatedButton(
                key: const ValueKey<String>('zfa:button.save'),
                onPressed: () => setState(() => count++),
                child: const Text('Save'),
              ),
              TextField(key: const ValueKey<String>('zfa:form.name')),
              Checkbox(
                key: const ValueKey<String>('zfa:toggle.active'),
                value: active,
                onChanged: (value) => setState(() => active = value ?? false),
              ),
              DropdownButton<String>(
                key: const ValueKey<String>('zfa:select.color'),
                value: color,
                items: <DropdownMenuItem<String>>[
                  for (final option in const <String>['red', 'blue'])
                    DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    ),
                ],
                onChanged: (value) => setState(() => color = value ?? 'red'),
              ),
              const SizedBox(height: 800),
              ElevatedButton(
                key: const ValueKey<String>('zfa:button.far'),
                onPressed: () {},
                child: const Text('Far'),
              ),
            ],
          ),
        ),
      ),
    );''',
      ),
    );
  });
}
