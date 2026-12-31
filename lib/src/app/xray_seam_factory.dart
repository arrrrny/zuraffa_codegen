/// The app-side X-Ray seam emitter (zuraffa_codegen#757).
///
/// `zfa app` already emits the application composition root; this factory
/// emits the runtime half an agent inspects it through. One manifest in,
/// eight files out:
///
///  * `lib/src/xray/zfa_xray.dart` — the seam root: the proof.v2 header, the
///    imports every part shares, the `part` directives, and the pure
///    tree/diff helpers. It exposes the probes the codegen MCP X-Ray bridge
///    evaluates by name
///    (`zfaXrayQueryStoreJson`, `zfaXrayDispatchIntentJson`,
///    `zfaXrayTreeJson`, `zfaXrayDiffJson`, `zfaXrayUiActJson`,
///    `zfaXrayUiQueryJson`, `zfaXraySeedStoreJson`, `zfaXrayWaitTaskIdleJson`),
///    registers the thirteen `ext.zuraffa.*` VM-service extensions
///    (`describe`, `query`, `dispatch`, `stream.open`, `stream.poll`,
///    `stream.cancel`, `navigate`, `tree`, `diff`, `ui.act`, `ui.query`,
///    `store.seed`, `task.waitIdle`), and carries the narrow `ZfaXrayUiHook`
///    seam `zuraffa_ui` attaches its `UiNode` tree/diff serializer to when
///    mounted (arrrrny/zuraffa_ui#181).
///  * `lib/src/xray/zfa_xray/bindings.dart` — the three facade classes
///    (`ZfaXrayIntentBinding`, `ZfaXrayStreamBinding`, `ZfaXrayUiHook`), as
///    whole units.
///  * `lib/src/xray/zfa_xray/state.dart` — the stream/state classes, the
///    state fields, and the registration flag.
///  * `lib/src/xray/zfa_xray/json_dispatch.dart` — the nine request/response
///    probes.
///  * `lib/src/xray/zfa_xray/poll_open_stream.dart` — the open/poll/cancel/
///    navigate stream probes.
///  * `lib/src/xray/zfa_xray/registrar.dart` — install/uninstall and the
///    hook register/clear pair.
///
/// Each part is a `part of` the root and declares no imports, so the emitted
/// public API is identical to the single-file seam the split replaces.
///
///  * `test/xray/xray_test_client.dart` — `XrayTestClient`, the typed E2E
///    harness both a headless `dart test` and a live Flutter VM-service
///    attachment drive through one transport interface. It is test-only: the
///    client and its VM-service dependency live in the consumer's `test/` and
///    `dev_dependencies`, never in production `lib/` (issue #2221).
///  * `test/xray/zfa_xray_test.dart` — the Day-1 E2E suite: it installs the
///    seam over an in-memory store and a fake navigation port, asserts every
///    probe's answer, and pins the release guard (every registration lives
///    inside the `assert` closure).
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`) and
/// byte-deterministic: the same manifest always yields the same bytes.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
part 'xray_wire_helpers.dart';
part 'xray_probe_emitter.dart';
part 'xray_probe_emitter_nav.dart';
part 'xray_ui_probe_emitter.dart';
part 'xray_extension_registrar_emitter.dart';
part 'xray_state_emitter.dart';
part 'xray_test_client_emitter.dart';
part 'xray_test_client_transport_emitter.dart';
part 'xray_test_suite_emitter.dart';
part 'xray_test_fixtures.dart';

/// One generated X-Ray probe and everything derived from it.
typedef _Probe = ({
  String probe,
  String extension,
  String function,
  bool request,
  bool awaited,
});

/// Emits the app-side X-Ray seam, its test client and their E2E suite.
final class XraySeamFactory {
  /// Creates a factory.
  const XraySeamFactory();

  /// The emitted probe library `zuraffa_ui` hooks its tree/diff serializer
  /// into and the MCP X-Ray bridge evaluates by name.
  static const String seamPath = 'lib/src/xray/zfa_xray.dart';

  /// The emitted E2E test client both a headless run and a live VM-service
  /// attachment drive.
  static const String testClientPath = 'test/xray/xray_test_client.dart';

  /// The emitted Day-1 E2E suite.
  static const String testPath = 'test/xray/zfa_xray_test.dart';

  /// The emitted seam part paths, under the root's directory, in the order
  /// the root lists them (zuraffa_codegen#1869). The root is the library the
  /// consumer imports; each part is one cohesive group that sees the root's
  /// imports, so the emitted public API is identical to the single-file seam
  /// the split replaces. The three facade classes are whole-unit declarations
  /// and stay together in the `bindings` part.
  static const List<String> seamPartPaths = <String>[
    'lib/src/xray/zfa_xray/bindings.dart',
    'lib/src/xray/zfa_xray/state.dart',
    'lib/src/xray/zfa_xray/json_dispatch.dart',
    'lib/src/xray/zfa_xray/poll_open_stream.dart',
    'lib/src/xray/zfa_xray/registrar.dart',
  ];

  /// The `part` URI the root writes for [partPath]: the path minus the
  /// `lib/src/xray/` prefix the root sits beside.
  static String _partUri(String partPath) =>
      partPath.substring('lib/src/xray/'.length);

  /// The `part of` URI a part writes for the root: one level up, since the
  /// parts live in the root's own directory.
  static const String _partOfUri = '../zfa_xray.dart';

  /// The generated-file header, matching the one [AppCompositionFactory]
  /// stamps so `ZFA015` treats these as generated.
  static const String generatedHeader =
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT';

  /// Plans the X-Ray files for the application named [appName] targeting the
  /// kernel [coreVersion], in sorted path order.
  ///
  /// [kernelImport] is the facade barrel every emitted file imports for the
  /// kernel surface; it defaults to the aggregate `zuraffa` package, never the
  /// Flutter facade, because these files are pure-Dart kernel (they must stay
  /// in the headless import closure, zuraffa_codegen#1341).
  List<FileOperation> emit({
    required String appName,
    required String coreVersion,
    String kernelImport = zuraffaBarrelUrl,
  }) {
    final files = <String, String>{
      seamPath: _seamRoot(appName, coreVersion, kernelImport),
      for (final path in seamPartPaths)
        path: _seamPart(appName, coreVersion, path),
      testClientPath: _testClient(appName, coreVersion, kernelImport),
      testPath: _testSuite(appName, coreVersion, kernelImport),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  // ---------------------------------------------------------------------------
  // lib/src/xray/zfa_xray.dart
  // ---------------------------------------------------------------------------

  /// The seam root: the proof.v2 header, the imports every part shares, the
  /// `part` directives, and the pure tree/diff helpers the issue names for
  /// the root. The root is the library a consumer imports, so the parts'
  /// public members are reachable through it exactly as they were in the
  /// single-file seam.
  String _seamRoot(String appName, String coreVersion, String kernelImport) =>
      _emit(
        appName,
        coreVersion,
        Library((lib) {
          lib
            ..directives.addAll([
              Directive.import('dart:async'),
              Directive.import('dart:convert'),
              Directive.import('dart:developer', as: 'developer'),
              Directive.import(kernelImport),
              for (final path in seamPartPaths) Directive.part(_partUri(path)),
            ])
            ..body.addAll([
              _prefixConstant(),
              _matchesHelper(),
              _orderedHelper(),
              _compareRecordsHelper(),
              _compareValuesHelper(),
              _requireState(),
              _decodeRequest(),
              _stringField(),
              _failureHelper(),
              _guardHelper(),
              _guardAsyncHelper(),
            ]);
        }),
      );

  /// One seam part: a `part of` the root carrying one cohesive group. A part
  /// declares no imports — it sees the root's — so the emitted public API is
  /// unchanged by the split (#1869).
  String _seamPart(String appName, String coreVersion, String partPath) {
    final members = _seamPartMembers[partPath]!;
    return _emit(
      appName,
      coreVersion,
      Library((lib) {
        lib
          ..directives.add(Directive.partOf(_partOfUri))
          ..body.addAll(members);
      }),
    );
  }

  /// The members each seam part carries, in emission order.
  Map<String, List<Spec>> get _seamPartMembers => <String, List<Spec>>{
    seamPartPaths[0]: [
      _uiHookClass(),
      _intentBindingClass(),
      _streamBindingClass(),
    ],
    seamPartPaths[1]: [
      _streamStateClass(),
      _stateClass(),
      _stateField(),
      _pendingUiHookField(),
      _extensionsRegisteredField(),
    ],
    seamPartPaths[2]: [
      _describeProbe(),
      _queryProbe(),
      _dispatchProbe(),
      _treeProbe(),
      _diffProbe(),
      _uiActProbe(),
      _uiQueryProbe(),
      _seedStoreProbe(),
      _waitTaskIdleProbe(),
    ],
    seamPartPaths[3]: [
      _openStreamProbe(),
      _pollStreamProbe(),
      _cancelStreamProbe(),
      _navigateProbe(),
    ],
    seamPartPaths[4]: [_install(), _uninstall(), _registerHook(), _clearHook()],
  };

  /// Every generated probe, ONCE: the `XrayProbeSet` constant naming it, the
  /// `ext.zuraffa.*` extension exposing it, the seam function answering it,
  /// whether that function takes the request JSON, and whether it is async.
  ///
  /// The registration list, the probe constants and the probe→extension map
  /// are all derived from this list, so a probe cannot be registered without
  /// being wireable by name.
  static const List<_Probe> _probes = [
    (
      probe: 'describe',
      extension: 'describe',
      function: 'zfaXrayDescribeJson',
      request: false,
      awaited: false,
    ),
    (
      probe: 'queryStore',
      extension: 'query',
      function: 'zfaXrayQueryStoreJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'dispatchIntent',
      extension: 'dispatch',
      function: 'zfaXrayDispatchIntentJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'openStream',
      extension: 'stream.open',
      function: 'zfaXrayOpenStreamJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'pollStream',
      extension: 'stream.poll',
      function: 'zfaXrayPollStreamJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'cancelStream',
      extension: 'stream.cancel',
      function: 'zfaXrayCancelStreamJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'navigate',
      extension: 'navigate',
      function: 'zfaXrayNavigateJson',
      request: true,
      awaited: true,
    ),
    (
      probe: 'tree',
      extension: 'tree',
      function: 'zfaXrayTreeJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'diff',
      extension: 'diff',
      function: 'zfaXrayDiffJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'uiAct',
      extension: 'ui.act',
      function: 'zfaXrayUiActJson',
      request: true,
      awaited: true,
    ),
    (
      probe: 'uiQuery',
      extension: 'ui.query',
      function: 'zfaXrayUiQueryJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'seedStore',
      extension: 'store.seed',
      function: 'zfaXraySeedStoreJson',
      request: true,
      awaited: false,
    ),
    (
      probe: 'waitTaskIdle',
      extension: 'task.waitIdle',
      function: 'zfaXrayWaitTaskIdleJson',
      request: true,
      awaited: true,
    ),
  ];

  /// `(extension name, expression answering its JSON)` in registration order.
  static List<(String, String)> get _extensions => [
    for (final probe in _probes) (probe.extension, _answer(probe)),
  ];
}
