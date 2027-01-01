# Slice G Audit Report — Release Gates, CI Workflows, Packaging, Scripts, Example & Governance

---

## 1. Architectural Strengths & Design Weaknesses (SWOT Input)

### Strengths
- **Full SHA-pinning & least-privilege permissions across all 11 workflows**: Every third-party action (`actions/checkout`, `dart-lang/setup-dart`, `subosito/flutter-action`, `actions/upload-artifact`, `actions/download-artifact`, `peter-evans/create-pull-request`, `arrrrny/zuraffa_ci/.../reusable-dart.yml`) is pinned to a full 40-char commit SHA, and every workflow declares explicit top-level `permissions:` (defaulting to `contents: read`, elevating only per job/workflow where required).
- **Strong ratchet discipline on key metrics**: `coverage-floor.txt` (95%, `coverage_floor_ratchet_test.dart`), `module_size_ceiling_test.dart` (500 LOC ceiling, `moduleSizeBacklogBudget = 0` — zero hand-written `lib/` files over 500 LOC), and `mutationBacklogBudget = 69` (`mutation_scope_inventory_test.dart`) mechanically prevent silent backsliding.
- **AST-based conformance scans (not regex)**: `dependency_boundary_test.dart`, `no_string_buffer_codegen_test.dart` (0 `StringBuffer` in `lib/` & `bin/`), `no_jit_zfa_spawn_scan_test.dart` (single `Process` seam at `lib/src/cli/process_manager.dart`), and `hand_written_source_hygiene_test.dart` (0 `dynamic` / bare `catch` in `lib/`) parse Dart ASTs directly.
- **Hermetic meta-gates for complex shell scripts**: `ci_failure_triage_test.dart`, `mutation_ratchet_promote_test.dart`, `mutation_secondary_test.dart`, `release_script_test.dart`, and `version_sync_gate_test.dart` exercise real bash scripts with strict `gh`/`dart` stubs that reject unknown CLI flags.
- **Shared fleet tooling adapters**: `zuraffa_ci` (`zci_engine.sh`, `check_coverage.sh`, `local_ci.sh`) and `zuraffa_mutation_gate` (`mutation_gate.sh`, `mutation_secondary.sh`) avoid forked gate engines across repos.
- **End-to-end compiled-consumer gate**: `scripts/verify_consumer_fixtures.sh` emits a fresh facade from the checkout, replays real `zfa make` chains, runs `build_runner`, `dart analyze --fatal-infos`, and `dart test -j 2`.

