import 'package:zorphy_annotation/zorphy_annotation.dart';

import './native_auth_strategy_error.dart';
import './success.dart';
part 'refresh_customer_verification_result.zorphy.dart';

@ZorphyUnion()
abstract class $RefreshCustomerVerificationResult
    implements RefreshCustomerVerificationResultGraphqlWire {}

abstract interface class RefreshCustomerVerificationResultGraphqlWire {
  static ZorphyBoundaryResult<RefreshCustomerVerificationResultGraphqlWire>
  fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) => decodeRefreshCustomerVerificationResultFromGraphqlWire(wire);

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
}

@ZorphyValue()
abstract class $RefreshCustomerVerificationResult$NativeAuthStrategyError
    implements $RefreshCustomerVerificationResult {
  $NativeAuthStrategyError get nativeAuthStrategyError;
}

@ZorphyValue()
abstract class $RefreshCustomerVerificationResult$Success
    implements $RefreshCustomerVerificationResult {
  $Success get success;
}

ZorphyBoundaryResult<RefreshCustomerVerificationResult>
decodeRefreshCustomerVerificationResultFromGraphqlWire(
  Map<String, Object?> wire,
) {
  final typename = wire['__typename'];
  switch (typename) {
    case 'NativeAuthStrategyError':
      return NativeAuthStrategyError.fromWire(wire).fold(
        (value) => BoundaryOk<RefreshCustomerVerificationResult>(
          RefreshCustomerVerificationResultNativeAuthStrategyError.fromTrusted(
            nativeAuthStrategyError: value,
          ),
        ),
        (error) => BoundaryErr<RefreshCustomerVerificationResult>(
          targetType: 'RefreshCustomerVerificationResult',
          violations: error.violations,
        ),
      );
    case 'Success':
      return Success.fromWire(wire).fold(
        (value) => BoundaryOk<RefreshCustomerVerificationResult>(
          RefreshCustomerVerificationResultSuccess.fromTrusted(success: value),
        ),
        (error) => BoundaryErr<RefreshCustomerVerificationResult>(
          targetType: 'RefreshCustomerVerificationResult',
          violations: error.violations,
        ),
      );
    default:
      return BoundaryErr<RefreshCustomerVerificationResult>(
        targetType: 'RefreshCustomerVerificationResult',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/__typename',
            expected: 'a known member of RefreshCustomerVerificationResult',
            actual: typename == null ? 'null' : '$typename',
          ),
        ],
      );
  }
}
