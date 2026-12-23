import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_script_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_fake_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

/// The port fake is a pure function of [PortSpec]: these pin the shape it must
/// emit (implements the port, replays a sealed cassette, records calls,
/// applies the scenario policy, preserves the exact signature) and the shared
/// driver it ships beside it.
PortSpec _httpPort() => const PortSpec(
  name: 'HttpTransport',
  libraryUri: 'package:shop_app/src/ports/http_transport.dart',
  imports: {
    'Result': SpecUrls.zuraffaCore,
    'AppFailure': SpecUrls.zuraffaCore,
    'ZfaContext': SpecUrls.zuraffaCore,
    'HttpCapability': 'package:shop_app/src/ports/capability.dart',
  },
  members: [
    PortMemberSpec(
      name: 'capabilities',
      kind: PortMemberKind.getter,
      returnType: 'Set<HttpCapability>',
    ),
    PortMemberSpec(
      name: 'send',
      kind: PortMemberKind.method,
      returnType: 'Future<Result<HttpTransportResponse, AppFailure>>',
      parameters: [
        PortParameterSpec(
          name: 'request',
          type: 'HttpTransportRequest',
          named: false,
          required: true,
        ),
        PortParameterSpec(
          name: 'context',
          type: 'ZfaContext',
          named: true,
          required: true,
        ),
      ],
    ),
    PortMemberSpec(
      name: 'ping',
      kind: PortMemberKind.method,
      returnType: 'void',
    ),
  ],
);

