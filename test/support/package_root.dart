import 'dart:io';
import 'dart:isolate';

/// The root of the [zuraffa_codegen] package, resolved from this test's own
/// package URI — never the process working directory — so the result is
/// identical no matter where the suite was launched from (#2319).
///
/// `package:<name>/<rel>` resolves under `<root>/lib/<rel>`, so the package
/// root (the directory holding `pubspec.yaml` and `bin/`) is the grandparent
/// of the resolved manifest path. Throws if the manifest cannot be resolved
/// or the resulting root is not a package root (fail closed).
Directory packageRoot() {
  final uri = Isolate.resolvePackageUriSync(
    Uri.parse('package:zuraffa_codegen/pubspec.yaml'),
  );
  if (uri == null) {
    throw StateError(
      'packageRoot: could not resolve package:zuraffa_codegen/pubspec.yaml',
    );
  }
  final root = File(uri.toFilePath()).parent.parent;
  if (!File('${root.path}/pubspec.yaml').existsSync()) {
    throw StateError(
      'packageRoot: resolved root $root has no pubspec.yaml; the test runner '
      'must be started with a package config that resolves zuraffa_codegen',
    );
  }
  return root;
}
