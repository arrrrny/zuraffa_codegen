part of 'agent_tools_plugin.dart';

/// The package a test scaffold imports when the consumer package is known.
///
/// Without it (a bare plugin test) the scaffold imports its siblings
/// relatively, which needs no pubspec and is always valid from the test's own
/// location.
typedef _PackageName = String?;

/// The shared references every agent-tool emitter interpolates.
extension _AgentToolEmitterSupport on _AgentToolEmitter {
  /// The import URI of [path] as seen from [from] (both repo-relative).
  String _uriOf(String path, {required String from}) {
    final package = packageName;
    if (package != null && path.startsWith('lib/')) {
      return 'package:$package/${path.substring('lib/'.length)}';
    }
    return p.url.relative(path, from: p.url.dirname(from));
  }

  /// The paired test path for [source], following AGENTS.md rule 11.
  String _testPathFor(String source) {
    var relative = source;
    for (final prefix in const ['lib/src/', 'lib/']) {
      if (relative.startsWith(prefix)) {
        relative = relative.substring(prefix.length);
        break;
      }
    }
    final stem = relative.endsWith('.dart')
        ? relative.substring(0, relative.length - '.dart'.length)
        : relative;
    return 'test/${stem}_test.dart';
  }

  /// The kernel context reference every emitted signature carries.
  Reference _zfaContext() => refer('ZfaContext', SpecUrls.zuraffaCore);

  /// Whether a declared field type admits `null`, so a missing wire key is not
  /// a decode failure.
  bool _isNullable(String type) {
    final trimmed = type.trim();
    return trimmed.endsWith('?') || trimmed == 'dynamic';
  }
}