void main() {
  group('FakePortEmitter', () {
    late FakePortEmitter emitter;

    setUp(() => emitter = FakePortEmitter(port: _httpPort()));

    test('writes a testing artifact, never a mock data source', () {
      expect(
        emitter.fakePath,
        'lib/src/testing/fakes/fake_http_transport.dart',
      );
      expect(emitter.fakePath, isNot(contains('data/datasources')));
      expect(MockScriptEmitter.path, 'lib/src/testing/mock_script.dart');
    });

    test('emits a final fake that implements the port', () {
      final source = _source(emitter.fakeLibrary());

      expect(
        source,
        contains('final class FakeHttpTransport implements HttpTransport'),
      );
      expect(source, isNot(contains('Impl')));
    });

    test('preserves the exact signature, optional named parameter last', () {
      final source = _source(emitter.fakeLibrary());
      final context = source.indexOf('required ZfaContext context');
      final request = source.indexOf('HttpTransportRequest request');

      expect(request, isNot(-1));
      expect(context, greaterThan(request));
      // The getter is satisfied by a field, not by a stub method.
      expect(source, contains('final Set<HttpCapability> capabilities;'));
    });

    test('replays a sealed cassette and records the call', () {
      final source = _source(emitter.fakeLibrary());

      expect(source, contains('_sendScript.next()'));
      expect(source, contains('MockReturn<Result<HttpTransportResponse,'));
      expect(source, contains('MockThrow<Result<HttpTransportResponse,'));
      expect(source, contains("port: 'HttpTransport'"));
      expect(source, contains("operation: 'send'"));
      expect(
        source,
        contains(
          "arguments: <String, Object?>{'request': request, "
          "'context': context}",
        ),
      );
      expect(source, contains('final MockCallLog calls = MockCallLog();'));
    });

    test('honours MockScenarioPolicy through the shared driver', () {
      final source = _source(emitter.fakeLibrary());

      expect(source, contains('MockScenarioDriver'));
      expect(source, contains('MockScenarioPolicy policy'));
      expect(source, contains('_driver.run<Result<HttpTransportResponse,'));
    });

    test('preserves the Result channel: failures are returned, not thrown', () {
      final source = _source(emitter.fakeLibrary());

      expect(source, contains('.err(failure)'));
      expect(source, contains('context.abortFailure'));
      expect(source, contains('.err(abort)'));
    });

    test('a non-Result method keeps its signature and fails loudly', () {
      final source = _source(emitter.fakeLibrary());

      expect(source, contains('void ping()'));
      expect(
        source,
        contains("throw UnimplementedError('FakeHttpTransport.ping is not"),
      );
    });

    test('imports the port, the driver and every resolved signature type', () {
      final source = _source(emitter.fakeLibrary());

      expect(
        source,
        contains("import 'package:shop_app/src/ports/http_transport.dart';"),
      );
      expect(
        source,
        contains("import 'package:shop_app/src/ports/capability.dart';"),
      );
      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(source, contains("import 'package:zuraffa_core/testing.dart';"));
      expect(source, contains("import '../mock_script.dart';"));
    });

    test('is byte-stable across runs', () {
      final first = _source(emitter.fakeLibrary());
      final second = _source(FakePortEmitter(port: _httpPort()).fakeLibrary());

      expect(second, first);
      expect(
        _source(MockScriptEmitter.driverLibrary()),
        _source(MockScriptEmitter.driverLibrary()),
      );
    });

    test('the driver answers exhaustion as a typed failure step', () {
      final source = _source(MockScriptEmitter.driverLibrary());

      expect(source, contains('sealed class MockStep<T>'));
      expect(source, contains('final class MockReturn<T>'));
      expect(source, contains('final class MockThrow<T>'));
      expect(source, contains('final class MockScript<T>'));
      expect(source, contains('final class MockCallLog'));
      expect(source, contains('final class MockScenarioDriver'));
      expect(source, contains("code: 'port.replayExhausted'"));
      expect(source, contains('MockScenarioPolicy.happyPath'));
      expect(source, contains('MockScenarioPolicy.empty'));
      expect(source, contains('MockScenarioPolicy.failure'));
      expect(source, contains('MockScenarioPolicy.timeout'));
      expect(source, contains('MockScenarioPolicy.cancelled'));
    });

    test('a mutable getter becomes a non-final field', () {
      final source = _source(
        FakePortEmitter(
          port: const PortSpec(
            name: 'Counter',
            libraryUri: 'package:shop_app/src/ports/counter.dart',
            imports: {
              'Result': SpecUrls.zuraffaCore,
              'AppFailure': SpecUrls.zuraffaCore,
            },
            members: [
              PortMemberSpec(
                name: 'count',
                kind: PortMemberKind.getter,
                returnType: 'int',
              ),
              PortMemberSpec(name: 'count', kind: PortMemberKind.setter),
              PortMemberSpec(
                name: 'bump',
                kind: PortMemberKind.method,
                returnType: 'Future<Result<int, AppFailure>>',
              ),
            ],
          ),
        ).fakeLibrary(),
      );

      expect(source, contains('int count;'));
      expect(source, isNot(contains('final int count;')));
      expect(source, contains('required this.count'));
    });

    test('an optional named parameter keeps its default and position', () {
      final source = _source(
        FakePortEmitter(
          port: const PortSpec(
            name: 'Search',
            libraryUri: 'package:shop_app/src/ports/search.dart',
            imports: {
              'Result': SpecUrls.zuraffaCore,
              'AppFailure': SpecUrls.zuraffaCore,
              'ZfaContext': SpecUrls.zuraffaCore,
            },
            members: [
              PortMemberSpec(
                name: 'query',
                kind: PortMemberKind.method,
                returnType: 'Future<Result<List<int>, AppFailure>>',
                parameters: [
                  PortParameterSpec(
                    name: 'term',
                    type: 'String',
                    named: false,
                    required: true,
                  ),
                  PortParameterSpec(name: 'raw', named: false, required: true),
                  PortParameterSpec(
                    name: 'limit',
                    type: 'int',
                    named: true,
                    required: false,
                    defaultValue: '20',
                  ),
                  PortParameterSpec(
                    name: 'context',
                    type: 'ZfaContext?',
                    named: true,
                    required: false,
                  ),
                ],
              ),
            ],
          ),
        ).fakeLibrary(),
      );

      expect(source, contains('String term,'));
      // An untyped parameter stays untyped (implicit dynamic), in position.
      expect(
        source.indexOf('raw,'),
        greaterThan(source.indexOf('String term,')),
      );
      expect(
        source.indexOf('int limit = 20'),
        greaterThan(source.indexOf('raw,')),
      );
      expect(source, contains('int limit = 20,'));
      expect(
        source.indexOf('ZfaContext? context'),
        greaterThan(source.indexOf('int limit = 20')),
      );
    });

    test('a setter with no getter is emitted with its exact signature', () {
      final source = _source(
        FakePortEmitter(
          port: const PortSpec(
            name: 'Registry',
            libraryUri: 'package:shop_app/src/ports/registry.dart',
            imports: {
              'Result': SpecUrls.zuraffaCore,
              'AppFailure': SpecUrls.zuraffaCore,
            },
            members: [
              PortMemberSpec(
                name: 'retries',
                kind: PortMemberKind.setter,
                parameters: [
                  PortParameterSpec(
                    name: 'value',
                    type: 'int',
                    named: false,
                    required: true,
                  ),
                ],
              ),
              PortMemberSpec(
                name: 'read',
                kind: PortMemberKind.method,
                returnType: 'Future<Result<int, AppFailure>>',
              ),
            ],
          ),
        ).fakeLibrary(),
      );

      // No mutable field can satisfy a setter-only member, so the fake declares
      // the setter explicitly instead of failing to implement the port.
      expect(source, contains('set retries(int value)'));
      expect(source, isNot(contains('int retries;')));
      expect(source, contains('FakeRegistry.retries is not scripted'));
    });

    test('a Result scoped to the method type parameter is left unscripted', () {
      final emitter = FakePortEmitter(
        port: const PortSpec(
          name: 'Finder',
          libraryUri: 'package:shop_app/src/ports/finder.dart',
          imports: {
            'Result': SpecUrls.zuraffaCore,
            'AppFailure': SpecUrls.zuraffaCore,
          },
          members: [
            PortMemberSpec(
              name: 'find',
              kind: PortMemberKind.method,
              returnType: 'Future<Result<T, AppFailure>>',
              typeParameters: [PortTypeParameterSpec(name: 'T')],
            ),
          ],
        ),
      );

      final source = _source(emitter.fakeLibrary());

      // The cassette field is class-level: it cannot name the method's own T,
      // so no broken field/constructor is emitted.
      expect(source, isNot(contains('_findScript')));
      expect(source, contains('Future<Result<T, AppFailure>> find<T>()'));
      expect(source, contains('FakeFinder.find is not scripted'));
      expect(emitter.diagnostics.join('\n'), contains('find'));
      expect(emitter.diagnostics.join('\n'), contains('T'));
    });

    test('an override keeps the declared type parameter bound', () {
      final source = _source(
        FakePortEmitter(
          port: const PortSpec(
            name: 'Numbers',
            libraryUri: 'package:shop_app/src/ports/numbers.dart',
            members: [
              PortMemberSpec(
                name: 'pick',
                kind: PortMemberKind.method,
                returnType: 'void',
                typeParameters: [
                  PortTypeParameterSpec(name: 'T', bound: 'num'),
                ],
              ),
            ],
          ),
        ).fakeLibrary(),
      );

      expect(source, contains('void pick<T extends num>()'));
    });

    test('the empty scenario answers with a typed not-found Result', () {
      final source = _source(emitter.fakeLibrary());

      expect(source, contains('onEmpty: () =>'));
      expect(source, contains('AppFailure.notFound('));
      expect(source, contains("code: 'port.empty'"));
    });

    test('a bare Result method replays without a future', () {
      final source = _source(
        FakePortEmitter(
          port: const PortSpec(
            name: 'Cache',
            libraryUri: 'package:shop_app/src/ports/cache.dart',
            imports: {
              'Result': SpecUrls.zuraffaCore,
              'AppFailure': SpecUrls.zuraffaCore,
            },
            members: [
              PortMemberSpec(
                name: 'read',
                kind: PortMemberKind.method,
                returnType: 'Result<int, AppFailure>',
              ),
            ],
          ),
        ).fakeLibrary(),
      );

      expect(source, contains('Result<int, AppFailure> read() {'));
      expect(source, contains('final step = _readScript.next();'));
      expect(source, isNot(contains('_driver.run<Result<int, AppFailure>>')));
    });

    test('a stream method replays into its stream channel', () {
      final source = _source(
        FakePortEmitter(
          port: const PortSpec(
            name: 'Feed',
            libraryUri: 'package:shop_app/src/ports/feed.dart',
            imports: {
              'Result': SpecUrls.zuraffaCore,
              'AppFailure': SpecUrls.zuraffaCore,
            },
            members: [
              PortMemberSpec(
                name: 'watch',
                kind: PortMemberKind.method,
                returnType: 'Stream<Result<int, AppFailure>>',
              ),
            ],
          ),
        ).fakeLibrary(),
      );

      expect(
        source,
        contains('Stream<Result<int, AppFailure>> watch() async*'),
      );
      expect(source, contains('yield await _driver.run<Result<int,'));
    });
  });
}

String _source(Library library) => CodeBuilderFactory.emit(library);
