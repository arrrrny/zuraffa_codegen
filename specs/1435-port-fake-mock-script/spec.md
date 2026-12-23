# Feature: scripted port fakes from `zfa make mock:<Port>`

## Why

`zfa make mock:<Port>` cannot emit a scripted fake for a capability port. When
the target is an existing port declaration the make closure treats it as an
entity and the mock emitter plans an entity-backed data source:

```
$ cd dws_contract && zfa make mock:HttpTransport --dry-run
info: reused existing entity:HttpTransport declared at package:dws_contract/src/ports/http_transport.dart (--with-deps)
make --dry-run: entity:HttpTransport → mock:HttpTransport
  would write lib/src/data/datasources/mock_http_transport_data_source.dart
```

`HttpTransport` is not an entity: it is an interface whose methods answer
`Future<Result<…, AppFailure>>`. A fake of it must be a class that
`implements HttpTransport` and replays a cassette of typed outcomes.

## What

1. `mock:<Target>` recognizes an existing **capability port** declaration: an
   abstract class/interface carrying at least one instance method whose return
   type names `Result`. An entity (a `@Zorphy*` archetype) and a concrete class
   stay on the entity path.
2. A port step emits a `Fake<Port> implements <Port>` under
   `lib/src/testing/fakes/fake_<port>.dart` (never a
   `data/datasources/mock_*_data_source.dart`):
   - every `Result`-bearing method replays a `MockScript<Result<…>>` step;
   - every call is recorded into a `MockCallLog` as
     `MockCall(port, operation, arguments)`;
   - the outcome goes through a `MockScenarioDriver` that applies the kernel's
     `MockScenarioPolicy` (`happyPath`, `empty`, `failure`, `timeout`,
     `cancelled`);
   - the port's own `Result` channel is preserved on every path (a failure is
     returned, never thrown), and a `ZfaContext` parameter is observed for
     cancellation;
   - the port's exact signature is preserved, including optional/required
     named parameters and their order (context-last).
3. The shared driver (`MockStep`/`MockReturn`/`MockThrow`, `MockScript`,
   `MockCall`, `MockCallLog`, `MockScenarioDriver`) is emitted once per run as
   `lib/src/testing/mock_script.dart`, so the generated fake is self-contained:
   an exhausted cassette answers a typed `port.replayExhausted` failure step,
   never a null reply.
4. Emission is deterministic (declaration order, sorted imports, no
   timestamps), and the driver artifact is idempotent across runs: it is
   created the first time and updated (never conflicting) when it already
   exists.

## Acceptance criteria

- [ ] `zfa make mock:<ExistingPort>` can emit a `final class Fake<Port> implements <Port>` whose every method replays a `MockScript` step (sealed return/throw), records into a `MockCallLog`, and honours `MockScenarioPolicy`.
- [ ] The emitted fake is byte-stable across runs (deterministic), and `--dry-run` shows the port fake path, not a `data/datasources/mock_*_data_source.dart`.
- [ ] A port whose method has an optional named parameter still emits a fake that preserves the port's exact signature (context-last).
- [ ] The emitter is proven by a self-contained fixture, like the other make plugins.

## Non-goals

- No change to the entity-backed `Mock<Entity>DataSource` or the
  `Mock<Capability>Provider` path.
- No new kernel type: the driver ships with the generated output, not
  `zuraffa_core`.
- No hand-written `lib/` in a generated consumer: every emitted artifact is
  produced by the mock emitter through `code_builder`.
