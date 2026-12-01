/// The ratified `zfa` exit-code protocol.
///
/// Exit codes are an API: agents parse verdicts, not prose. Every non-zero
/// exit carries a machine-actionable `--> fix: …` line as its last line.
///
/// | code | name     | meaning                                                  |
/// |------|----------|----------------------------------------------------------|
/// | 0    | success  | the operation ran and everything passed                   |
/// | 1    | failure  | honest negative verdict (RED, audit failure, runtime)     |
/// | 2    | usage    | the operation could not run as invoked                    |
/// | 3    | drift    | contract/spec/manifest drift                              |
/// | 4    | conflict | state conflict (concurrent ownership, stale evidence)      |
library;

/// The canonical exit codes plus the legacy mapping.
abstract final class ExitProtocol {
  /// `0` — success / GREEN / complete.
  static const int success = 0;

  /// `1` — RED / stopped / audit or runtime failure.
  static const int failure = 1;

  /// `2` — usage/grammar error; canonical home of the legacy `64`.
  static const int usage = 2;

  /// `3` — contract, manifest, template or traceability drift.
  static const int drift = 3;

  /// `4` — state conflict such as concurrent run ownership.
  static const int conflict = 4;

  /// The pre-protocol EX_USAGE code. Recognized only by [canonicalize].
  static const int legacyUsage = 64;

  /// Maps a legacy exit code onto its canonical protocol code; unknown
  /// codes pass through unchanged.
  static int canonicalize(int legacy) => legacy == legacyUsage ? usage : legacy;

  /// The machine-actionable fix line every non-zero exit ends with.
  static String fixLine(String fix) => '--> fix: $fix';

  /// The protocol table, printed verbatim by `zfa --help`.
  static const String tableDoc = '''
0  success   the operation ran and passed
1  failure   honest negative verdict (RED, audit failure, runtime)
2  usage     the operation could not run as invoked
3  drift     contract, manifest or traceability drift
4  conflict  state conflict - concurrent ownership, stale evidence''';
}
