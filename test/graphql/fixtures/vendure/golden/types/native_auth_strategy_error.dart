import 'package:zorphy_annotation/zorphy_annotation.dart';

import './error_code.dart';

part 'native_auth_strategy_error.zorphy.dart';

@ZorphyValue()
abstract class $NativeAuthStrategyError {
  ErrorCode get errorCode;
  String get message;
}
