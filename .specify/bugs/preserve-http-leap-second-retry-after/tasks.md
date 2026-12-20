# Tasks: Preserve HTTP leap-second Retry-After handling

- [x] [A1] Add and observe the emitted-consumer leap-second acceptance test failing before the generator change.
- [x] [A4] Add and observe the emitted-source leap-second contract failing before the generator change.
- [x] [U1] Restore the generator's legal `23:59:60` rollover with the smallest emitter change and make A1/A4 green.
- [x] [A3] Record the pre-existing impossible-date and out-of-range rejection as a boundary baseline.
- [x] [A2] Record the pre-existing `:60` outside `23:59` rejection as a boundary baseline.
- [x] [U2] Pin the invalid-`:60` boundary through the emitted consumer as a baseline.
- [ ] Run the focused regression suite, format, analyzer, and TDD audit; record the fix report.
