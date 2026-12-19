import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';

void main() {
  test('backpressure names the kernel factory it emits', () {
    expect(UseCaseBackpressure.dropOldest.factoryName, 'dropOldest');
    expect(UseCaseBackpressure.dropLatest.factoryName, 'dropLatest');
    expect(UseCaseBackpressure.failOnOverflow.factoryName, 'failOnOverflow');
  });

  test('replay policy keeps the kernel enum spelling', () {
    expect(UseCaseReplayPolicy.safe.kernelName, 'safe');
    expect(UseCaseReplayPolicy.unsafe.kernelName, 'unsafe');
  });

  test('streaming defaults are a bounded, backpressured fan-out', () {
    const spec = UseCaseStreamingSpec(
      serviceField: '_offers',
      sourceMethod: 'watchOffers',
      itemMethod: 'compare',
    );
    expect(spec.poolSize, 4);
    expect(spec.capacity, 16);
    expect(spec.backpressure, UseCaseBackpressure.dropOldest);
    expect(spec.perItemTimeoutMs, isNull);
  });

  test('store freshness defaults to the output type and updatedAt', () {
    const spec = UseCaseStoreFreshnessSpec(
      serviceField: '_prices',
      portMethod: 'fetch',
      keyExpression: 'intent.id',
      freshnessWindow: Duration(minutes: 1),
    );
    expect(spec.storeType, isNull);
    expect(spec.freshField, 'updatedAt');
  });
}
