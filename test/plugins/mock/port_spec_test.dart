import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

/// A port with a getter, a method and a setter-only member, in declaration order.
PortSpec _mixedPort() => const PortSpec(
  name: 'HttpTransport',
  libraryUri: 'package:shop_app/src/ports/http_transport.dart',
  imports: {
    'Result': 'package:zuraffa_core/zuraffa_core.dart',
    'AppFailure': 'package:zuraffa_core/zuraffa_core.dart',
  },
  members: [
    PortMemberSpec(
      name: 'capabilities',
      kind: PortMemberKind.getter,
      returnType: 'Set<int>',
    ),
    PortMemberSpec(
      name: 'send',
      kind: PortMemberKind.method,
      returnType: 'Future<void>',
      parameters: [
        PortParameterSpec(
          name: 'request',
          type: 'HttpTransportRequest',
          named: false,
          required: true,
        ),
      ],
    ),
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
  ],
);

/// A port whose getter `count` is paired with a setter of the same name.
PortSpec _pairedPort() => const PortSpec(
  name: 'Counter',
  libraryUri: 'package:shop_app/src/ports/counter.dart',
  members: [
    PortMemberSpec(
      name: 'count',
      kind: PortMemberKind.getter,
      returnType: 'int',
    ),
    PortMemberSpec(
      name: 'count',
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
  ],
);

void main() {
  group('PortMemberKind', () {
    test('has exactly getter, setter and method', () {
      expect(PortMemberKind.values, [
        PortMemberKind.getter,
        PortMemberKind.setter,
        PortMemberKind.method,
      ]);
    });
  });

  group('PortParameterSpec', () {
    test('toString names the type, named-ness and required-ness', () {
      final parameter = const PortParameterSpec(
        name: 'context',
        type: 'ZfaContext',
        named: true,
        required: true,
      );

      expect(
        parameter.toString(),
        'PortParameterSpec(context: ZfaContext, named: true, required: true)',
      );
    });

    test('an omitted type prints as implicit dynamic', () {
      final parameter = const PortParameterSpec(
        name: 'raw',
        named: false,
        required: true,
      );

      expect(parameter.type, isNull);
      expect(
        parameter.toString(),
        'PortParameterSpec(raw: dynamic, named: false, required: true)',
      );
    });

    test('carries the declared default-value source and optional-ness', () {
      final parameter = const PortParameterSpec(
        name: 'limit',
        type: 'int',
        named: true,
        required: false,
        defaultValue: '20',
      );

      expect(parameter.defaultValue, '20');
      expect(parameter.required, isFalse);
      expect(parameter.named, isTrue);
    });
  });

  group('PortTypeParameterSpec', () {
    test('toString is the bare name when there is no bound', () {
      expect(const PortTypeParameterSpec(name: 'T').toString(), 'T');
    });

    test('toString keeps the declared bound', () {
      expect(
        const PortTypeParameterSpec(name: 'T', bound: 'num').toString(),
        'T extends num',
      );
    });
  });

  group('PortMemberSpec', () {
    test('the kind predicates agree with the declared kind', () {
      final method = const PortMemberSpec(
        name: 'send',
        kind: PortMemberKind.method,
        returnType: 'void',
      );
      final getter = const PortMemberSpec(
        name: 'capabilities',
        kind: PortMemberKind.getter,
        returnType: 'Set<int>',
      );
      final setter = const PortMemberSpec(
        name: 'retries',
        kind: PortMemberKind.setter,
      );

      expect(method.isMethod, isTrue);
      expect(method.isGetter, isFalse);
      expect(method.isSetter, isFalse);
      expect(getter.isGetter, isTrue);
      expect(setter.isSetter, isTrue);
    });

    test('defaults to no parameters and no type parameters', () {
      final member = const PortMemberSpec(
        name: 'ping',
        kind: PortMemberKind.method,
        returnType: 'void',
      );

      expect(member.parameters, isEmpty);
      expect(member.typeParameters, isEmpty);
      expect(member.isMethod, isTrue);
    });

    test('toString prints the return type, or a question mark when absent', () {
      expect(
        const PortMemberSpec(
          name: 'ping',
          kind: PortMemberKind.method,
          returnType: 'void',
        ).toString(),
        'PortMemberSpec(ping: void)',
      );
      expect(
        const PortMemberSpec(name: 'x', kind: PortMemberKind.getter).toString(),
        'PortMemberSpec(x: ?)',
      );
    });
  });

  group('PortSpec', () {
    test('snakeName and fakeName derive from the port name', () {
      expect(_mixedPort().snakeName, 'http_transport');
      expect(_mixedPort().fakeName, 'FakeHttpTransport');
    });

    test('methods and getters partition the members by kind, in order', () {
      final port = _mixedPort();

      expect(port.methods.map((member) => member.name), ['send']);
      expect(port.getters.map((member) => member.name), ['capabilities']);
    });

    test('hasSetterFor is true only when a same-named setter exists', () {
      expect(_pairedPort().hasSetterFor(_pairedPort().getters.first), isTrue);
      expect(_mixedPort().hasSetterFor(_mixedPort().getters.first), isFalse);
    });

    test('imports default to empty and members keep declaration order', () {
      const port = PortSpec(
        name: 'Bare',
        libraryUri: 'package:shop_app/src/ports/bare.dart',
        members: [
          PortMemberSpec(
            name: 'first',
            kind: PortMemberKind.method,
            returnType: 'void',
          ),
          PortMemberSpec(
            name: 'second',
            kind: PortMemberKind.method,
            returnType: 'void',
          ),
        ],
      );

      expect(port.imports, isEmpty);
      expect(port.methods.map((member) => member.name), ['first', 'second']);
    });
  });
}
