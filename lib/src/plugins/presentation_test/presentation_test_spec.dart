/// The declarative spec behind one `zfa make test` step.
///
/// The emitter writes the test for generated presentation artifacts: the
/// `UiScreenDocument` JSON screen and the codec registry that accompanies it.
/// The mandate that drives this package forbids a handwritten test for
/// generated output, so the test is generated from the same spec as the
/// artifacts it asserts (zuraffa_codegen#637).
library;

import 'package:path/path.dart' as p;

/// One generated presentation test.
class PresentationTestSpec {
  /// Creates a spec.
  const PresentationTestSpec({
    required this.groupName,
    required this.screenPath,
    required this.registryPath,
    required this.registryClass,
    this.outputPath,
  });

  /// The `group(...)` name, e.g. `AgentWorkspaceUi`.
  final String groupName;

  /// The package-relative path of the screen JSON the test reads.
  final String screenPath;

  /// The package-relative path of the codec registry the test imports.
  final String registryPath;

  /// The codec registry class name.
  final String registryClass;

  /// The test file path; defaults to the screen path mirrored under `test/`.
  final String? outputPath;

  /// The test file path.
  ///
  /// `lib/src/presentation/dynamic_ui/agent_workspace_screen.json` mirrors to
  /// `test/presentation/dynamic_ui/agent_workspace_ui_test.dart`.
  String get resolvedOutputPath {
    final explicit = outputPath;
    if (explicit != null) return explicit;
    final relative = screenPath.startsWith('lib/src/')
        ? screenPath.substring('lib/src/'.length)
        : screenPath;
    final withoutJson = relative.endsWith('_screen.json')
        ? '${relative.substring(0, relative.length - '_screen.json'.length)}'
              '_ui_test.dart'
        : '${relative.replaceAll('.json', '')}_test.dart';
    return 'test/$withoutJson';
  }

  /// The registry import.
  ///
  /// A `package:` URI when [packageName] is known and the registry lives under
  /// `lib/` (a relative import into `lib/` is `avoid_relative_lib_imports`);
  /// otherwise the path relative to the test file.
  String registryImport({String? packageName}) {
    final package = packageName;
    if (package != null &&
        package.isNotEmpty &&
        registryPath.startsWith('lib/')) {
      return 'package:$package/${registryPath.substring('lib/'.length)}';
    }
    return p.posix.relative(
      registryPath,
      from: p.posix.dirname(resolvedOutputPath),
    );
  }
}
