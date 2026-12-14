import 'package:zuraffa/zuraffa.dart';

import '../intents/agent_intents.dart';

class CancelSessionUseCase {
  Future<Result<void, AppFailure>> call(
    CancelSessionIntent intent,
    ZfaContext ctx,
  ) async => Result<void, AppFailure>.ok(null);
}