### Design Weaknesses
- **Inverted pub.dev packaging model**: `publish_archive_test.dart` enforces `.pubignore == .gitignore` verbatim, forcing ~6.8 MB (>60%) of internal tests, scripts, mutation weights, and non-compilable fixtures into every pub.dev release tarball.
- **Governance gates with stale floors, toy inputs, or hollow commands**: Several "release gates" assert green over toy/incomplete scopes (`emitted_layer3_contract_test.dart`, `compiles_clean_inventory_test.dart`, `generator-differential.yaml`, `provenance.yaml`, `deps_autoupdate_test.dart`, `api_surface_test.dart`) — creating false confidence while real defects slip through.
- **Permanent escape hatches**: Unscoped file waivers committed to `.zfa/tdd-waiver.txt` on `master`, a blank-reason PR-body TDD bypass in `tdd_verify_ci.sh`, and a still-active `selfHost` `ZFA011` exemption weaken enforcement on the repository's own core files.
- **Asymmetric CI environments & duplicate full-suite runs**: `ci.yaml` runs the entire ~240m test suite twice (`standard` + `verify`), while 4 other test/mutation workflows omit Flutter — silently skipping Flutter compiles-clean tests (including during nightly mutation sweeps of 45+ `flutter_*` emitters).
- **Large structural mutation blind spot**: 69 hand-written files remain in `mutation-scope-exempt.txt` (including the entire proof auditor, TDD verifier, `code_builder_factory.dart`, transaction/make runners, and 11 CLI files that cannot be promoted until their suites join `mutation-scope.xml`'s `<command>`).
- **Unverified `example/` package**: 20 executable verification scenarios (~90 KB) are never formatted, analyzed, or executed in CI or release.

---

## 2. Verified NEW Gaps (Zero Overlap with #2053, #2072, #2074, #2076, #2078, #2081, #2082, #2083, #2089, #2092, #2096, #2099)

### 1. `.pubignore` + `publish_archive_test.dart` Force ~6.8 MB (~790 Internal Files, >60% of Tarball) into Pub.dev Releases
- **Location**: `.pubignore:1-21`, `test/release/publish_archive_test.dart:84-97` & `:115-127`
- **Symbol**: `main()` in `test/release/publish_archive_test.dart`
- **Quoted code**:
  ```dart
  // test/release/publish_archive_test.dart:84-97
  // Exact equality, not containsAll: an EXTRA rule in .pubignore silently
  // drops files from the published archive while a one-way check stays green.
  expect(pubRules, gitRules, reason: 'keep .pubignore in sync with .gitignore ...');
  ...
  // lines 115-121
  for (final path in [
    'pubspec.lock', 'example/pubspec.lock', 'mutation-out/shard-scope.xml',
    'lib/src/version.dart', 'pubspec.yaml',
  ]) {
    expect(ignoredBy(rules, path), isFalse, reason: '$path must stay in the archive');
  }
  ```
- **Failure scenario**: Because `.pubignore` is locked to exact equality with `.gitignore` (and explicitly keeps `mutation-out/shard-scope.xml`), `dart pub publish` bundles every non-hidden internal directory: `test/` (724 files, 5,944 KB), `mutation-weights.txt` (423 KB), `scripts/` (26 files, 118 KB), `testing_emit_fixtures/` (14 files, 112 KB — explicitly excluded from `analysis_options.yaml` because they fail analysis), `EXAMPLE_PLAN.md` (43 KB), `specs/` (10 files, 35 KB), `AGENTS.md` (32 KB), `mutation-scope*.xml` / `mutation-graphql.*.xml` / `mutation-scope-exempt.txt` / `mutation-out/shard-scope.xml` (34 KB), `tool/` (6 files, 10 KB), `PUBLISH.md`, `api.txt`, `dart_test.yaml`, and `coverage-floor.txt` — ~6.8 MB / ~790 files of internal bloat alongside ~4.5 MB of actual package code. (Side defect: `.gitignore:2-10` is duplicated verbatim at `.gitignore:20-27`.)
- **Single-PR fix**: Add internal dev/CI exclusions to `.pubignore` (`test/`, `testing_emit_fixtures/`, `scripts/`, `specs/`, `tool/`, `mutation-*`, `AGENTS.md`, `EXAMPLE_PLAN.md`, `PUBLISH.md`, `api.txt`, `coverage-floor.txt`, `dart_test.yaml`); update `publish_archive_test.dart` to assert `expect(pubRules, containsAll(gitRules))` plus explicit exclusion assertions for internal artifacts and inclusion assertions for `lib/`, `bin/`, `example/`, `pubspec.yaml`, `pubspec.lock`, `build.yaml`, `README.md`, `CHANGELOG.md`, `LICENSE`, `LICENSES/`. Deduplicate `.gitignore`.

### 2. Permanent Unscoped TDD Waivers on `master` + Blank-Reason PR-Body Bypass in `tdd_verify_ci.sh`
- **Location**: `.zfa/tdd-waiver.txt:11-12,23-25`, `lib/tdd_verify_waiver.dart:11-17`, `lib/tdd_verify_branch.dart:114-119`, `scripts/tdd_verify_ci.sh:59-64`
- **Symbols**: `_TddWaiver`, `runBranchAudit`, `scripts/tdd_verify_ci.sh`
- **Quoted code**:
  ```dart
  // lib/tdd_verify_waiver.dart:11-17
  class _TddWaiver {
    _TddWaiver(String pattern, this.reason) : _glob = Glob(pattern);
    bool matches(String path) => _glob.matches(path);
  }
  // lib/tdd_verify_branch.dart:114-119
  final waivers = _readTddWaivers(root);
  for (var i = 0; i < files.length; i++) {
    if (!files[i].evidence.blocks) continue;
    final waiver = _matchingWaiver(waivers, files[i].source);
    if (waiver != null) files[i] = files[i].withWaiver(waiver.reason);
  }
  ```
  ```bash
  # scripts/tdd_verify_ci.sh:59-64
  if printf '%s' "$body" | grep -qE '^[[:space:]]*test-after waiver:'; then
    if grep -q 'zfa tdd verify --branch:' "$log"; then
      waived=1
    fi
  fi
  ```
- **Failure scenario**:
  1. `.zfa/tdd-waiver.txt:11-12` (already merged on `origin/master`!) permanently waives `lib/src/self_host/flutter_navigation_shell.dart` and `lib/src/self_host/flutter_navigation_test_suite.dart`; lines 23–25 (on `fix/issue-2004`) add `lib/src/core/builder/code_builder_factory.dart` (central codegen chokepoint), `lib/src/plugins/emitter_support.dart`, and `lib/src/plugins/repository/repository_plugin.dart`. Because `_TddWaiver` has no commit-SHA, base-ref, or expiry scope and `runBranchAudit` applies it to ALL blocking verdicts (`NO_TEST`, `EXISTING_TEST`, `TEST_AFTER`), **every future PR touching those 5 core files silently passes `zfa tdd verify --branch` forever, even with zero tests**.
  2. Separately, `scripts/tdd_verify_ci.sh:59` lets any PR bypass the entire TDD gate across all files by including `test-after waiver:` (even with an empty reason or inside a markdown code fence) in the PR body.
- **Single-PR fix**: Require commit/PR scope on `.zfa/tdd-waiver.txt` rows (e.g., `<path> <commit-sha> <reason>` so only that commit's touch is waived), clear merged `#1994` entries from `.zfa/tdd-waiver.txt`, add a `test/release/` gate asserting no stale/unscoped waivers exist, and retire (or require non-empty reason outside code blocks for) the legacy PR-body bypass in `scripts/tdd_verify_ci.sh`.

### 3. Emitted Apps Pin `zuraffa_core: ^8.0.0-dev.66` While Unconditionally Emitting `ZfaStore.seedFromWire` (Added in `dev.68`)
- **Location**: `pubspec.yaml:41-49`, `lib/src/version.dart:103`, `lib/src/app/app_composition_factory.dart:74,450`, `lib/src/cli/scaffold.dart:124`, `lib/src/app/xray_ui_probe_emitter.dart:171`, `test/release/layer_line_test.dart:53-60`
- **Symbols**: `layerLine`, `AppCompositionFactory.emit`, `AppCompositionFactory._pubspec`, `_pubspec` (`scaffold.dart`)
- **Quoted code**:
  ```yaml
  # pubspec.yaml:41-49
  # The floor is dev.68: it adds the concrete-aware `ZfaStore.seedFromWire`
  # (zuraffa_core#558, PR #559) that the generated xray seed seam
  # (`zfaXraySeedStoreJson`) calls ... — the emitter cannot emit that call against a kernel without it.
  zuraffa_core: ^8.0.0-dev.69
  ```
  ```dart
  // lib/src/version.dart:103
  const String layerLine = '8.0.0-dev.66';
  // lib/src/app/app_composition_factory.dart:74 & 450
  final target = coreVersion ?? layerLine;
  // ...
  ${declaresZuraffaFlutter ? '' : '  zuraffa: ^$layerLine\n'}  zuraffa_core: ^$coreVersion
  // lib/src/cli/scaffold.dart:123-124
  $flutterDep  zuraffa: ^$layerLine
    zuraffa_core: ^$layerLine
  ```
  ```dart
  // test/release/layer_line_test.dart:53-57
  expect(
    VersionConstraint.parse('^$layerLine').allows(Version.parse(resolved('zuraffa_core'))),
    isTrue,
  );
  ```
- **Failure scenario**: `layerLine` is held at `'8.0.0-dev.66'` because `zuraffa` `.67`/`.68` are unpublished, and both `AppCompositionFactory` and `zfa init` emit `zuraffa_core: ^8.0.0-dev.66`. That constraint admits `zuraffa_core 8.0.0-dev.66` and `8.0.0-dev.67`, neither of which defines `ZfaStore.seedFromWire` (`xray_ui_probe_emitter.dart:171`), causing immediate compile errors in emitted `zfa_xray.dart`. `layer_line_test.dart` misses it because `^8.0.0-dev.66` allows `8.0.0-dev.69`.
- **Single-PR fix**: Introduce `packageZuraffaCoreConstraint` (mirrored from `pubspec.yaml`'s `dependencies.zuraffa_core`, verified in `package_metadata_test.dart`) separately from `layerLine` (the held `zuraffa` facade line), emit `zuraffa_core: $packageZuraffaCoreConstraint` in `AppCompositionFactory` and `scaffold.dart`, and assert in `layer_line_test.dart` that emitted `zuraffa_core` floor `>=` the generator's declared `zuraffa_core` floor.

### 4. Hollow CI Workflows: `generator-differential.yaml` and `provenance.yaml` Run Zero Code-Generator Goldens + Missing `--enforce-lockfile` in 3 Workflows
- **Location**: `.github/workflows/generator-differential.yaml:45-54`, `.github/workflows/provenance.yaml:45-53`, `.github/workflows/conformance.yml:47`
- **Quoted code**:
  ```yaml
  # .github/workflows/generator-differential.yaml:44-51
  - name: Install dependencies
    run: dart pub get --no-example
  - name: Regenerate fixtures and diff against golden
    run: dart test test/tdd_verify_test.dart

  # .github/workflows/provenance.yaml:44-53
  - name: Install dependencies
    run: dart pub get --no-example
  - name: Generator output is deterministic
    run: dart test test/tdd_verify_test.dart
  ```
- **Failure scenario**: Both workflows claim to verify code-generator golden equivalence and deterministic emission, yet both only invoke `test/tdd_verify_test.dart`, which exclusively tests `tdd verify`'s `golden-verification.md` markdown output. None of the actual code-generator golden suites (`emitted_factory_golden_test.dart`, `vendure_golden_test.dart`, `port_fake_golden_test.dart`, `repository_store_golden_test.dart`, `zuraffa_flutter_testing_emit_golden_test.dart`, `zuraffa_package_smoke_emitter_golden_test.dart`, `flutter_bridges_test.dart`, `flutter_navigation_test.dart`) are run by either workflow. Furthermore, `conformance.yml:47`, `generator-differential.yaml:45`, and `provenance.yaml:45` all omit `--enforce-lockfile`, allowing silent dependency drift from `pubspec.lock`.
- **Single-PR fix**: Add `--enforce-lockfile` to `dart pub get` in all 3 workflows, and wire `generator-differential.yaml` and `provenance.yaml` to run the actual generator golden and determinism suites (or merge redundant triggers).

### 5. `ci.yaml` Runs the Entire ~240-Minute Full Test Suite Twice Per Push/PR (`standard` + `verify`), Undetected by `fast_pr_ci_test.dart`
- **Location**: `.github/workflows/ci.yaml:25-41` & `:43-99`, `test/release/fast_pr_ci_test.dart:227-243`
- **Quoted code**:
  ```yaml
  # .github/workflows/ci.yaml:25-41
  standard:
    # resolve, format, analyze, manifest-check and the plain test ...
    # test-timeout 300 matches the repo's full-suite budget (~240m at -j 2).
    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml@2fc6960fb7ddc015fc860ad292f98c8164f73e6a
    with:
      manifest-profile: kernel
      test-timeout: 300
      test-concurrency: 2
  verify:
    ...
    - name: Test + line-coverage floor
      run: bash scripts/check_coverage.sh --min "$(cat coverage-floor.txt)"
  ```
- **Failure scenario**: Every PR and push pays for ~480 runner-minutes of redundant testing: `standard` runs the full plain `dart test -j 2` suite (~240m, without Flutter), while `verify` runs the exact same 527-file `dart test -j 2` suite again under `zci coverage` (~240m, with Flutter). `fast_pr_ci_test.dart:239-242` asserts `'the suite must not run once plainly and again under coverage'` only inside the `verify` job block, missing the duplicate execution in `standard`.
- **Single-PR fix**: Either pass `run-tests: false` (or `coverage-min` + Flutter setup if supported by `reusable-dart.yml`) so `standard` owns resolve/format/analyze/manifest-check while `verify` runs the single coverage-instrumented full suite, and extend `fast_pr_ci_test.dart` to guard across all jobs in `ci.yaml`.

### 6. Missing Flutter SDK Silently Skips Flutter Compiles-Clean Gates Across 4 Workflows (Including Nightly Mutation Sweeps of 45+ `flutter_*` Emitters)
- **Location**: `.github/workflows/mutation-secondary.yaml:106-123`, `.github/workflows/mutation-gate.yaml:183-209`, `.github/workflows/mutation-ratchet.yaml:85-120`, `.github/workflows/deps-autoupdate.yml:34-52`, `test/self_host/flutter_bridges_compiles_clean_test.dart:30-37`
- **Quoted code**:
  ```dart
  // test/self_host/flutter_bridges_compiles_clean_test.dart:30-37
  final flutterRoot = _flutterRoot();
  if (flutterRoot == null) {
    markTestSkipped(
      'Flutter SDK not found (neither FLUTTER_ROOT nor a flutter on PATH) — '
      'the compiles-clean gate resolves package:flutter from the SDK',
    );
    return;
  }
  ```
- **Failure scenario**: None of `mutation-secondary.yaml`, `mutation-gate.yaml`, `mutation-ratchet.yaml`, or `deps-autoupdate.yml` installs `subosito/flutter-action`. Consequently:
  - When `mutation-secondary.yaml` sweeps `mutation-scope-di-bootstrap.xml` (90 files, >45 of which are `lib/src/self_host/flutter_*` emitters judged by `dart test -j 2 test/self_host`), `flutter_bridges_compiles_clean_test.dart` silently skips on every mutant.
  - When `mutation-gate.yaml` / `mutation-ratchet.yaml` sweep `mutation-scope.xml` (`test/plugins`), all Flutter compiles-clean tests (`entity_compiles_clean_test.dart:431`, `platform_compiles_clean_test.dart:64`, `presentation_visual_test_compiles_clean_test.dart:125`, `presentation_matrix_compiles_clean_test.dart:156`) silently skip.
  - `deps-autoupdate.yml` verifies dependency bumps with `dart test -j 2` while skipping all Flutter compiles-clean gates, allowing a breaking Flutter-bridge regression to open a green PR.
- **Single-PR fix**: Add the pinned `subosito/flutter-action@65e5822761c45b7f5db6a348c78e39e77e3ff2dc` step (before `setup-dart`, matching `ci.yaml:62-70`) to `mutation-secondary.yaml` (when manifest is `mutation-scope-di-bootstrap.xml` or unconditionally), `mutation-gate.yaml`, `mutation-ratchet.yaml`, and `deps-autoupdate.yml`; fail closed on missing Flutter when `CI=true`.

### 7. Direct `${{ github.base_ref }}` Shell Interpolation in `ci.yaml` `mutation-pr` (Contradicting Repo's Own Security Policy)
- **Location**: `.github/workflows/ci.yaml:137-143`, `test/release/fast_pr_ci_test.dart:256` (also `.github/workflows/mutation-gate.yaml:151`)
- **Quoted code**:
  ```yaml
  # .github/workflows/ci.yaml:138-143
  run: |
    rm -rf mutation-out/pr
    bash scripts/mutation_gate.sh \
      --changed-only \
      --base "origin/${{ github.base_ref }}" --head HEAD \
  ```
- **Failure scenario**: `.github/workflows/mutation-gate.yaml:146-148,232-234` explicitly enforces `# Untrusted input reaches the shell only through the environment, never interpolated into the script text` by binding `BASE_REF: ${{ github.base_ref }}`. Yet `ci.yaml:142` interpolates `${{ github.base_ref }}` directly into double-quoted bash text (where `$(...)`, `` `...` ``, or `"` in a branch name execute as shell commands), and `fast_pr_ci_test.dart:256` actively pins the unsafe interpolation string! (Similarly, `mutation-gate.yaml:151` interpolates `${{ github.event.before }}` directly in `run:` rather than `env:`.)
- **Single-PR fix**: Move `BASE_REF: ${{ github.base_ref }}` (and `EVENT_BEFORE: ${{ github.event.before }}`) to step `env:`, reference `"origin/$BASE_REF"` in `run:`, and update `fast_pr_ci_test.dart:256` to assert the safe `env:` + `"origin/$BASE_REF"` form.

### 8. `emitted_layer3_contract_test.dart` Scans Only a 1-Capability Toy Manifest on `ZuraffaPackageEmitter`, Missing Real `throw StateError` / `UnsupportedError` Violations
- **Location**: `test/release/emitted_layer3_contract_test.dart:20-45`, `lib/src/self_host/capability_key_value_store_members.dart:254`, `lib/src/self_host/flutter_bridge_widgets.dart:148`, `lib/src/self_host/zuraffa_flutter_testing_xray.dart:94,115,140,144,165`, `lib/src/self_host/zuraffa_flutter_testing_vm.dart:297`, `lib/src/self_host/zuraffa_flutter_testing_widget.dart:348`, `lib/src/self_host/zuraffa_flutter_testing_test_fixtures.dart:130,184,240,248`
- **Symbol**: `main()` in `test/release/emitted_layer3_contract_test.dart`
- **Quoted code**:
  ```dart
  // test/release/emitted_layer3_contract_test.dart:20-31
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.6',
    publicSurface: ['Result', 'ZfaContext'],
    capabilities: [CapabilityDescriptor(name: 'clock')],
    bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
  );
  final emitted = <String, String>{
    for (final op in const ZuraffaPackageEmitter().emit(manifest))
      if (op.path.endsWith('.dart') && op.path.startsWith('lib/'))
        op.path: op.content!,
  };
  ```
  ```dart
  // Real emitted lib/ violations completely missed by the gate:
  // lib/src/self_host/capability_key_value_store_members.dart:254 (ZuraffaPackageEmitter!)
  "  throw StateError('FileKeyValueStoreProvider has been disposed');\n"
  // lib/src/self_host/flutter_bridge_widgets.dart:148 (ZuraffaFlutterPackageEmitter!)
  throw StateError('leakDetector() is debug/test-only: ...');
  ```
- **Failure scenario**: Because the gate hardcodes a single-capability toy `Manifest` (`clock` only, stale `8.0.0-dev.6`) and never scans `ZuraffaFlutterPackageEmitter` (or checks `parseString` errors), it completely misses raw `throw StateError(...)` emitted in `ZuraffaPackageEmitter`'s `key_value_store` provider (`capability_key_value_store_members.dart:254`) AND >10 `throw StateError` / `UnsupportedError` emissions in `ZuraffaFlutterPackageEmitter`'s `lib/` outputs.
- **Single-PR fix**: Drive `emitted_layer3_contract_test.dart` from the real resolved `ManifestReader` (all capabilities and bridges) over BOTH `ZuraffaPackageEmitter` and `ZuraffaFlutterPackageEmitter`, assert zero syntax diagnostics, and convert violating runtime throws to `ZfaMisuseError`/`AppFailure` (with a strict, path+symbol allowlist only for explicitly documented test-harness/debug-only APIs).

### 9. `compiles_clean_inventory_test.dart` Has Stale `_gateFloor = 11` (19 Plugin Gates Exist) and Omits All 14 Non-Plugin / Extra Compiles-Clean Gates
- **Location**: `test/release/compiles_clean_inventory_test.dart:45-58` & `:130-165`
- **Symbols**: `_gatedPluginIds`, `_gateFloor`
- **Quoted code**:
  ```dart
  // test/release/compiles_clean_inventory_test.dart:147-149
  /// The gates that exist today. Lowering this number is how a gate gets deleted
  /// without anyone noticing; raising it is the point of the rule.
  const int _gateFloor = 11;
  ```
- **Failure scenario**:
  1. There are currently **19** `test/plugins/<id>/<id>_compiles_clean_test.dart` files (`agent_tools`, `browser_rpc`, `controller`, `di`, `dynamic_ui`, `entity`, `federated`, `form`, `i18n`, `mock`, `platform`, `presentation_test`, `repository`, `route`, `skin`, `state`, `theme`, `tui`, `usecase`). With `_gateFloor = 11`, **8 existing plugin compiles-clean gates can be deleted silently** without tripping the inventory gate.
  2. `_gatedPluginIds()` ignores all **14 non-plugin / extra compiles-clean gates** (`test/self_host/{flutter_bridges,zuraffa_package,zuraffa_facade_consumer}_compiles_clean_test.dart`, `test/app/app_compiles_clean_test.dart`, `test/core/builder/factories/{di_bootstrap,durable_emitters,usecase}_compiles_clean_test.dart`, `test/dda/{dda_plugins,durable_task}_compiles_clean_test.dart`, `test/graphql/vendure_compiles_clean_test.dart`, `test/plugins/{compiles_clean_test,ecosystem_compiles_clean_test}.dart`, `test/plugins/presentation_test/presentation_{matrix,visual_test}_compiles_clean_test.dart`). Deleting any of them goes completely undetected.
  3. Lines 46–54 check raw `source.contains('analyze')` and `source.contains('pubspec')`, which matches doc comments and does not verify `--fatal-infos` or non-comment code.
- **Single-PR fix**: Raise `_gateFloor` to `19` (matching live count), add a second inventory check over all `test/**/*_compiles_clean_test.dart` outside `test/plugins/<id>/<id>_compiles_clean_test.dart` with floor `14`, and strip comments before checking for `analyze`/`pubspec`.

### 10. `example/` Is Never Formatted, Analyzed, or Executed in CI or Release (Already Drifted on `zorphy_annotation`)
- **Location**: `.github/workflows/ci.yaml:76-79`, `.github/workflows/release.yml:51-60`, `scripts/release.sh:215-228`, `example/pubspec.yaml:15`
- **Quoted code**:
  ```yaml
  # .github/workflows/ci.yaml:76-79 (the ONLY example step in all workflows!)
  - name: Get example dependencies
    run: cd example && dart pub get --enforce-lockfile
  ```
  ```yaml
  # example/pubspec.yaml:15 (vs root pubspec.yaml:22 `zorphy_annotation: ^3.11.7`)
  zorphy_annotation: ^3.11.4
  ```
- **Failure scenario**: `example/bin/` contains 20 executable end-to-end verification scenarios (`zuraffa_codegen_example.dart` + `scenarios/req_01_05.dart`..`req_16_20.dart`, ~90 KB). Neither `ci.yaml`, `release.yml`, nor `release.sh` runs `dart format`, `dart analyze --fatal-infos`, or `dart run` inside `example/` (`snippets validate` only diffs README fences against `// #region` text; it never compiles or runs `example/`). `example/pubspec.yaml` has already drifted (`zorphy_annotation: ^3.11.4` vs root `^3.11.7`), and any breaking change to the public API silently breaks the published pub.dev example.
- **Single-PR fix**: Add an `example` CI step (in `ci.yaml` and `release.yml`) running `cd example && dart pub get --enforce-lockfile && dart format --output=none --set-exit-if-changed bin && dart analyze --fatal-infos && dart run`; sync `example/pubspec.yaml` `zorphy_annotation` to `^3.11.7` and guard shared dependency floors in `test/release/example_sdk_floor_test.dart`.

### 11. Duplicate Rows in `mutation-weights.txt` Inflate Shard Mass by +40 Mutants — Missed by Both `mutation_weights_inventory_test.dart` and `mutation-gate.yaml`
- **Location**: `mutation-weights.txt:44,112,225,226`, `test/release/mutation_weights_inventory_test.dart:44,322`, `.github/workflows/mutation-gate.yaml:134-135`
- **Quoted code**:
  ```text
  # mutation-weights.txt
  44:  lib/src/core/builder/factories/durable_phase_call.dart 1
  112: lib/src/dda/plugins/durable/durable_dda_plugin_readers_helpers.dart 39
  ...
  225: lib/src/core/builder/factories/durable_phase_call.dart 1
  226: lib/src/dda/plugins/durable/durable_dda_plugin_readers_helpers.dart 39
  ```
  ```bash
  # .github/workflows/mutation-gate.yaml:134-135
  awk '$1 !~ /^#/ && NF {print $1}' mutation-weights.txt \
    | sort -u > weighted.txt
  ```
- **Failure scenario**: Commit `b4e4f29c` appended the two rows at lines 225–226 and commit `a802c8b1` merged sorted entries at lines 44 and 112 without removing the duplicates. Because `MutationWeights.parse` intentionally sums repeated paths (`mutation_weights_inventory_test.dart:322`) and `mutation-gate.yaml:135` pipes through `sort -u`, both gates stay green while `ShardPlan.partition` double-counts `durable_dda_plugin_readers_helpers.dart` as **78 mutants instead of 39** (and total mass as 5,736 vs true 5,696), distorting the 23-shard balance.
- **Single-PR fix**: Delete duplicate lines 225–226 from `mutation-weights.txt`, add a raw-line uniqueness assertion on committed `mutation-weights.txt` in `mutation_weights_inventory_test.dart`, and drop `-u` from `sort` in `mutation-gate.yaml:135`.

### 12. `mutation-scope.xml` Command-Coverage Gap (`persistence_adapter_crud_emitters.dart`) + CLI-Only Guard in `mutation_scope_inventory_test.dart`
- **Location**: `mutation-scope.xml:220,295`, `mutation-weights.txt:219`, `test/release/mutation_scope_inventory_test.dart:204-218`, `mutation-scope-exempt.txt:24-34`
- **Symbol**: `ungradedCliFiles`
- **Quoted code**:
  ```xml
  <!-- mutation-scope.xml:220 -->
  <file>lib/src/self_host/persistence_adapter_crud_emitters.dart</file>
  <!-- mutation-scope.xml:295 -->
  <command group="test" timeout="900">... test/self_host/self_host_lockstep_test.dart test/self_host/zuraffa_flutter_testing_emit_golden_test.dart</command>
  ```
  ```dart
  // test/release/mutation_scope_inventory_test.dart:204-217
  Set<String> ungradedCliFiles({required Set<String> scoped, required List<String> commands}) {
    final command = commands.join(' ');
    return scoped
        .where((path) => path.startsWith('lib/src/cli/'))
        ...
  ```
- **Failure scenario**:
  1. `lib/src/self_host/persistence_adapter_crud_emitters.dart` (15 measured mutants) sits in `mutation-scope.xml` instead of `mutation-scope-di-bootstrap.xml` (where all 7 of its sibling `persistence_*` emitters live), yet `mutation-scope.xml`'s `<command>` omits `test/self_host/persistence_adapter_crud_emitters_test.dart` — zero test files in the command import or assert CRUD adapter output (`self_host_command_test.dart` only checks file existence on `emit`), leaving its mutants ungraded.
  2. `ungradedCliFiles` only audits `lib/src/cli/**`, so any `lib/src/self_host/**` or other non-CLI file can enter `mutation-scope.xml` without its paired test in `<command>`.
  3. Meanwhile, 11 `lib/src/cli/*.dart` files (564 measured mutants) in the 69-file `mutation-scope-exempt.txt` backlog have their paired tests omitted from `mutation-scope.xml`'s `<command>`, making them permanently unpromotable by `mutation-ratchet.yaml` (every promoted mutant survives and trips `ungradedCliFiles`).
- **Single-PR fix**: Move `lib/src/self_host/persistence_adapter_crud_emitters.dart` to `mutation-scope-di-bootstrap.xml` (or add its paired test to `mutation-scope.xml`), generalize `ungradedCliFiles` to verify every non-zero-weight scoped `lib/src/**` file's paired test (or parent directory) is covered by its manifest's `<command>`, and plan incremental `<command>` widening for the 11 exempt CLI files.

### 13. Hygiene & API Gate Blind Spots: `visitAdjacentStrings` Drops Nested Interpolations, `ZFA011` Remains Exempt on `selfHost`, and `api.txt` Pins Only Export Paths
- **Location**: `test/release/emitted_source_hygiene_test.dart:151-153`, `lib/src/proof/boundary_visitors.dart:190`, `test/release/hand_written_source_hygiene_test.dart:63`, `test/release/api_surface_test.dart:23-29`
- **Symbols**: `_EmittedTextVisitor.visitAdjacentStrings`, `_AdditiveHygieneVisitor.visitNamedType`, `facadeExports`
- **Quoted code**:
  ```dart
  // test/release/emitted_source_hygiene_test.dart:150-167
  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    report(node.strings.map(_textOf).join(), node.offset); // <-- never visits nested InterpolationExpressions!
  }
  // compare with visitStringInterpolation:
  @override
  void visitStringInterpolation(StringInterpolation node) {
    report(_textOf(node), node.offset);
    super.visitStringInterpolation(node); // <-- visits nested literals inside ${...}
  }
  ```
  ```dart
  // lib/src/proof/boundary_visitors.dart:190
  if (!selfHost && !builderOutput && node.name.lexeme == 'dynamic') {
  ```
  ```dart
  // test/release/api_surface_test.dart:23-29
  List<String> facadeExports(String source) {
    final unit = parseString(content: source, throwIfDiagnostics: false).unit;
    return [for (final directive in unit.directives.whereType<ExportDirective>()) ?directive.uri.stringValue];
  }
  ```
- **Failure scenario**:
  1. An emitted multiline/adjacent string containing a conditional interpolation like `'Map<String, ' '${isUntyped ? 'dynamic' : 'Object?'}'` or `'try { ' '${bare ? '} catch (e) {' : '} on Object catch (e) {'}'` collapses via `_textOf` to `ZfaInterpolated` and completely bypasses `emitted_source_hygiene_test.dart` because `visitAdjacentStrings` does not traverse child `InterpolationExpression` nodes.
  2. `hand_written_source_hygiene_test.dart` proves `lib/` has zero `dynamic` annotations, yet `boundary_visitors.dart:190` still exempts `ZFA011` on `zuraffa_codegen` (`selfHost`), so `zfa proof check` in CI never enforces `ZFA011` on this repo (and `hand_written_source_hygiene_test.dart` skips `bin/` and `tool/`).
  3. `api_surface_test.dart` / `api.txt` only pin `export '...'` URIs in `lib/zuraffa_codegen.dart`: deleting or breaking any public class, constructor, or method inside an exported file passes `api_surface_test.dart` with zero diff, and public entrypoints `lib/builder.dart` and `lib/tdd_verify.dart` are not covered at all.
- **Single-PR fix**: (a) Recurse into `InterpolationExpression` nodes inside `AdjacentStrings` in `emitted_source_hygiene_test.dart` + add regression test; (b) remove `!selfHost` from `ZFA011` in `boundary_visitors.dart:190` (keeping `selfHost` only for `ZFA012` until `#143` removes the 9 remaining `toJson`/`fromJson` sites) and scan `bin/`/`tool/` in `hand_written_source_hygiene_test.dart`; (c) upgrade `api.txt` / `api_surface_test.dart` to pin exported symbol signatures across `lib/zuraffa_codegen.dart`, `lib/builder.dart`, and `lib/tdd_verify.dart`.

### 14. `scripts/ci_failure_triage.sh` Splits Multiline Issue Bodies Across Lines in `known_issues()` and `close_recovered()`
- **Location**: `scripts/ci_failure_triage.sh:281-292`, `:375-387`, `:477-478`
- **Symbols**: `known_issues`, `close_recovered`, `main`
- **Quoted code**:
  ```bash
  # scripts/ci_failure_triage.sh:282-289 & 477-478
  gh issue list --repo "$REPO" --label "$LABEL" --state open --limit 100 \
      --json number,body --jq '.[] | "\(.number)\t\(.body)"'
  # ...
  # lines 375-385
  while IFS=$'\t' read -r number body; do
      [ -z "$number" ] && continue
      ...
      parsed="$(printf '%s' "$body" | python3 -c '...')"
  ```
- **Failure scenario**: Unlike `scripts/mutation_ratchet_promote.sh:128` (which explicitly flattens bodies with `gsub("\n"; " ")`), `ci_failure_triage.sh` emits raw multiline `.body` values separated by `\n` and reads them line-by-line. Every 20-line triage issue spawns ~19 wasted `python3` subprocesses in `close_recovered()`, and if any human adds a line above `<!-- ci-triage ... -->` (pushing the marker to line 2+), the marker line has no `\t`: `known_issues()` loses the dedupe key (filing duplicate issues every run) and `close_recovered()` sets `number="<!-- ci-triage ... -->"` with empty `body` (the issue never auto-closes). Also `main()` executes the identical `gh issue list` API call twice back-to-back (lines 476–478).
- **Single-PR fix**: Use `gsub("\r?\n"; " ")` in the `--jq` template (matching `mutation_ratchet_promote.sh:128`), reuse the single `gh issue list` output across `known_issues` and `close_recovered`, and add a multiline-body / shifted-marker test to `test/release/ci_failure_triage_test.dart`.

### 15. `deps_autoupdate.sh` Corrupts Prerelease Constraints on Bump, `deps_autoupdate_test.dart` Never Runs the Script, and `deps-autoupdate.yml` Leaves `zorphy` Parts & `example/pubspec.lock` Stale
- **Location**: `scripts/deps_autoupdate.sh:34-41,148-153`, `test/release/deps_autoupdate_test.dart:36-85`, `.github/workflows/deps-autoupdate.yml:40-52`
- **Quoted code**:
  ```python
  # scripts/deps_autoupdate.sh:148-152
  for line in lines:
      m = re.match(r'^  ([A-Za-z0-9_]+):(\s*)\^(\d+\.\d+\.\d+)(.*)$', line.rstrip('\n'))
      if m and m.group(1) in bumps:
          nl = '\n' if line.endswith('\n') else ''
          out.append(f'  {m.group(1)}:{m.group(2)}{bumps[m.group(1)]}{m.group(4)}{nl}')
  ```
- **Failure scenario** (distinct from `#2089`'s `0.x` semver issue):
  1. `m.group(4)` captures everything after `X.Y.Z`, including any prerelease suffix (`-dev.69`). When a prerelease dependency like `zuraffa_core: ^8.0.0-dev.69` graduates to `8.0.1`, the rewrite appends `m.group(4)` and corrupts the constraint into `^8.0.1-dev.69`. (Also `latest_version()` on lines 34–41 is dead unused code.)
  2. `test/release/deps_autoupdate_test.dart` **never executes `scripts/deps_autoupdate.sh`** — it duplicates the Python snippet inline and tests a 2-line Dart `sameMajor` helper, providing zero regression coverage of the real script.
  3. `.github/workflows/deps-autoupdate.yml:46-52` verifies with `dart pub get --enforce-lockfile --no-example` + `dart test -j 2` without regenerating `.zorphy.dart` parts (`check_zorphy_parts.sh` / `zorphy_cli build`) and without refreshing `example/pubspec.lock`. Any automated `zorphy` minor bump opens a PR that immediately fails `zorphy-parts` in CI.
- **Single-PR fix**: Capture full semver (`\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?`) in group 3 of `deps_autoupdate.sh`, remove dead `latest_version()`, make `deps_autoupdate_test.dart` invoke the real script with an injectable pub API base URL / mock server, and update `deps-autoupdate.yml` to run `zorphy_cli build` and refresh `example/pubspec.lock`.

### 16. `scripts/mutation_secondary.sh` Fails on Zero-Mutant Files and Ignores Non-Survivor Gate Errors
- **Location**: `scripts/mutation_secondary.sh:169-187`
- **Quoted code**:
  ```bash
  # scripts/mutation_secondary.sh:169-186
  REPORT="$OUT/mutation-test.xunit.xml"
  if [ ! -f "$REPORT" ]; then
      echo "mutation_secondary: the sweep produced no report at $REPORT (exit $sweep_status)" >&2
      exit 1
  fi
  ...
  set +e
  scripts/mutation_gate.sh --scope "$SWEEP_MANIFEST" --report "$REPORT" \
      --require-report --strict > "$OUT/gate.log" 2>&1
  gate_status=$?
  set -e
  echo "mutation_secondary: gate verdict exit $gate_status (see $OUT/gate.log)"
  ```
- **Failure scenario**:
  1. Unlike `.github/workflows/mutation-gate.yaml:207-223` (which synthesizes an empty `0 / 0` xunit + HTML report when a shard owns only zero-mutant files), `mutation_secondary.sh` treats a missing report after a clean `sweep_status == 0` run as an error (`exit 1`), turning zero-mutant files in any of the 3 secondary manifests into permanent nightly CI failures.
  2. `gate_status` from `scripts/mutation_gate.sh` is logged and discarded unconditionally: if the gate exits 2 (schema/config/missing-head-marker/coverage-completeness error rather than exit 1 survivors), `mutation_secondary.sh` ignores it and exits 0.
- **Single-PR fix**: Synthesize empty `0 / 0` xunit + HTML evidence when `sweep_status == 0` and `$REPORT` is absent (matching `mutation-gate.yaml`), and exit non-zero whenever `gate_status` is neither `0` nor `1` (survivors). Add both cases to `test/release/mutation_secondary_test.dart`.

