import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/make/port_spec_resolver.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

/// The port reader turns an existing abstract declaration into a [PortSpec]
/// and leaves every entity (and every concrete class) on the entity path. These
/// pin the declaration shapes a port can have and the imports its signatures
/// need.
void main() {
  late Directory consumer;

  setUp(() {
    consumer = Directory.systemTemp.createTempSync('zfa_port_resolver_');
    _write(consumer, 'pubspec.yaml', 'name: shop_app\n');
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {
            'name': 'shop_app',
            'rootUri': '../',
            'packageUri': 'lib/',
            'languageVersion': '3.9',
          },
        ],
      }),
    );
  });

  tearDown(() => consumer.deleteSync(recursive: true));

  Future<Map<String, PortSpec>> resolve(List<String> targets) =>
      resolveMockPorts(targets: targets, root: consumer.path);

  test('reads an abstract capability port', () async {
    _write(consumer, 'lib/src/ports/http_transport.dart', '''
import 'package:zuraffa_core/zuraffa_core.dart';

abstract interface class HttpTransport {
  Future<Result<String, AppFailure>> send(String request, {required ZfaContext context});
}
''');

    final ports = await resolve(['HttpTransport']);

    expect(ports.keys, ['HttpTransport']);
    final port = ports['HttpTransport']!;
    expect(port.libraryUri, 'package:shop_app/src/ports/http_transport.dart');
    expect(port.fakeName, 'FakeHttpTransport');
    expect(port.snakeName, 'http_transport');
    expect(port.members, hasLength(1));
    final send = port.members.single;
    expect(send.isMethod, isTrue);
    expect(send.returnType, 'Future<Result<String, AppFailure>>');
    expect(send.parameters.map((parameter) => parameter.name), [
      'request',
      'context',
    ]);
    final context = send.parameters.last;
    expect(context.named, isTrue);
    expect(context.required, isTrue);
    expect(context.type, 'ZfaContext');
  });

  test('keeps an optional named parameter optional', () async {
    _write(consumer, 'lib/src/ports/browser_transport.dart', '''
abstract interface class BrowserTransport {
  Future<Result<int, AppFailure>> open(Uri uri, {int timeout = 30});
}
''');

    final port = (await resolve(['BrowserTransport']))['BrowserTransport']!;
    final timeout = port.members.single.parameters.last;

    expect(timeout.named, isTrue);
    expect(timeout.required, isFalse);
    expect(timeout.defaultValue, '30');
  });

  test('reads getters as members the fake satisfies with a field', () async {
    _write(consumer, 'lib/src/ports/transport.dart', '''
abstract class Transport {
  Set<String> get capabilities;
  Future<Result<int, AppFailure>> send();
}
''');

    final port = (await resolve(['Transport']))['Transport']!;

    expect(port.getters.map((member) => member.name), ['capabilities']);
    expect(port.methods.map((member) => member.name), ['send']);
  });

  test('skips static and private members, keeps fields and setters', () async {
    _write(consumer, 'lib/src/ports/registry.dart', '''
abstract class Registry {
  static Future<Result<int, AppFailure>> load() async => Result.ok(0);
  final int capacity;
  int retries = 0;
  Future<Result<int, AppFailure>> read<T>(T seed);
  Future<Result<int, AppFailure>> onEach(void Function(int event) handler);
  Future<Result<int, AppFailure>> _hidden();
}
''');

    final port = (await resolve(['Registry']))['Registry']!;

    expect(port.members.map((member) => '${member.kind.name}:${member.name}'), [
      'getter:capacity',
      'getter:retries',
      'setter:retries',
      'method:read',
      'method:onEach',
    ]);
    final read = port.members.firstWhere((member) => member.name == 'read');
    expect(read.typeParameters.map((parameter) => parameter.name), ['T']);
    // A method type parameter names no declaration to import.
    expect(port.imports.keys, isNot(contains('T')));
    final onEach = port.members.firstWhere((member) => member.name == 'onEach');
    expect(onEach.parameters.single.type, 'void Function(int event)');
  });

  test('keeps a type parameter bound on the member', () async {
    _write(consumer, 'lib/src/ports/registry.dart', '''
abstract class Registry {
  Future<Result<int, AppFailure>> read<T extends num>(T seed);
}
''');

    final port = (await resolve(['Registry']))['Registry']!;
    final read = port.members.single;

    expect(read.typeParameters.single.name, 'T');
    expect(read.typeParameters.single.bound, 'num');
  });

  test('reads members inherited from a supertype in the same library', () async {
    _write(consumer, 'lib/src/ports/transport.dart', '''
abstract interface class Transport {
  Future<Result<int, AppFailure>> send();
  int get retries;
}

abstract interface class HttpTransport implements Transport {
  String get label;
}
''');

    // HttpTransport's own members name no Result: the port verdict itself must
    // see the inherited one.
    final port = (await resolve(['HttpTransport']))['HttpTransport']!;

    expect(port.members.map((member) => '${member.kind.name}:${member.name}'), [
      'getter:label',
      'method:send',
      'getter:retries',
    ]);
  });

  test('reads members inherited through an import and a mixin', () async {
    _write(consumer, 'lib/src/ports/base.dart', '''
abstract interface class Transport {
  Future<Result<int, AppFailure>> send();
}

mixin Logging {
  void log(String message);
}
''');
    _write(consumer, 'lib/src/ports/http_transport.dart', '''
import 'base.dart';

abstract interface class HttpTransport with Logging implements Transport {
  String get label;
}
''');

    final port = (await resolve(['HttpTransport']))['HttpTransport']!;

    expect(port.members.map((member) => '${member.kind.name}:${member.name}'), [
      'getter:label',
      'method:log',
      'method:send',
    ]);
  });

  test('a generic port stays on the entity path', () async {
    _write(consumer, 'lib/src/ports/repository.dart', '''
abstract class Repository<T> {
  Future<Result<T, AppFailure>> load();
}
''');

    expect(await resolve(['Repository']), isEmpty);
  });

  test('maps kernel signature types to their contract libraries', () async {
    _write(consumer, 'lib/src/ports/transport.dart', '''
import 'package:zuraffa_core/zuraffa_core.dart';

abstract interface class Transport {
  Future<Result<int, AppFailure>> send(ZfaContext context);
}
''');

    final port = (await resolve(['Transport']))['Transport']!;

    expect(port.imports['Result'], SpecUrls.zuraffaCore);
    expect(port.imports['AppFailure'], SpecUrls.zuraffaCore);
    expect(port.imports['ZfaContext'], SpecUrls.zuraffaCore);
    // The port's own library is imported explicitly, never twice.
    expect(
      port.imports.values,
      isNot(contains('package:shop_app/src/ports/transport.dart')),
    );
  });

  test('resolves a signature type declared beside the port', () async {
    _write(consumer, 'lib/src/ports/http_transport.dart', '''
abstract interface class HttpTransport {
  Future<Result<HttpReply, AppFailure>> send(HttpRequest request);
}
''');
    _write(
      consumer,
      'lib/src/models/http_reply.dart',
      'final class HttpReply {}\n',
    );
    _write(
      consumer,
      'lib/src/models/http_request.dart',
      'final class HttpRequest {}\n',
    );

    final port = (await resolve(['HttpTransport']))['HttpTransport']!;

    expect(
      port.imports['HttpReply'],
      'package:shop_app/src/models/http_reply.dart',
    );
    expect(
      port.imports['HttpRequest'],
      'package:shop_app/src/models/http_request.dart',
    );
  });

  test('one port never inherits another port\'s imports', () async {
    _write(consumer, 'lib/src/ports/a.dart', '''
abstract interface class AlphaPort {
  Future<Result<AlphaReply, AppFailure>> call();
}
''');
    _write(consumer, 'lib/src/ports/b.dart', '''
abstract interface class BetaPort {
  Future<Result<BetaReply, AppFailure>> call();
}
''');
    _write(
      consumer,
      'lib/src/models/alpha_reply.dart',
      'final class AlphaReply {}\n',
    );
    _write(
      consumer,
      'lib/src/models/beta_reply.dart',
      'final class BetaReply {}\n',
    );

    final ports = await resolve(['AlphaPort', 'BetaPort']);

    expect(ports['AlphaPort']!.imports.keys, contains('AlphaReply'));
    expect(ports['AlphaPort']!.imports.keys, isNot(contains('BetaReply')));
    expect(ports['BetaPort']!.imports.keys, contains('BetaReply'));
    expect(ports['BetaPort']!.imports.keys, isNot(contains('AlphaReply')));
  });

  test('follows a port declared in a part file', () async {
    _write(
      consumer,
      'lib/src/ports/ports.dart',
      "part 'http_transport.dart';\n",
    );
    _write(consumer, 'lib/src/ports/http_transport.dart', '''
part of 'ports.dart';

abstract interface class HttpTransport {
  Future<Result<int, AppFailure>> send();
}
''');

    final port = (await resolve(['HttpTransport']))['HttpTransport']!;

    expect(port.libraryUri, 'package:shop_app/src/ports/ports.dart');
    expect(port.members.single.name, 'send');
  });

  test('a zorphy entity stays on the entity path', () async {
    _write(consumer, 'lib/src/entities/product.dart', '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
}
''');

    expect(await resolve(['Product']), isEmpty);
  });

  test('a concrete class is not a port', () async {
    _write(consumer, 'lib/src/data/http_client.dart', '''
final class HttpClient {
  Future<Result<int, AppFailure>> send() async => Result.ok(1);
}
''');

    expect(await resolve(['HttpClient']), isEmpty);
  });

  test('an abstract class without a Result member is not a port', () async {
    _write(
      consumer,
      'lib/src/services/greeter.dart',
      'abstract class Greeter {\n  String greet();\n}\n',
    );

    expect(await resolve(['Greeter']), isEmpty);
  });

  test('an undeclared target stays on the entity path', () async {
    expect(await resolve(['Mystery']), isEmpty);
  });

  // --- Issue 2171: export barrels, AST parameter types, operator members ---

  test('follows an export barrel to a supertype', () async {
    _write(consumer, 'lib/src/ports/impl.dart', '''
abstract interface class BaseTransport {
  Future<Result<int, AppFailure>> send();
  int get retries;
}
''');
    _write(consumer, 'lib/src/ports/barrel.dart', "export 'impl.dart';\n");
    _write(consumer, 'lib/src/ports/http_transport.dart', '''
import 'barrel.dart';

abstract interface class HttpTransport implements BaseTransport {
  Future<Result<int, AppFailure>> post(String path);
}
''');

    final ports = await resolve(['HttpTransport']);

    expect(ports.keys, ['HttpTransport']);
    final port = ports['HttpTransport']!;
    // The barrel does not declare BaseTransport; only its export does. The
    // supertype's members must still reach the fake.
    expect(port.members.map((member) => '${member.kind.name}:${member.name}'), [
      'method:post',
      'method:send',
      'getter:retries',
    ]);
  });

  test('honors show/hide when following an export barrel', () async {
    _write(consumer, 'lib/src/ports/impl.dart', '''
abstract interface class BaseTransport {
  Future<Result<int, AppFailure>> send();
}

abstract interface class OtherTransport {
  Future<Result<int, AppFailure>> ping();
}
''');
    _write(
      consumer,
      'lib/src/ports/shown_barrel.dart',
      "export 'impl.dart' show BaseTransport;\n",
    );
    _write(
      consumer,
      'lib/src/ports/hidden_barrel.dart',
      "export 'impl.dart' hide BaseTransport;\n",
    );
    _write(consumer, 'lib/src/ports/shown_transport.dart', '''
import 'shown_barrel.dart';

abstract interface class ShownHttpTransport implements BaseTransport {
  Future<Result<int, AppFailure>> post(String path);
}
''');
    _write(consumer, 'lib/src/ports/hidden_transport.dart', '''
import 'hidden_barrel.dart';

abstract interface class HiddenHttpTransport implements BaseTransport {
  Future<Result<int, AppFailure>> post(String path);
}
''');

    // The show clause keeps BaseTransport reachable through the barrel.
    final shown = (await resolve([
      'ShownHttpTransport',
    ]))['ShownHttpTransport']!;
    expect(shown.members.map((member) => member.name), contains('send'));

    // The hide clause removes it: the port is not a resolvable port there.
    expect(await resolve(['HiddenHttpTransport']), isEmpty);
  });

  test(
    'follows an export cycle to a reachable supertype and terminates',
    () async {
      _write(consumer, 'lib/src/ports/impl.dart', '''
abstract interface class CyclicBase {
  Future<Result<int, AppFailure>> send();
}
''');
      // a <-> b cycle; the type lives in impl, reached by walking through b.
      _write(consumer, 'lib/src/ports/a.dart', "export 'b.dart';\n");
      _write(
        consumer,
        'lib/src/ports/b.dart',
        "export 'a.dart';\nexport 'impl.dart';\n",
      );
      _write(consumer, 'lib/src/ports/http_transport.dart', '''
import 'a.dart';

abstract interface class HttpTransport implements CyclicBase {
  Future<Result<int, AppFailure>> post(String path);
}
''');

      final ports = await resolve(['HttpTransport']);

      expect(ports.keys, ['HttpTransport']);
      expect(
        ports['HttpTransport']!.members.map((m) => m.name),
        contains('send'),
      );
    },
  );

  test('reads parameter types from the AST, not a source slice', () async {
    _write(consumer, 'lib/src/ports/probe.dart', '''
import 'package:zuraffa_core/zuraffa_core.dart';

void _noop(int value) {}

abstract interface class Probe {
  Future<Result<int, AppFailure>> a(
    int plain,
    @deprecated int annotated,
    void Function(int) functionTyped,
    void Function(int) defaultedFunction = _noop,
    void onProgress(int count),
  );
}
''');

    final port = (await resolve(['Probe']))['Probe']!;
    final types = {
      for (final parameter in port.members.single.parameters)
        parameter.name: parameter.type,
    };

    expect(types['plain'], 'int');
    // The annotation must not leak into the type.
    expect(types['annotated'], 'int');
    expect(types['functionTyped'], 'void Function(int)');
    expect(types['defaultedFunction'], 'void Function(int)');
    // The declaration-style function parameter keeps its parameter list.
    expect(types['onProgress'], 'void Function(int)');
  });

  test('skips operator members instead of emitting them as methods', () async {
    _write(consumer, 'lib/src/ports/indexed.dart', '''
abstract interface class IndexedStore {
  Future<Result<int, AppFailure>> lookup(int key);
  Object? operator [](int key);
  void operator +(Object other);
}
''');

    final port = (await resolve(['IndexedStore']))['IndexedStore']!;

    // Operators are not regular methods and must not reach the fake.
    expect(port.members.map((member) => '${member.kind.name}:${member.name}'), [
      'method:lookup',
    ]);
  });

  test('does not follow a prefixed export as an unqualified export', () async {
    _write(consumer, 'lib/src/ports/impl.dart', '''
abstract interface class BaseTransport {
  Future<Result<int, AppFailure>> send();
}
''');
    _write(
      consumer,
      'lib/src/ports/prefixed_barrel.dart',
      "export 'impl.dart' as shadow;\n",
    );
    _write(consumer, 'lib/src/ports/http_transport.dart', '''
import 'prefixed_barrel.dart';

abstract interface class HttpTransport implements BaseTransport {
  Future<Result<int, AppFailure>> post(String path);
}
''');

    // A prefixed export exposes BaseTransport only as `shadow.BaseTransport`,
    // never unqualified, so the supertype is not visible and the port stays on
    // the entity path.
    expect(await resolve(['HttpTransport']), isEmpty);
  });

  test(
    'rebuilds a declaration-style function type keeping named parameters',
    () async {
      _write(consumer, 'lib/src/ports/probe.dart', '''
abstract interface class Probe {
  Future<Result<int, AppFailure>> a(
    void onProgress({required int count}),
    void onProgressOptional({int count}),
  );
}
''');

      final port = (await resolve(['Probe']))['Probe']!;
      final types = {
        for (final parameter in port.members.single.parameters)
          parameter.name: parameter.type,
      };

      // The rebuild keeps the named grouping and required-ness instead of
      // collapsing to positional types.
      expect(types['onProgress'], 'void Function({required int count})');
      expect(types['onProgressOptional'], 'void Function({int count})');
    },
  );
}

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
