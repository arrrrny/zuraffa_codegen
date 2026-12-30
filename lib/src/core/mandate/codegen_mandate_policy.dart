/// The `zuraffa-codegen` mandate's scope policy.
///
/// A codegen-mandated delivery requires every delivered line to be emitted by
/// `zuraffa_codegen` (zuraffa_codegen#357 is the first record of a delivery
/// that could not satisfy it). The mandate governs what a delivery *ships*: a
/// test file is the evidence that the shipped behavior is pinned, not part of
/// the runtime surface the mandate keeps reproducible, so it is exempt
/// (zuraffa_codegen#627).
///
/// Emitters that can express a test remain the preferred path — `zfa make
/// entity` and `zfa make usecase` emit their paired tests. The exemption
/// covers the suites no emitter can state portably yet: an E2E suite driving a
/// scripted driver through the real use-case layer, and a static-scan audit
/// with positive controls. The written policy is `doc/codegen-mandate.md`;
/// this library is its machine-checkable half.
library;

import 'package:path/path.dart' as p;

/// Why a delivered path is exempt from the codegen mandate.
enum CodegenMandateExemption {
  /// A test file: verification evidence, not shipped runtime surface.
  testFile('test files are evidence, not shipped runtime surface');

  const CodegenMandateExemption(this.reason);

  /// The one-line justification, suitable for an audit row.
  final String reason;
}

/// Decides which delivered paths the codegen mandate covers.
final class CodegenMandatePolicy {
  /// Creates the policy.
  const CodegenMandatePolicy();

  /// Directory names whose whole subtree is test evidence.
  ///
  /// `test` is Dart's convention; `integration_test` is Flutter's. A
  /// delivery may nest either under a package directory
  /// (`greenfield/test/e2e/…`), so the match is on any segment, not only the
  /// first.
  static const Set<String> testDirectoryNames = {'test', 'integration_test'};

  /// The exemption for [path], or `null` when the mandate covers it.
  ///
  /// [path] may be relative or absolute, use `/` or `\` separators, and carry
  /// a `./` prefix: it is normalized before matching, and `..` segments
  /// resolve as they do on disk, so a path that traverses out of a test
  /// directory is judged on the path it lands on.
  CodegenMandateExemption? exemptionFor(String path) {
    final normalized = p.posix.normalize(path.replaceAll(r'\', '/'));
    if (normalized.isEmpty || normalized == '.') return null;
    final segments = normalized
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (segments.isEmpty) return null;
    final basename = segments.last;
    final directories = segments.take(segments.length - 1);
    if (directories.any(testDirectoryNames.contains) ||
        basename.endsWith('_test.dart')) {
      return CodegenMandateExemption.testFile;
    }
    return null;
  }

  /// Whether the mandate covers [path] (it is shipped code, not test
  /// evidence).
  bool isCovered(String path) => exemptionFor(path) == null;
}
