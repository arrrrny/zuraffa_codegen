# Bug Assessment: the release tag lands on the pre-bump commit

- **Slug**: release-tag-pre-bump-commit
- **Created**: 2026-12-18
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1022 (host `github.com` — allowlisted URL branch; already tracked, so no new issue is filed)
- **Verdict**: valid
- **Severity**: medium

## Report (summarized)

Issue #1022, filed by `arrrrny` with label `bug`: publishing `8.0.0-dev.49`
left `v8.0.0-dev.49` on a commit whose tree still says `8.0.0-dev.48`, so a
checkout of the tag builds dev.48 source instead of the published dev.49
artifact. The issue also notes that no GitHub release exists for dev.48/dev.49
and that CHANGELOG.md has no sections for them.

## Symptom

`git tag v<version>` records HEAD's **committed** tree. `release.sh --version`
rewrites `pubspec.yaml` and `lib/src/version.dart` in the **working tree** and
tags HEAD without committing the rewrite, so the tag names the previous
version's source and the release archive does not reproduce the artifact.

## Reproduction

Run in a clone of `arrrrny/zuraffa_codegen` at `origin/master`:

```
$ git rev-parse --short v8.0.0-dev.49^{commit}
95f97862
$ git show v8.0.0-dev.49^{commit}:pubspec.yaml | grep ^version:
version: 8.0.0-dev.48
$ git show v8.0.0-dev.49^{commit}:lib/src/version.dart | grep packageVersion
const String packageVersion = '8.0.0-dev.48';
$ git log --oneline 95f97862..origin/master -- pubspec.yaml
61d0f451 chore(release): 8.0.0-dev.49
```

The tag names `95f97862` while the bump commit `61d0f451` is a later
descendant. The previous release is consistent by contrast:
`v8.0.0-dev.48` -> `f78249cd` (`chore(release): 8.0.0-dev.48`).

## Suspected Code Paths

- `scripts/release.sh:154-169` — the `--version` rewrite of `pubspec.yaml`
  and `lib/src/version.dart` happens in the working tree, never committed.
- `scripts/release.sh:229-235` — the production publish step runs
  `git tag v$RELEASE_VERSION` + `git push origin v$RELEASE_VERSION` on HEAD
  after `dart pub publish`, with no commit and no guard that HEAD carries the
  released version.

## Root Cause Hypothesis

The tag step assumes the working tree rewrite is already part of HEAD. It is
not: nothing in the script commits it, so the tag records the pre-bump commit
and the source archive diverges from the published artifact. Confidence: high.

## Proposed Remediation

**Preferred**: in the production path, after the release gate (so a red gate
creates no commit) and **before** the publish:

1. Commit the release's own files (`pubspec.yaml`, `lib/src/version.dart`,
   `example/pubspec.lock` refreshed by the gate, `CHANGELOG.md` when edited)
   as `chore(release): <version>`.
2. Refuse to continue unless `git show HEAD:pubspec.yaml` carries the release
   version, the tracked tree is clean, and `v<version>` does not already name
   another commit.
3. Tag that commit after the publish (as today), creating the tag only when it
   does not exist yet, then push it.

Reconciling `v8.0.0-dev.49` itself is a destructive remote rewrite
(`git tag -f` + `git push --force origin v8.0.0-dev.49`) and stays an
operator action; the script now refuses to release over a stale tag.

**Alternative** (rejected): only refuse to tag on a dirty tree. That aborts
**after** the publish, leaving a published artifact with no tag at all.

**Files likely to change**:
- `scripts/release.sh`
- `test/release/release_script_test.dart`
- `PUBLISH.md`
- `CHANGELOG.md`

**Tests to add or update**:
- production release in a git fixture: the tag names the release commit and
  that commit's tree carries the new version;
- a dirty tracked tree aborts before the publish and creates no tag;
- an existing `v<version>` on another commit aborts before the publish.

## Risks & Considerations

- `release.sh` now creates a commit: the release clone must carry a git
  identity and push rights for the tag (both already required by the existing
  tag push).
- The dirty-tree guard is deliberately limited to tracked changes so
  untracked local-only files (`.env`) do not block a release.
- Reconciling the existing `v8.0.0-dev.49` tag is not automated here.

## Open Questions

- None: the issue states the expected behavior and both acceptable fixes.
