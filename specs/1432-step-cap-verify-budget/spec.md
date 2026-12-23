# Feature Specification: verify-job budget covers the full suite

**Feature Branch**: `feat/issue-1432`

**Created**: 2026-12-23

**Status**: Draft

**Input**: Issue arrrrny/zuraffa_codegen#1432 — "step cap: local_ci verify coverage killed at the verify job's 120m timeout on moskva"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A merge gate that certifies the tree instead of dying mid-suite (Priority: P1)

The operator (or the forklift merge task) runs the repository's local CI gate on a 2-core shared host. The whole suite runs to completion, so the gate reports a real verdict (green or red) instead of being killed at a budget cap while the suite is still progressing.

**Why this priority**: A killed run certifies nothing. It costs the full wall time and produces no verdict, and it blocks merge certification on every host whose suite does not fit the job budget.

**Independent Test**: Run the gate on a host where the full suite takes longer than the old 120-minute job budget and shorter than the new one; the coverage step must reach its own verdict rather than `exit -15` from a job timeout.

**Acceptance Scenarios**:

1. **Given** the full `dart test -j 2` suite needs roughly four hours on a 2-core shared host, **When** the verify job runs under the local CI engine, **Then** the job budget outlasts the suite and the step reports its own result.
2. **Given** the verify job's declared budget, **When** the outer gate budget is read from the adapter header, **Then** it is larger than the verify job's budget so the outer wrapper never kills the run first.
3. **Given** a future change that lowers the verify budget below what the measured suite needs, **When** the release test suite runs, **Then** it fails and names the reason.

---

### Edge Cases

- The suite is progressing but silent (`aliveQuiet`): a budget cap must not be mistaken for a hang. Progress heartbeats keep the run alive; only a real job timeout ends it.
- A host is faster than moskva: the budget is a ceiling, not a target, so a faster host finishes early and is unaffected.
- A genuinely hung step: the engine's idle watchdog still kills flat-CPU silence long before the job budget, so a larger budget does not make hangs unbounded.
- The outer gate budget is used by other tooling: it must stay a plain seconds integer in the adapter header, in the established format.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The verify job MUST declare a timeout that exceeds the measured full-suite wall time on the slowest supported host shape (2 cores, shared), with headroom for batch-time variance.
- **FR-002**: The local CI adapter MUST declare an outer gate budget (`# gate-timeout:`, seconds) strictly greater than the verify job's timeout, so the wrapper cannot pre-empt the job.
- **FR-003**: The budgets MUST be pinned by an asserting release test: a future reduction below the measured need fails the suite with the measurement in its reason.
- **FR-004**: The merge gate MUST keep running the whole suite; a changed-slice run MUST NOT replace it (the merge task is the fleet's only whole-suite owner).

### Key Entities

- **Verify job budget**: the `timeout-minutes` the coverage step inherits as "what is left of the job".
- **Outer gate budget**: the `# gate-timeout:` seconds header read by the gate runner.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a host whose full suite takes ~240 minutes, the verify job is not killed by its own timeout; the coverage step settles with its own exit status.
- **SC-002**: The outer gate budget is strictly greater than the verify job budget (asserted by the release suite).
- **SC-003**: Lowering the verify timeout below the measured need turns the release suite red (asserted by a deliberately failing threshold in a scratch edit).

## Assumptions

- The measurement in issue #1432 is the authority: at the kill, batch 17/34 after ~120 minutes, i.e. ~7 minutes per batch and ~240 minutes for the full 527-file suite at `-j 2`; the issue's "roughly 3.5 hours" is the same measurement rounded down.
- Hosted GitHub runners are faster; the budget is sized for the slowest shared local host, not the hosted one.
- The engine's idle watchdog, not the job budget, is the hang protection.
