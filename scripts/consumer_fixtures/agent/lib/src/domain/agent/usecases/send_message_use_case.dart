import 'package:zuraffa/zuraffa.dart';

import '../../entities/agent_session/agent_session.dart';
import '../intents/agent_intents.dart';

class SendMessageUseCase {
  Future<Result<AgentSession, AppFailure>> call(
    SendMessageIntent intent,
    ZfaContext ctx,
  ) async => Result<AgentSession, AppFailure>.ok(
    AgentSession.fromTrusted(id: intent.sessionId, title: intent.prompt),
  );
}
