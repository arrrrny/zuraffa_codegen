part of 'xray_seam_factory.dart';

extension XrayTestFixtures on XraySeamFactory {
  Class _fakeUiHookClass() => Class((c) {
    c
      ..name = '_FakeUiHook'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('ZfaXrayUiHook'))
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'treeJson'
            ..returns = refer('Map<String, Object?>')
            ..annotations.add(refer('override'))
            ..body = const Code(
              'return <String, Object?>{\n'
              "  'root': <String, Object?>{\n"
              "    'contractId': 'home.screen',\n"
              "    'type': 'screen',\n"
              '  },\n'
              '};',
            ),
        ),
        Method(
          (m) => m
            ..name = 'diffJson'
            ..returns = refer('Map<String, Object?>')
            ..annotations.add(refer('override'))
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'before'
                  ..type = refer('Map<String, Object?>'),
              ),
              Parameter(
                (p) => p
                  ..name = 'after'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..body = const Code(
              'return <String, Object?>{\n'
              "  'before': before,\n"
              "  'after': after,\n"
              "  'added': const <String>[],\n"
              "  'removed': const <String>[],\n"
              "  'changed': const <String>[],\n"
              '};',
            ),
        ),
      ]);
  });
}
