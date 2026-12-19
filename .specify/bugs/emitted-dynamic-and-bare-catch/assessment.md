# Bug Assessment: emitted `dynamic` (ZFA011) and bare `catch` (ZFA007) in generator output

- **Slug**: emitted-dynamic-and-bare-catch
- **Created**: 2026-12-19
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1188 (host `github.com` — allowlisted URL branch)
- **Verdict**: valid
- **Severity**: high

## Report (summarized)

Issue #1188, filed by `arrrrny` with the `bug` label: an audit of the emitters in
`lib/src/` found two classes of proof-violating Dart still being emitted into
consumer apps and `zuraffa_flutter` (distinct from #1165 and #1179):

1. `dynamic` type annotations (ZFA011):
   - `lib/src/core/builder/factories/di_bootstrap_lifecycle_emitters.dart:175`
   - `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart:291`
   - `lib/src/app/app_composition_factory.dart:243`
   - `lib/src/core/builder/factories/usecase_ast_validator.dart:252`
2. Bare `} catch (error, stackTrace) {` blocks (ZFA007):
   - `lib/src/self_host/flutter_navigation_port.dart:115, 185, 250`
   - `lib/src/self_host/flutter_navigation_router.dart:434`

## Symptom

The generator writes `ZfaSyncTransport<ZorphyEntityBase<dynamic>, dynamic>?`
into the emitted DI/bootstrap signatures and
`_zfaValidateIdentity(dynamic input)` into its identity-expression probe, and
the flutter navigation emitters write catch clauses with no `on` type. The
emitted code then fails the proof rules (`ZFA011`, and a named catch type is
required for ZFA007's error-handling shape) in every consumer that runs
`zfa proof check`.

## Reproduction

1. `git grep -n "ZorphyEntityBase<dynamic>" lib/` on `master` → three emitter sites.
2. `git grep -n "_zfaValidateIdentity(dynamic" lib/` → one emitter site.
3. `git grep -n "} catch (error, stackTrace)" lib/src/self_host/` → four emitter sites.
4. `dart test -j 2 test/release/emitted_source_hygiene_test.dart` (added by the
   fix) fails on the unfixed tree listing exactly those findings, and passes
   once they are fixed.

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_lifecycle_emitters.dart:175` — the
  emitted `run(...)` signature's `sync` parameter.
- `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart:291` — the
  emitted container's `syncTransport` field.
- `lib/src/app/app_composition_factory.dart:243` — the emitted composition
  root's `boot(...)` signature.
- `lib/src/core/builder/factories/usecase_ast_validator.dart:252` — the
  parse-only wrapper the durable identity expression is validated in.
- `lib/src/self_host/flutter_navigation_port.dart:115, 185, 250` and
  `lib/src/self_host/flutter_navigation_router.dart:434` — emitted try/catch
  bodies.

## Root Cause Hypothesis

Confidence: high. `dynamic` was the convenient spelling of an erased transport
instantiation, and the navigation catch clauses were written without an `on`
type. The existing hygiene gate (`test/release/hand_written_source_hygiene_test.dart`)
parses this package's own AST, so it cannot see violations inside emitted string
literals; nothing else scanned emitted text.

## Proposed Remediation

**Preferred**: spell the erased transport instantiation as
`ZfaSyncTransport<ZorphyEntityBase<Object?>, Object?>?` (`ZorphyEntityBase<Id>`
has no bound on `Id`, and `ZfaSyncTransport<T extends ZorphyEntityBase<K>, K>`
accepts it), type the validator probe as `Object? input`, and name the caught
type in the navigation emitters (`on Object catch`). Add a release
conformance test that scans every hand-written `lib/` string literal (adjacent
strings joined, interpolation text kept) for a catch with no `on` clause and
for `dynamic`, with a reasoned, consumed-once allowlist for pre-existing
out-of-scope sites.

**Files likely to change**:
- the six emitter sources named above
- `test/release/emitted_source_hygiene_test.dart` (new)
- `test/self_host/fixtures/navigation/zfa_navigation.golden`
- `test/core/builder/factories/di_bootstrap_self_host_test.dart` (byte-pinned golden)

**Tests to add or update**:
- `test/release/emitted_source_hygiene_test.dart` — fails on a new bare catch
  or an unallowlisted `dynamic` emission, and on a stale allowlist entry.

## Risks & Considerations

- The erased `Object?` instantiation must still satisfy the kernel bound; the
  compiles-clean gate (`di_bootstrap_compiles_clean_test.dart`) proves it.
- The validator probe is parse-only, so typing its parameter changes no
  inspection behavior; the validator suite pins that.
- Byte-pinned goldens drift by design and must be updated deliberately.

## Open Questions

- None blocking. The four additional pre-existing bare catches found by the
  new gate (platform method channel, browser RPC runtime, route navigation
  adapter) are outside #1188's named blast radius; they are allowlisted with
  reasons and are candidates for a follow-up issue.
