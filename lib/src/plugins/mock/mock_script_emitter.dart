/// Emits the shared `MockScript` driver a port fake replays through.
///
/// The cassette, the recorded call log and the scenario driver are the same
/// for every port, so the driver is one artifact per run, never one per fake.
/// Emission is 100% `package:code_builder` (AGENTS.md rule 2) and deterministic
/// (rule 3).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';

/// Emits `lib/src/testing/mock_script.dart`.
final class MockScriptEmitter {
  /// Creates the driver emitter.
  const MockScriptEmitter();

  /// The driver artifact every fake imports, relative to the consumer root.
  static const String path = 'lib/src/testing/mock_script.dart';

  /// The shared driver every fake replays through.
  ///
  /// Emitted once per run: the cassette, the recorded call log and the scenario
  /// driver are the same for every port, so a second fake reuses this file.
  static Library driverLibrary() => Library((b) {
    b.directives.addAll([
      Directive.import(SpecUrls.zuraffaCore),
      Directive.import(SpecUrls.zuraffaCoreTesting),
    ]);
    b.body.addAll([
      _mockStep(),
      _mockReturn(),
      _mockThrow(),
      _mockScript(),
      _mockCall(),
      _mockCallLog(),
      _mockScenarioDriver(),
    ]);
  });

  static Class _mockStep() => Class((c) {
    c.name = 'MockStep';
    c.sealed = true;
    c.types.add(refer('T'));
    c.constructors.add(Constructor((ctor) => ctor..constant = true));
  });

