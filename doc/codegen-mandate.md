# The zuraffa-codegen mandate and the test-file exemption

A **codegen-mandated delivery** is a brief carrying a `zuraffa-codegen-mandate`
block: every line it delivers MUST be emitted by `zuraffa_codegen`, tests
included. `zfa catalog` is the authoritative list of what can be emitted, and
`zfa make` is how a step is run.

A delivery that cannot satisfy the mandate is recorded as such: arrrrny/zuraffa_codegen#357
was the first (no generated domain-entity tests), and arrrrny/zuraffa_codegen#627
the second (no emitter for portable E2E/audit test suites).

## Test files are exempt (arrrrny/zuraffa_codegen#627)

A test is the evidence that shipped behavior is pinned; it is not part of the
runtime surface the mandate exists to keep reproducible. A test file is
therefore **exempt** from the mandate:

- anything under a `test/` or `integration_test/` directory, at any depth of
  the delivery (a package's own subtree included), and
- any `*_test.dart` basename.

Everything else the delivery ships stays covered by the mandate.

`CodegenMandatePolicy.exemptionFor(path)` returns
`CodegenMandateExemption.testFile` for an exempt path and `null` for covered
code, so an audit classifies a delivery mechanically instead of by prose:

```dart
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

const policy = CodegenMandatePolicy();
policy.exemptionFor('greenfield/test/e2e/browser_core_e2e_test.dart');
// CodegenMandateExemption.testFile
policy.isCovered('lib/src/platform/browser_engine_driver.dart'); // true
```

## What the exemption does not replace

Emitters that can express a test remain the preferred path: `zfa make entity`
and `zfa make usecase` emit their paired tests. The exemption covers the suites
no emitter can state portably yet:

- an E2E suite that drives a scripted driver through the real use-case layer,
  asserting each seam against the same world;
- a static-scan audit with forbidden-pattern families and positive controls.

Both shapes are pure Dart and run on any host, which is why they are written by
hand once per package instead of being templated by a generator that would need
a DSL as large as the suite itself.
