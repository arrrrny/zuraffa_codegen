part of 'durable_dda_plugin.dart';

/// The same-library wrapper that calls [methodName] when it is
/// library-private, or null when it is public and callable directly.
///
/// Deterministic and collision-free per task: the task name with the
/// private method's underscore kept, so `_fetch` on `PrivateTask` becomes
/// `zfaPrivateTask_fetch`. The readers and the companion emitter share this
/// one function so the generated call and the appended definition always
/// name the same wrapper (issue #1760).
String? _wrapperName(String taskName, String methodName) =>
    methodName.startsWith('_') ? 'zfa$taskName$methodName' : null;
