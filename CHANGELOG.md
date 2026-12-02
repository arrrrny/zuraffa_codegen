## 8.0.0-dev.3

- Staging publishability pass: add `repository`/`homepage` to the pubspec and
  consolidate the top-level `tools/` scripts into the singular `tool/` directory
  so `dart pub publish --dry-run` is warning-free (the staging gate before a
  production publish).

## 8.0.0-dev.2

- First publish of the Layer 2 generator to pub.dev. `zuraffa_core` moves from
  the git source to the hosted `^8.0.0-dev.2` constraint now that the kernel is
  published on the `8.0.0-dev.N` line (arrrrny/zuraffa#2257) — a git-sourced
  dependency cannot be published, so this is what makes the carrier publishable.

## 8.0.0-dev.1

- First published carrier of the Zuraffa v8 Layer 2 generator line, carrying
  the closed upstream epic #15 (ZCG-000 — pure-Dart AST generator & verifier
  split anchored on zorphy 3.0.0-dev.10 and zuraffa_core v8.0.0). Unblocks the
  consumers locked on `arrrrny/zuraffa_codegen#15`.

## 0.0.1

- Initial scaffold (pre-release line `8.0.0-dev.N` begins with the first published carrier).