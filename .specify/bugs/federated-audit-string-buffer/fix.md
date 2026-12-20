# Bug Fix: Remove StringBuffer from the federated platform scanner

- **Slug**: federated-audit-string-buffer
- **Fixed**: 2026-12-21T02:35:00+03:00
- **Assessment**: ./assessment.md
- **Status**: applied
- **TDD artifacts**: ./tdd/test-list.md, ./tdd/cycle-log.md

## Summary

Replaced `StringBuffer` accumulation in `FederatedPluginAudit._code` with a `List<String>` and separator-free `join()`. Scanner behavior and public API are unchanged.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/proof/federated_plugin_audit.dart` | modified | Five-line accumulation-mechanism change; every scanner branch is preserved. |
| `.specify/bugs/federated-audit-string-buffer/**` | added | Issue #1317, assessment, spec, tasks, and red/green evidence. |

## Local Verification

- Clean-master red gate → `Actual: ['lib/src/proof/federated_plugin_audit.dart']` (`/tmp/zuraffa-codegen-stringbuffer-master-red.log`).
- Post-fix zero-StringBuffer gate → 1/1 passed.
- Federated-plugin audit suite → 27/27 passed unchanged.
- Fatal-infos analysis → no issues; format → 0 changed.
- Branch TDD audit → `EXISTING_TEST`; PR body carries the explicit `test-after waiver:` required by `scripts/tdd_verify_ci.sh` because the pre-existing gate was already red and no new observable behavior was added.

## Deviations from Assessment

No new test was added: the existing repository-wide gate is the regression test and the established public behavior suite already covers the scanner's contract. The installed CLI lacks `tdd plan`/`tdd run`; the existing red gate and final branch audit provide the evidence.
