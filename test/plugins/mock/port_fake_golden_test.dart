import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_script_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_fake_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

/// The port fake's bytes are the contract: a change to the emitted shape must
/// be a deliberate, reviewed edit to these constants, never an accident. The
/// same rule the entity mock emitter's golden follows.
const _port = PortSpec(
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

const _expectedDriver = r'''
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

sealed class MockStep<T> {
  const MockStep();
}

final class MockReturn<T> extends MockStep<T> {
  const MockReturn(this.value);

  final T value;
}

final class MockThrow<T> extends MockStep<T> {
  const MockThrow(this.failure);

  final AppFailure failure;
}

final class MockScript<T> {
  MockScript({required this.port, required List<MockStep<T>> steps})
    : _steps = List<MockStep<T>>.of(steps);

  final String port;

  final List<MockStep<T>> _steps;

  int _consumed = 0;

  int get consumed => _consumed;

  bool get isExhausted => _consumed >= _steps.length;

  MockStep<T> next() {
    if (isExhausted) {
      return MockThrow<T>(
        AppFailure.unexpected(
          message:
              'replay consumed $_consumed of ${_steps.length} recorded steps',
          code: 'port.replayExhausted',
        ),
      );
    }
    return _steps[_consumed++];
  }

  void rewind() {
    _consumed = 0;
  }
}

final class MockCall {
  const MockCall({
    required this.port,
    required this.operation,
    this.arguments = const <String, Object?>{},
  });

  final String port;

  final String operation;

  final Map<String, Object?> arguments;

  @override
  String toString() => '$port.$operation($arguments)';
}

final class MockCallLog {
  final List<MockCall> _calls = <MockCall>[];

  List<MockCall> get calls => List<MockCall>.unmodifiable(_calls);

  int get length => _calls.length;

  MockCall get last => _calls.last;

  void add(MockCall call) {
    _calls.add(call);
  }
}

final class MockScenarioDriver {
  MockScenarioDriver(this.policy);

  final MockScenarioPolicy policy;

  Future<T> run<T>({
    required String port,
    required Future<T> Function() nominal,
    required T Function(AppFailure) onFailure,
    T Function()? onEmpty,
  }) async {
    switch (policy) {
      case MockScenarioPolicy.happyPath:
        return nominal();
      case MockScenarioPolicy.empty:
        return onEmpty?.call() ?? nominal();
      case MockScenarioPolicy.failure:
        return onFailure(
          AppFailure.network(
            message: 'scenario failing',
            code: 'port.unavailable',
          ),
        );
      case MockScenarioPolicy.timeout:
        return onFailure(
          AppFailure.timeout(
            message: 'scenario timed out',
            code: 'port.timeout',
          ),
        );
      case MockScenarioPolicy.cancelled:
        return onFailure(
          AppFailure.cancelled(
            message: 'scenario cancelled',
            code: 'port.cancelled',
          ),
        );
    }
  }

  T runSync<T>({
    required String port,
    required T Function() nominal,
    required T Function(AppFailure) onFailure,
    T Function()? onEmpty,
  }) {
    switch (policy) {
      case MockScenarioPolicy.happyPath:
        return nominal();
      case MockScenarioPolicy.empty:
        return onEmpty?.call() ?? nominal();
      case MockScenarioPolicy.failure:
        return onFailure(
          AppFailure.network(
            message: 'scenario failing',
            code: 'port.unavailable',
          ),
        );
      case MockScenarioPolicy.timeout:
        return onFailure(
          AppFailure.timeout(
            message: 'scenario timed out',
            code: 'port.timeout',
          ),
        );
      case MockScenarioPolicy.cancelled:
        return onFailure(
          AppFailure.cancelled(
            message: 'scenario cancelled',
            code: 'port.cancelled',
          ),
        );
    }
  }
}
''';

const _expectedFake = r'''
import 'package:shop_app/src/ports/capability.dart';
import 'package:shop_app/src/ports/http_transport.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import '../mock_script.dart';

final class FakeHttpTransport implements HttpTransport {
  FakeHttpTransport({
    required this.capabilities,
    MockScript<Result<HttpTransportResponse, AppFailure>>? send,
    MockScenarioPolicy policy = MockScenarioPolicy.happyPath,
  }) : _driver = MockScenarioDriver(policy),
       _sendScript =
           send ??
           MockScript<Result<HttpTransportResponse, AppFailure>>(
             port: 'HttpTransport',
             steps: const [],
           );

  @override
  final Set<HttpCapability> capabilities;

  final MockCallLog calls = MockCallLog();

  final MockScenarioDriver _driver;

  final MockScript<Result<HttpTransportResponse, AppFailure>> _sendScript;

  @override
  Future<Result<HttpTransportResponse, AppFailure>> send(
    HttpTransportRequest request, {
    required ZfaContext context,
  }) async {
    final abort = context.abortFailure;
    if (abort != null) {
      return Result<HttpTransportResponse, AppFailure>.err(abort);
    }
    calls.add(
      MockCall(
        port: 'HttpTransport',
        operation: 'send',
        arguments: <String, Object?>{'request': request, 'context': context},
      ),
    );
    return _driver.run<Result<HttpTransportResponse, AppFailure>>(
      port: 'HttpTransport',
      nominal: () async {
        final step = _sendScript.next();
        return switch (step) {
          MockReturn<Result<HttpTransportResponse, AppFailure>>(:final value) =>
            value,
          MockThrow<Result<HttpTransportResponse, AppFailure>>(
            :final failure,
          ) =>
            Result<HttpTransportResponse, AppFailure>.err(failure),
        };
      },
      onFailure: (failure) =>
          Result<HttpTransportResponse, AppFailure>.err(failure),
      onEmpty: () => Result<HttpTransportResponse, AppFailure>.err(
        AppFailure.notFound(
          message: 'scenario empty for HttpTransport.send',
          code: 'port.empty',
        ),
      ),
    );
  }

  @override
  void ping() {
    throw UnimplementedError('FakeHttpTransport.ping is not scripted');
  }
}
''';

void main() {
  test('pins the shared driver bytes', () {
    expect(
      CodeBuilderFactory.emit(MockScriptEmitter.driverLibrary()),
      _expectedDriver,
    );
  });

  test('pins the port fake bytes', () {
    expect(
      CodeBuilderFactory.emit(const FakePortEmitter(port: _port).fakeLibrary()),
      _expectedFake,
    );
  });
}
