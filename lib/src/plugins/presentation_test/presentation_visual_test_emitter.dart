/// The Flutter widget/visual verification emitter (zuraffa_codegen#698).
///
/// The document-only test proves the committed `UiScreenDocument` is
/// structurally sound; this suite proves the *rendered* workspace behaves:
/// every contract id renders through the real `zuraffa_ui` renderer, text
/// reaches the screen reader, RTL and large text do not overflow, the first
/// frame lands inside a budget, a settled frame rebuilds nothing, the surface
/// matches a recorded golden, an invalid document degrades to the boundary
/// error card and recovers, and two `SocketZfaLink` clients stay synchronized
/// across a reconnect.
///
/// Checks that need host knowledge the generator cannot infer (the app's
/// entity descriptors, intent codecs, browser slots, localized fixtures or
/// session-lock policy) are emitted as explicitly skipped tests, so the suite
/// records every unrun host check instead of silently omitting it.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import 'presentation_test_spec.dart';

/// Emits the visual verification suite for one dynamic-UI presentation.
class PresentationVisualTestEmitter {
  /// Creates an emitter.
  const PresentationVisualTestEmitter();

  /// The generated test library for [spec].
  String emit(PresentationTestSpec spec, {String? packageName}) {
    return CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            Directive.import('dart:async'),
            Directive.import('dart:convert'),
            Directive.import('dart:io'),
            Directive.import('dart:ui', as: 'ui'),
            Directive.import('package:flutter/rendering.dart'),
            Directive.import('package:flutter/widgets.dart'),
            Directive.import('package:flutter_test/flutter_test.dart'),
            Directive.import(
              'package:zorphy_annotation/zorphy_annotation.dart',
            ),
            Directive.import('package:zuraffa_core/durable.dart'),
            Directive.import('package:zuraffa_core/runtime.dart'),
            Directive.import('package:zuraffa_ui/testing.dart'),
            Directive.import('package:zuraffa_ui/zfa.dart'),
            Directive.import(spec.registryImport(packageName: packageName)),
          ])
          ..body.add(Code(_body(spec))),
      ),
    );
  }

  String _body(PresentationTestSpec spec) => _template
      .replaceAll('{{GROUP}}', _stringLiteral(spec.groupName))
      .replaceAll('{{SCREEN}}', _stringLiteral(spec.screenPath))
      .replaceAll('{{REGISTRY}}', _registryClass(spec.registryClass))
      .replaceAll('{{TEXT_SCALE}}', '${spec.largeTextScale}')
      .replaceAll('{{FRAME_BUDGET}}', '${spec.frameBudget}')
      .replaceAll('{{GOLDEN}}', _stringLiteral(spec.goldenPath));

  /// A Dart identifier: the template splices it as a type name and reads
  /// `.schemaVersion` / `.codecs` off it, so anything else emits a test that
  /// cannot compile with no actionable error.
  static final RegExp _identifier = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

  /// [value] when it is a Dart identifier, or an [ArgumentError].
  static String _registryClass(String value) {
    if (!_identifier.hasMatch(value)) {
      throw ArgumentError.value(
        value,
        'registryClass',
        'is not a Dart identifier; the emitted test uses it as a type name',
      );
    }
    return value;
  }

  /// [value] escaped for a single-quoted Dart string literal.
  static String _stringLiteral(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\r', r'\r')
      .replaceAll('\n', r'\n');

  static const String _template = r'''
/// A controller that records every dispatched intent and never mutates state.
final class _RecordingController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _RecordingController() : _state = ZfaSignal<Object>(Object(), Object());

  final List<ZorphyIntentBase> dispatched = <ZorphyIntentBase>[];
  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    return Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

/// A minimal patch carrying a wire map, so the socket transport is exercised
/// through its real contract without an app entity.
final class _MapPatch implements ZorphyPatch<Object> {
  _MapPatch(this.changes);

  final Map<String, Object?> changes;

  @override
  bool get isEmpty => changes.isEmpty;

  @override
  bool get isNotEmpty => changes.isNotEmpty;

  @override
  Object apply(Object target) => target;

  @override
  ZorphyPatch<Object> compose(ZorphyPatch<Object> next) => next is _MapPatch
      ? _MapPatch(<String, Object?>{...changes, ...next.changes})
      : this;

  @override
  ZorphyPatch<Object> invert(Object before) =>
      _MapPatch(const <String, Object?>{});

  @override
  Map<String, Object?> toWire() => changes;

  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

ZorphyPatch<Object> _decodePatch(Map<String, Object?> wire) => _MapPatch(wire);

/// Resolves a package-relative path from wherever the test runner started:
/// the checkout root is the first ancestor that holds the file.
String _resolvePath(String relative) {
  var dir = Directory.current.absolute;
  while (true) {
    final candidate = File('${dir.path}/$relative');
    if (candidate.existsSync()) return candidate.path;
    final parent = dir.parent;
    if (parent.path == dir.path) return relative;
    dir = parent;
  }
}

/// Every committed contractId, in document order, duplicates preserved.
List<String> _contractIds(Object? node, [List<String>? into]) {
  final ids = into ?? <String>[];
  if (node is Map<Object?, Object?>) {
    final contractId = node['contractId'];
    if (node['nodeType'] is String && contractId is String) ids.add(contractId);
    for (final value in node.values) {
      if (value is List<Object?>) {
        for (final item in value) {
          _contractIds(item, ids);
        }
      } else {
        _contractIds(value, ids);
      }
    }
  } else if (node is List<Object?>) {
    for (final item in node) {
      _contractIds(item, ids);
    }
  }
  return ids;
}

/// Every committed text node's contractId mapped to its text.
Map<String, String> _textByContractId(
  Object? node, [
  Map<String, String>? into,
]) {
  final texts = into ?? <String, String>{};
  if (node is Map<Object?, Object?>) {
    final contractId = node['contractId'];
    final text = node['text'];
    if (node['nodeType'] == 'zfa_text_node' &&
        contractId is String &&
        text is String) {
      texts[contractId] = text;
    }
    for (final value in node.values) {
      if (value is List<Object?>) {
        for (final item in value) {
          _textByContractId(item, texts);
        }
      } else {
        _textByContractId(value, texts);
      }
    }
  } else if (node is List<Object?>) {
    for (final item in node) {
      _textByContractId(item, texts);
    }
  }
  return texts;
}

/// Every node of [node]'s subtree, slots included.
Iterable<UiNode> _nodes(UiNode node) sync* {
  yield node;
  if (node is LayoutUiNode) {
    for (final child in node.children) {
      yield* _nodes(child);
    }
    final slots = <UiNode?>[
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.appBar,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.body,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.bottomBar,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.drawer,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.rail,
        _ => null,
      },
    ];
    for (final slot in slots) {
      if (slot != null && !node.children.contains(slot)) yield* _nodes(slot);
    }
  }
}

/// A deterministic, phone-width but tall view so the whole workspace lays out.
void _sizeView(WidgetTester tester) {
  tester.view.physicalSize = const Size(480, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpWorkspace(
  WidgetTester tester,
  UiScreenDocument screen, {
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
}) async {
  await tester.pumpUiScreen(
    screen,
    controller: _RecordingController(),
    store: ZfaStore(registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[])),
    textDirection: textDirection,
    mediaQuery: MediaQueryData(textScaler: TextScaler.linear(textScale)),
  );
  await tester.pump();
}

Future<void> _pumpWire(
  WidgetTester tester,
  Map<String, Object?> payload,
) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(),
        child: ShadTheme(
          data: ShadThemeData(),
          child: Overlay(
            initialEntries: <OverlayEntry>[
              OverlayEntry(
                builder: (context) => UiScreenRenderer.fromWire(
                  payload,
                  controller: _RecordingController(),
                  store: ZfaStore(
                    registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  final screenPath = _resolvePath('{{SCREEN}}');
  late Map<String, Object?> wire;
  late UiScreenDocument screen;

  UiScreenDocument parse(Map<String, Object?> payload) =>
      switch (const UiScreenBoundaryParser().parse(payload)) {
        BoundaryOk<UiScreenDocument>(:final value) => value,
        BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
          'document rejected: '
          '${violations.map((violation) => violation.path).join(', ')}',
        ),
      };

  setUpAll(() {
    wire =
        jsonDecode(File(screenPath).readAsStringSync()) as Map<String, Object?>;
    screen = parse(wire);
  });

  group('{{GROUP}}', () {
    test('the committed document is a v8 UiScreenDocument', () {
      expect(screen.schemaVersion, {{REGISTRY}}.schemaVersion);
      expect(screen.screenId, {{REGISTRY}}.screenId);
    });

    test('contract ids are unique, deterministic and registry-covered', () {
      final committed = _contractIds(wire['root']);
      expect(committed, isNotEmpty);
      expect(
        committed.toSet(),
        hasLength(committed.length),
        reason: 'a contractId is duplicated in the document',
      );
      expect({{REGISTRY}}.codecs.keys.toSet(), equals(committed.toSet()));

      final reparsed = parse(
        jsonDecode(jsonEncode(wire)) as Map<String, Object?>,
      );
      final parsed = _nodes(reparsed.root)
          .map((node) => node.contractId)
          .toList();
      expect(parsed.toSet(), equals(committed.toSet()));
      expect(
        _nodes(parse(wire).root).map((node) => node.contractId).toList(),
        equals(parsed),
        reason: 'two parses of the same document disagree',
      );
    });

    testWidgets('every contract id renders through the real renderer', (
      tester,
    ) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen);
      for (final contractId in {{REGISTRY}}.codecs.keys) {
        expect(
          find.byContractId(contractId),
          findsOneWidget,
          reason: 'contract id "$contractId" is not rendered',
        );
      }
      tester.expectContractVisible(screen.root.contractId);
    });

    testWidgets('every text node exposes its text to the screen reader', (
      tester,
    ) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen);
      final texts = _textByContractId(wire['root']);
      expect(texts, isNotEmpty);
      for (final entry in texts.entries) {
        final rendered = find.descendant(
          of: find.byContractId(entry.key),
          matching: find.text(entry.value),
        );
        expect(
          rendered,
          findsWidgets,
          reason: '${entry.key} does not render "${entry.value}"',
        );
        final semantics = tester.getSemantics(rendered.first);
        expect(
          semantics.label,
          contains(entry.value),
          reason: '${entry.key} does not expose "${entry.value}"',
        );
      }
    });

    testWidgets('renders right-to-left without overflow', (tester) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen, textDirection: TextDirection.rtl);
      expect(tester.takeException(), isNull);
      for (final contractId in {{REGISTRY}}.codecs.keys) {
        expect(find.byContractId(contractId), findsOneWidget);
      }
      tester.expectContractVisible(screen.root.contractId);
    });

    testWidgets('renders at {{TEXT_SCALE}}x text scale without overflow', (
      tester,
    ) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen, textScale: {{TEXT_SCALE}});
      expect(tester.takeException(), isNull);
      for (final contractId in {{REGISTRY}}.codecs.keys) {
        expect(find.byContractId(contractId), findsOneWidget);
      }
      tester.expectContractVisible(screen.root.contractId);
    });

    testWidgets('the first layout settles within {{FRAME_BUDGET}} frames', (
      tester,
    ) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen);
      final frames = await tester.pumpAndSettle();
      expect(
        frames,
        lessThanOrEqualTo({{FRAME_BUDGET}}),
        reason: 'the workspace kept scheduling frames: $frames',
      );
    });

    testWidgets('a settled frame rebuilds no widgets', (tester) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen);
      final rebuilt = <Element>[];
      debugOnRebuildDirtyWidget = (element, builtOnce) => rebuilt.add(element);
      try {
        await tester.pump();
      } finally {
        // A global debug hook: a pump that throws must not leak it into every
        // later test in this file.
        debugOnRebuildDirtyWidget = null;
      }
      expect(rebuilt, isEmpty);
    });

    testWidgets('the rendered surface matches its golden', (tester) async {
      _sizeView(tester);
      await _pumpWorkspace(tester, screen);
      final layer = tester.binding.renderViews.first.debugLayer;
      if (layer is! OffsetLayer) {
        throw TestFailure(
          'the root layer is ${layer.runtimeType}, not an OffsetLayer',
        );
      }
      final viewport = tester.view.physicalSize;
      final image = await tester.runAsync(
        () => layer.toImage(Offset.zero & viewport, pixelRatio: 1),
      );
      expect(image, isNotNull);
      final bytes = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.png),
      );
      expect(bytes, isNotNull);
      final rendered = bytes!.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
      final golden = File('{{GOLDEN}}');
      if (!golden.existsSync()) {
        if (Platform.environment['UPDATE_GOLDENS'] != '1') {
          fail(
            'missing golden ${golden.path}; '
            'run with UPDATE_GOLDENS=1 to record it',
          );
        }
        golden.parent.createSync(recursive: true);
        golden.writeAsBytesSync(rendered);
        return;
      }
      expect(
        rendered,
        equals(golden.readAsBytesSync()),
        reason:
            'golden drifted: delete ${golden.path} and re-record it with '
            'UPDATE_GOLDENS=1',
      );
    });

    testWidgets('an invalid document renders the boundary error and recovers', (
      tester,
    ) async {
      _sizeView(tester);
      final broken = <String, Object?>{
        ...wire,
        'root': <String, Object?>{'nodeType': 'not_a_registered_node'},
      };
      await _pumpWire(tester, broken);
      expect(find.byType(UiBoundaryErrorCard), findsOneWidget);
      // Overlay keeps its entries when its element is reused, so tear the
      // error tree down before mounting the recovered one.
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpWorkspace(tester, screen);
      expect(find.byType(UiBoundaryErrorCard), findsNothing);
    });

    test('token bursts drive token-burst evidence', () {}, skip: 'host check: '
        'the generator cannot infer the host app entity descriptors or bound '
        'signals; register the workspace store and its streaming signal');

    test('approvals dispatch approve and reject intents', () {}, skip:
        'host check: the generator cannot infer the host app intent codecs; '
        'register them on the UiActionDispatcher');

    test('browser slots render registered native widgets', () {}, skip:
        'host check: the generator cannot infer the host app slot widgets; '
        'register them on the ZfaWidgetRegistry');

    test('localized strings render from localized fixtures', () {}, skip:
        'host check: no localized screen fixtures were provided in the step '
        'spec');

    test('keyboard traversal reaches every interactive node', () {}, skip:
        'host check: the generator cannot infer the host app focus policy');

    test('cost and tool timelines stay readable', () {}, skip: 'host check: '
        'the generator cannot infer the host app timeline bindings');
  });

  group('multi-client synchronization', () {
    test('two socket clients stay synchronized across a reconnect', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final connections = StreamIterator<Socket>(server);
      addTearDown(server.close);
      addTearDown(connections.cancel);

      Future<(SocketZfaLink<Object>, SocketZfaLink<Object>)> pair() async {
        final client = await Socket.connect(
          InternetAddress.loopbackIPv4,
          server.port,
        );
        expect(await connections.moveNext(), isTrue);
        return (
          SocketZfaLink<Object>(
            socket: connections.current,
            decoder: _decodePatch,
          ),
          SocketZfaLink<Object>(socket: client, decoder: _decodePatch),
        );
      }

      final (origin, replica) = await pair();
      addTearDown(origin.close);
      addTearDown(replica.close);
      final received = replica.patches.first;
      await origin.send(_MapPatch(<String, Object?>{'frame': 1}));
      expect((await received).toWire(), <String, Object?>{'frame': 1});

      await replica.close();
      await origin.close();

      final (reconnectedOrigin, reconnectedReplica) = await pair();
      addTearDown(reconnectedOrigin.close);
      addTearDown(reconnectedReplica.close);
      final receivedAgain = reconnectedReplica.patches.first;
      await reconnectedOrigin.send(_MapPatch(<String, Object?>{'frame': 2}));
      expect((await receivedAgain).toWire(), <String, Object?>{'frame': 2});
    });

    test('a second client is authenticated before it receives patches', () {},
        skip: 'host check: SocketZfaLink carries patches only; the host owns '
            'socket authentication');

    test('a second client respects the session lock', () {}, skip:
        'host check: SocketZfaLink carries patches only; the host owns '
        'session-lock policy');

    test('synchronized rendering applies the replica patch', () {}, skip:
        'host check: the generator cannot infer the host app store binding '
        'the replica patch applies to');
  });
}
''';
}
