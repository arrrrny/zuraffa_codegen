# Tasks: federated audit StringBuffer regression

- [x] T001 Reproduce the zero-StringBuffer gate failure on clean master and file issue #1317.
- [x] T002 [behavior: A1] [behavior: A2] Replace buffer accumulation with separator-free list joining while preserving scanner behavior (mandatory).
- [x] T003 [behavior: A3] Run the zero-StringBuffer gate and complete federated-plugin audit suite (mandatory).
- [ ] T004 [behavior: A4] Run format, fatal-infos analysis, and branch TDD verification; open a PR closing #1317.
