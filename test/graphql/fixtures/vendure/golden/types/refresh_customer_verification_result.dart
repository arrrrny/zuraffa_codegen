part 'refresh_customer_verification_result.zorphy.dart';import 'package:zorphy_annotation/zorphy_annotation.dart';import './native_auth_strategy_error.dart';import './success.dart';@ZorphyUnion() abstract class $$RefreshCustomerVerificationResult {const $$RefreshCustomerVerificationResult();

factory $$RefreshCustomerVerificationResult.nativeAuthStrategyError($NativeAuthStrategyError nativeAuthStrategyError) = $RefreshCustomerVerificationResult$NativeAuthStrategyError;

factory $$RefreshCustomerVerificationResult.success($Success success) = $RefreshCustomerVerificationResult$Success;

static ZorphyBoundaryResult<$$RefreshCustomerVerificationResult> fromGraphqlWire(Map<String, Object?> wire) {final typename = wire['__typename'];
switch (typename) {
  case 'NativeAuthStrategyError':
    return $NativeAuthStrategyError.fromWire(wire).fold(
      (value) => BoundaryOk<$$RefreshCustomerVerificationResult>($$RefreshCustomerVerificationResult.nativeAuthStrategyError(value)),
      (error) => BoundaryErr<$$RefreshCustomerVerificationResult>(
        targetType: '$$RefreshCustomerVerificationResult',
        violations: error.violations,
      ),
    );
  case 'Success':
    return $Success.fromWire(wire).fold(
      (value) => BoundaryOk<$$RefreshCustomerVerificationResult>($$RefreshCustomerVerificationResult.success(value)),
      (error) => BoundaryErr<$$RefreshCustomerVerificationResult>(
        targetType: '$$RefreshCustomerVerificationResult',
        violations: error.violations,
      ),
    );
  default:
    return BoundaryErr<$$RefreshCustomerVerificationResult>(
      targetType: '$$RefreshCustomerVerificationResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/__typename',
          expected: 'a known member of $$RefreshCustomerVerificationResult',
          actual: typename == null ? 'null' : '$typename',
        ),
      ],
    );
}}
}
@ZorphyValue() abstract class $RefreshCustomerVerificationResult$NativeAuthStrategyError implements $$RefreshCustomerVerificationResult {$NativeAuthStrategyError get nativeAuthStrategyError;
}
@ZorphyValue() abstract class $RefreshCustomerVerificationResult$Success implements $$RefreshCustomerVerificationResult {$Success get success;
}
