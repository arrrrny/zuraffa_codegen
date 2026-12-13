# Capability Ports and progress streaming

This page documents the two v8 shapes a transport library (HTTP, GraphQL,
WebSocket, sync outbox) is written against. Both are enforced by the proof
rules in `AGENTS.md`, so a library that follows them stays `zfa proof check`
clean.

## Capability Ports

A **capability port** is the interface a domain or application layer depends
on: a `*Service` with no implementation detail in it.

Two rules define it (`ZFA006` / `ZFA005`):

1. **Every method takes `ZfaContext` as its last parameter.** The context
   carries cancellation, tracing, the clock and the budget; a method that does
   not take it cannot be cancelled and cannot be traced.
2. **Every method returns `Result<T, AppFailure>`** (or a `Future` / `Stream`
   of one). A thrown exception is not a domain outcome; a failure is a value.

```dart
abstract interface class OrdersService {
  Future<Result<Order, AppFailure>> fetch(
    String orderId,
    ZfaContext context,
  );

  Future<Result<void, AppFailure>> submit(
    Order order,
    ZfaContext context,
  );
}
```

The concrete implementation is a `*Provider` in `lib/src/data/providers/`,
never a `*ServiceImpl` (`ZFA003`), and it depends on the port, not on a
concrete data source (`ZFA005`).

### Cancellation and failures

There is no `CancelToken` in v8 (it is one of the removed v7 symbols
`zfa migrate` reports). Cancellation is a property of the context:

```dart
Future<Result<Order, AppFailure>> fetch(
  String orderId,
  ZfaContext context,
) async {
  context.throwIfCancelled();
  final response = await _client.get('/orders/$orderId');
  return switch (response.statusCode) {
    200 => Result.ok(Order.fromWire(response.body)),
    401 => Result.err(
        UnauthenticatedFailure(message: 'the session expired'),
      ),
    final status => Result.err(
        UnexpectedFailure(message: 'orders answered $status'),
      ),
  };
}
```

`Result` is sealed (`Ok` / `Err`), so a caller switches exhaustively:

```dart
switch (await service.fetch(id, context)) {
  case Ok(:final value):
    render(value);
  case Err(:final failure):
    showFailure(failure);
}
```

Note the two constructor sets: v8 is `Result.ok` / `Result.err`
(`Result.success` / `Result.failure` are removed), and the auth failure is
`UnauthenticatedFailure` (`UnauthorizedFailure` is removed).

## Progress streaming with `ZfaStreamUseCase`

A transport that runs for a long time (a bulk upload, a sync drain, a
paginated crawl) should report progress instead of blocking silently. v8
models that as a **watch** use case: `ZfaStreamUseCase<I, O>` takes a Zorphy
intent and returns a typed `Stream<O>`, while the base class re-checks the
context before every emission and turns a cancellation into a stream error
that closes cleanly.

```dart
// The intent is a Zorphy intent archetype (`@ZorphyIntent`), scaffolded with
// `zorphy create --archetype intent --name UploadRequest`.

sealed class UploadProgress {
  const UploadProgress();
}

final class UploadSent extends UploadProgress {
  const UploadSent(this.sent, this.total);
  final int sent;
  final int total;
}

final class UploadFinished extends UploadProgress {
  const UploadFinished(this.receipt);
  final String receipt;
}

final class UploadUseCase
    extends ZfaStreamUseCase<UploadRequest, UploadProgress> {
  UploadUseCase(this._service);

  final UploadsService _service;

  @override
  Stream<UploadProgress> execute(UploadRequest intent, ZfaContext ctx) async* {
    final opened = await _service.open(intent, ctx);
    switch (opened) {
      case Err(:final failure):
        // A typed abort: the base class delivers it on onError and closes.
        throw failure;
      case Ok(:final value):
        await for (final chunk in _service.send(value, ctx)) {
          yield UploadSent(chunk.sent, chunk.total);
        }
        yield UploadFinished(await _service.close(ctx));
    }
  }
}
```

The three shapes a review expects:

- **One typed progress hierarchy**, not `Map<String, dynamic>` or a bare
  `double` percent: a sealed class lets a consumer switch exhaustively.
- **The context is threaded through every await**, so a cancelled upload stops
  at the next chunk instead of at the end.
- **Terminal events carry the outcome** (`UploadFinished`), and a failure is a
  typed `AppFailure` thrown from `execute` (the base class emits it as a stream
  error), so a stream consumer never has to guess whether the last event was
  success.

`zfa make usecase:<Entity> --spec '{"kind":"watch"}'` emits the
`ZfaStreamUseCase` skeleton for you.
