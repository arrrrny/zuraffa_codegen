part of 'tdd_verify.dart';

/// The repo-tracked test-after waiver file `zfa tdd verify --branch` reads.
///
/// It is deliberately a file in the checkout, never the pull request body:
/// the branch audit is deterministic and offline, so a remote PR body cannot
/// be its input (#1334). The grammar is documented in `zfa tdd --help` and the
/// package README.
const String tddWaiverPath = '.zfa/tdd-waiver.txt';

/// One accepted row: a repository-root-relative path or glob and its reason.
class _TddWaiver {
  _TddWaiver(String pattern, this.reason)
    : _glob = Glob(pattern, context: p.posix);

  final String reason;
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
    final _TddWaiver waiver;
    try {
      waiver = _TddWaiver(pattern, entry.group(2)!);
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

/// The first waiver whose pattern matches [path], or null.
_TddWaiver? _matchingWaiver(List<_TddWaiver>? waivers, String path) {
  if (waivers == null) return null;
  for (final waiver in waivers) {
    if (waiver.matches(path)) return waiver;
  }
  return null;
}