  static Class _mockReturn() => Class((c) {
    c.name = 'MockReturn';
    c.modifier = ClassModifier.final$;
    c.types.add(refer('T'));
    c.extend = _generic('MockStep', [refer('T')]);
    c.fields.add(finalField(name: 'value', type: refer('T')));
    c.constructors.add(
      Constructor((ctor) {
        ctor.constant = true;
        ctor.requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'value'
              ..toThis = true,
          ),
        );
      }),
    );
  });

  static Class _mockThrow() => Class((c) {
    c.name = 'MockThrow';
    c.modifier = ClassModifier.final$;
    c.types.add(refer('T'));
    c.extend = _generic('MockStep', [refer('T')]);
    c.fields.add(finalField(name: 'failure', type: refer('AppFailure')));
    c.constructors.add(
      Constructor((ctor) {
        ctor.constant = true;
        ctor.requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'failure'
              ..toThis = true,
          ),
        );
      }),
    );
  });

  static Class _mockScript() => Class((c) {
    c.name = 'MockScript';
    c.modifier = ClassModifier.final$;
    c.types.add(refer('T'));
    c.fields.addAll([
      finalField(name: 'port', type: refer('String')),
      Field((f) {
        f.name = '_steps';
        f.modifier = FieldModifier.final$;
        f.type = _generic('List', [
          _generic('MockStep', [refer('T')]),
        ]);
      }),
      Field((f) {
        f.name = '_consumed';
        f.type = refer('int');
        f.assignment = Code('0');
      }),
    ]);
    c.constructors.add(
      Constructor((ctor) {
        ctor.optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'port'
              ..named = true
              ..required = true
              ..toThis = true,
          ),
        );
        ctor.optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'steps'
              ..named = true
              ..required = true
              ..type = _generic('List', [
                _generic('MockStep', [refer('T')]),
              ]),
          ),
        );
        ctor.initializers.add(Code('_steps = List<MockStep<T>>.of(steps)'));
      }),
    );
    c.methods.addAll([
      Method((m) {
        m.name = 'consumed';
        m.type = MethodType.getter;
        m.lambda = true;
        m.returns = refer('int');
        m.body = Code('_consumed');
      }),
      Method((m) {
        m.name = 'isExhausted';
        m.type = MethodType.getter;
        m.lambda = true;
        m.returns = refer('bool');
        m.body = Code('_consumed >= _steps.length');
      }),
      Method((m) {
        m.name = 'next';
        m.returns = _generic('MockStep', [refer('T')]);
        m.body = Code(r'''
if (isExhausted) {
  return MockThrow<T>(
    AppFailure.unexpected(
      message:
          'replay consumed $_consumed of ${_steps.length} recorded steps',
      code: 'port.replayExhausted',
    ),
  );
}
return _steps[_consumed++];''');
      }),
      Method((m) {
        m.name = 'rewind';
        m.returns = refer('void');
        m.body = Code('_consumed = 0;');
      }),
    ]);
  });

  static Class _mockCall() => Class((c) {
    c.name = 'MockCall';
    c.modifier = ClassModifier.final$;
    c.fields.addAll([
      finalField(name: 'port', type: refer('String')),
      finalField(name: 'operation', type: refer('String')),
      finalField(
        name: 'arguments',
        type: _generic('Map', [refer('String'), refer('Object?')]),
      ),
    ]);
    c.constructors.add(
      Constructor((ctor) {
        ctor.constant = true;
        ctor.optionalParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'port'
              ..named = true
              ..required = true
              ..toThis = true,
          ),
          Parameter(
            (p) => p
              ..name = 'operation'
              ..named = true
              ..required = true
              ..toThis = true,
          ),
        ]);
        ctor.optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'arguments'
              ..named = true
              ..toThis = true
              ..defaultTo = Code('const <String, Object?>{}'),
          ),
        );
      }),
    );
    c.methods.add(
      Method((m) {
        m.name = 'toString';
        m.returns = refer('String');
        m.annotations.add(refer('override'));
        m.lambda = true;
        m.body = Code(r"'$port.$operation($arguments)'");
      }),
    );
  });

  static Class _mockCallLog() => Class((c) {
    c.name = 'MockCallLog';
    c.modifier = ClassModifier.final$;
    c.fields.add(
      Field((f) {
        f.name = '_calls';
        f.modifier = FieldModifier.final$;
        f.type = _generic('List', [refer('MockCall')]);
        f.assignment = Code('<MockCall>[]');
      }),
    );
    c.methods.addAll([
      Method((m) {
        m.name = 'calls';
        m.type = MethodType.getter;
        m.lambda = true;
        m.returns = _generic('List', [refer('MockCall')]);
        m.body = Code('List<MockCall>.unmodifiable(_calls)');
      }),
      Method((m) {
        m.name = 'length';
        m.type = MethodType.getter;
        m.lambda = true;
        m.returns = refer('int');
        m.body = Code('_calls.length');
      }),
      Method((m) {
        m.name = 'last';
        m.type = MethodType.getter;
        m.lambda = true;
        m.returns = refer('MockCall');
        m.body = Code('_calls.last');
      }),
      Method((m) {
        m.name = 'add';
        m.returns = refer('void');
        m.requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'call'
              ..type = refer('MockCall'),
          ),
        );
        m.body = Code('_calls.add(call);');
      }),
    ]);
  });

  static Class _mockScenarioDriver() => Class((c) {
    c.name = 'MockScenarioDriver';
    c.modifier = ClassModifier.final$;
    c.fields.add(finalField(name: 'policy', type: refer('MockScenarioPolicy')));
    c.constructors.add(
      Constructor((ctor) {
        ctor.requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'policy'
              ..toThis = true,
          ),
        );
      }),
    );
    c.methods.add(
      Method((m) {
        m.name = 'run';
        m.types.add(refer('T'));
        m.modifier = MethodModifier.async;
        m.returns = _generic('Future', [refer('T')]);
        m.optionalParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'port'
              ..named = true
              ..required = true
              ..type = refer('String'),
          ),
          Parameter(
            (p) => p
              ..name = 'nominal'
              ..named = true
              ..required = true
              ..type = FunctionType(
                (f) => f..returnType = _generic('Future', [refer('T')]),
              ),
          ),
          Parameter(
            (p) => p
              ..name = 'onFailure'
              ..named = true
              ..required = true
              ..type = FunctionType((f) {
                f.returnType = refer('T');
                f.requiredParameters.add(refer('AppFailure'));
              }),
          ),
          Parameter(
            (p) => p
              ..name = 'onEmpty'
              ..named = true
              ..type = FunctionType((f) {
                f.returnType = refer('T');
                f.isNullable = true;
              }),
          ),
        ]);
        m.body = Code(
          '\nswitch (policy) {\n  case MockScenarioPolicy.happyPath:\n    return nominal();\n  case MockScenarioPolicy.empty:\n    return onEmpty?.call() ?? nominal();\n  case MockScenarioPolicy.failure:\n    return onFailure(\n      AppFailure.network(\n        message: \'scenario failing\',\n        code: \'port.unavailable\',\n      ),\n    );\n  case MockScenarioPolicy.timeout:\n    return onFailure(\n      AppFailure.timeout(message: \'scenario timed out\', code: \'port.timeout\'),\n    );\n  case MockScenarioPolicy.cancelled:\n    return onFailure(\n      AppFailure.cancelled(\n        message: \'scenario cancelled\',\n        code: \'port.cancelled\',\n      ),\n    );\n}',
        );
      }),
    );
    // Synchronous twin of [run]: a port with sync scripted methods replays
    // through it so the scenario policy still applies without awaiting
    // (issue #2151 — the old sync path bypassed the driver entirely).
    c.methods.add(
      Method((m) {
        m.name = 'runSync';
        m.types.add(refer('T'));
        m.returns = refer('T');
        m.optionalParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'port'
              ..named = true
              ..required = true
              ..type = refer('String'),
          ),
          Parameter(
            (p) => p
              ..name = 'nominal'
              ..named = true
              ..required = true
              ..type = FunctionType((f) => f..returnType = refer('T')),
          ),
          Parameter(
            (p) => p
              ..name = 'onFailure'
              ..named = true
              ..required = true
              ..type = FunctionType((f) {
                f.returnType = refer('T');
                f.requiredParameters.add(refer('AppFailure'));
              }),
          ),
          Parameter(
            (p) => p
              ..name = 'onEmpty'
              ..named = true
              ..type = FunctionType((f) {
                f.returnType = refer('T');
                f.isNullable = true;
              }),
          ),
        ]);
        m.body = Code(
          '\nswitch (policy) {\n  case MockScenarioPolicy.happyPath:\n    return nominal();\n  case MockScenarioPolicy.empty:\n    return onEmpty?.call() ?? nominal();\n  case MockScenarioPolicy.failure:\n    return onFailure(\n      AppFailure.network(\n        message: \'scenario failing\',\n        code: \'port.unavailable\',\n      ),\n    );\n  case MockScenarioPolicy.timeout:\n    return onFailure(\n      AppFailure.timeout(message: \'scenario timed out\', code: \'port.timeout\'),\n    );\n  case MockScenarioPolicy.cancelled:\n    return onFailure(\n      AppFailure.cancelled(\n        message: \'scenario cancelled\',\n        code: \'port.cancelled\',\n      ),\n    );\n}',
        );
      }),
    );
  });

  static TypeReference _generic(String symbol, List<Reference> types) =>
      TypeReference(
        (b) => b
          ..symbol = symbol
          ..types.addAll(types),
      );
}
