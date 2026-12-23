import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

/// [PortSpec] is the generator-facing view of a capability port: the fake
/// emitter is a pure function of it, so its derived names and member filters
/// are pinned here.
PortSpec _httpPort() => const PortSpec(
  name: 'HttpTransport',
  libraryUri: 'package:shop_app/src/ports/http_transport.dart',
  imports: {'Result': 'package:zuraffa_core/zuraffa_core.dart'},
  members: [
    PortMemberSpec(
      name: 'capabilities',
      kind: PortMemberKind.getter,
      returnType: 'Set<String>',
    ),
    PortMemberSpec(name: 'capabilities', kind: PortMemberKind.setter),
    PortMemberSpec(
      name: 'send',
      kind: PortMemberKind.method,
      returnType: 'Future<void>',
      parameters: [
        PortParameterSpec(
          name: 'body',
          type: 'String',
          named: false,
          required: true,
        ),
      ],
      typeParameters: [PortTypeParameterSpec(name: 'T', bound: 'num')],
    ),
    PortMemberSpec(
      name: 'ping',
      kind: PortMemberKind.getter,
      returnType: 'void',
    ),
  ],
);

void main() {
  group('PortSpec', () {
    test('derives the file stem and the fake name from the port', () {
      final port = _httpPort();

      expect(port.snakeName, 'http_transport');
      expect(port.fakeName, 'FakeHttpTransport');
      expect(port.libraryUri, isNotEmpty);
    });

    test('keeps declaration order when filtering members', () {
      final port = _httpPort();

      expect(port.methods.map((m) => m.name), ['send']);
      expect(port.getters.map((m) => m.name), ['capabilities', 'ping']);
    });

    test('a setter is only found for the getter it mutates', () {
      final port = _httpPort();
      final getters = port.getters.toList();

      expect(port.hasSetterFor(getters[0]), isTrue); // capabilities
      expect(port.hasSetterFor(getters[1]), isFalse); // ping
    });

    test('imports default to none and are carried as declared', () {
      const bare = PortSpec(name: 'Clock', libraryUri: 'p', members: []);

      expect(bare.imports, isEmpty);
      expect(_httpPort().imports, {
        'Result': 'package:zuraffa_core/zuraffa_core.dart',
      });
    });
  });

  group('PortMemberSpec', () {
    test('kind is what the shape predicates read', () {
      const getter = PortMemberSpec(name: 'count', kind: PortMemberKind.getter);
      const setter = PortMemberSpec(name: 'count', kind: PortMemberKind.setter);
      const method = PortMemberSpec(name: 'bump', kind: PortMemberKind.method);

      expect(
        (getter.isGetter, getter.isMethod, getter.isSetter),
        (true, false, false),
      );
      expect(
        (setter.isGetter, setter.isMethod, setter.isSetter),
        (false, false, true),
      );
      expect(
        (method.isGetter, method.isMethod, method.isSetter),
        (false, true, false),
      );
    });

    test('parameters and type parameters default to empty', () {
      const member = PortMemberSpec(name: 'ping', kind: PortMemberKind.method);

      expect(member.parameters, isEmpty);
      expect(member.typeParameters, isEmpty);
      expect(member.returnType, isNull);
    });

    test('toString names the member and its return type', () {
      expect(
        const PortMemberSpec(
          name: 'send',
          kind: PortMemberKind.method,
          returnType: 'void',
        ).toString(),
        'PortMemberSpec(send: void)',
      );
      expect(
        const PortMemberSpec(name: 'x', kind: PortMemberKind.getter).toString(),
        'PortMemberSpec(x: ?)',
      );
    });
  });

  group('parameter and type-parameter specs', () {
    test('a parameter prints its declared type or dynamic', () {
      expect(
        const PortParameterSpec(
          name: 'body',
          type: 'String',
          named: false,
          required: true,
        ).toString(),
        'PortParameterSpec(body: String, named: false, required: true)',
      );
      expect(
        const PortParameterSpec(
          name: 'ctx',
          named: true,
          required: false,
          defaultValue: 'null',
        ).toString(),
        'PortParameterSpec(ctx: dynamic, named: true, required: false)',
      );
    });

    test('a type parameter prints its bound only when it has one', () {
      expect(const PortTypeParameterSpec(name: 'T').toString(), 'T');
      expect(
        const PortTypeParameterSpec(name: 'T', bound: 'num').toString(),
        'T extends num',
      );
    });
  });
}
