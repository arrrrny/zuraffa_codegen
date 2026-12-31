part of 'tdd_verify.dart';

/// The repo-tracked test-after waiver file `zfa tdd verify --branch` reads.
///
/// It is deliberately a file in the checkout, never the pull request body:
/// the branch audit is deterministic and offline, so a remote PR body cannot
/// be its input (#1334). The grammar is documented in `zfa tdd --help` and the
/// package README.
const String tddWaiverPath = '.zfa/tdd-waiver.txt';

/// One accepted row: a repository-root-relative path or glob, its reason, and
/// an optional commit scope.
class _TddWaiver {
  _TddWaiver(String pattern, this.reason, {this.commit})
    : _glob = Glob(pattern, context: p.posix);

  final String reason;

  /// The trailing `commit=<sha>` scope, or null for an unscoped row.
  ///
  /// A scoped waiver only matches while its commit is inside the audited
  /// base..head range, so a merged waiver never exempts a file in a later
  /// PR; an unscoped row still matches (backwards compatible with rows that
  /// predate the token).
  final String? commit;
  final Glob _glob;

  bool matches(String path) => _glob.matches(path);
}

/// Reads and validates [tddWaiverPath] under [root]; null when it is absent.
///
/// A malformed entry is a [ZfaMisuseError], never a silently dropped waiver:
/// the reason is mandatory, and a bad glob is named with its file:line.
List<_TddWaiver>? _readTddWaivers(String root) {
  final file = File(p.join(root, tddWaiverPath));
  if (!file.existsSync()) return null;
  final waivers = <_TddWaiver>[];
  final lines = file.readAsLinesSync();
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final entry = RegExp(r'^(\S+)\s+(.*\S)$').firstMatch(line);
    if (entry == null) {
      throw ZfaMisuseError(
        'tdd verify: $tddWaiverPath:${i + 1} is not "<path-or-glob> <reason>"',
        fixHint:
            'every waiver needs a path or glob and a reason, e.g. '
            '"lib/src/foo.dart  accepted test-after: legacy migration"',
      );
    }
    final pattern = entry.group(1)!;
    if (pattern == '*' || pattern == '**') {
      // A blanket waiver would exempt the whole tree, hiding every untracked
      // row; name the paths or globs the exemption covers instead.
      throw ZfaMisuseError(
        'tdd verify: $tddWaiverPath:${i + 1} is a blanket waiver "$pattern"; '
        'name the paths or globs it covers',
        fixHint:
            'a "*" or "**" waiver exempts every file; list the paths, e.g. '
            '"lib/src/legacy/*.dart  accepted test-after"',
      );
    }
    // An optional trailing `commit=<sha>` scopes the waiver to that commit
    // being inside the audited base..head range, so a merged waiver never
    // exempts a file in a later PR. A malformed token is a usage error, never
    // a silent unscoped waiver; an unscoped row (no commit=) is allowed but
    // is exactly the permanent exemption this file exists to prevent.
    final rest = entry.group(2)!;
    final scope = RegExp(r'^(.*?)\s*commit=([0-9a-f]{7,40})$').firstMatch(rest);
    final String reason;
    final String? commit;
    if (scope != null) {
      reason = scope.group(1)!;
      commit = scope.group(2)!;
    } else if (rest.contains('commit=')) {
      throw ZfaMisuseError(
        'tdd verify: $tddWaiverPath:${i + 1} has a malformed commit= token: '
        '"$rest" (expected a trailing "commit=<sha>")',
        fixHint:
            'scope a waiver with a trailing "commit=<sha>" after the '
            'reason, or drop the token to waive without a commit scope',
      );
    } else {
      reason = rest;
      commit = null;
    }
    if (reason.trim().isEmpty) {
      throw ZfaMisuseError(
        'tdd verify: $tddWaiverPath:${i + 1} has no reason',
        fixHint:
            'every waiver needs a path or glob, a reason, and an '
            'optional trailing "commit=<sha>" scope',
      );
    }
    final _TddWaiver waiver;
    try {
      waiver = _TddWaiver(pattern, reason, commit: commit);
    } on FormatException catch (error) {
      throw ZfaMisuseError(
        'tdd verify: $tddWaiverPath:${i + 1}: invalid glob "$pattern": '
        '${error.message}',
        fixHint: 'fix the pattern or quote it as an exact path',
      );
    }
    waivers.add(waiver);
  }
  return waivers;
}

/// The first waiver whose pattern matches [path] and whose commit scope
/// (when present) is inside [rangeShas], or null.
///
/// A scoped waiver whose commit is not in [rangeShas] does not apply and the
/// scan continues, so a stale, already-merged scope can never waive a row;
/// an unresolvable commit is treated the same way (fail closed).
_TddWaiver? _matchingWaiver(
  List<_TddWaiver>? waivers,
  String path, {
  required String root,
  required ZfaProcessManager processes,
  required Set<String> rangeShas,
}) {
  if (waivers == null) return null;
  for (final waiver in waivers) {
    if (!waiver.matches(path)) continue;
    final commit = waiver.commit;
    if (commit != null) {
      final full = _git(root, [
        'rev-parse',
        '--verify',
        commit,
      ], processes).trim();
      if (full.isEmpty || !rangeShas.contains(full)) continue;
    }
    return waiver;
  }
  return null;
}
