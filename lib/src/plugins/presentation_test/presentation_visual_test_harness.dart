/// The support half of the visual verification suite emitted by
/// [PresentationVisualTestEmitter]: the recording controller, the map patch,
/// the path and contract-id helpers and the widget pumps every scenario uses.
///
/// Split in two so a suite that needs only part of it stays lint-clean: the
/// matrix suite renders documents and reads their text
/// ([visualTestHarnessCore]), while the visual suite also drives the socket
/// transport and walks nodes ([visualTestHarnessExtras]). Splicing the whole
/// thing into the matrix left four declarations unreferenced, which is
/// `unused_element` under the consumer lint set (issue #794).
library;

/// The declarations both emitted suites use.
const String visualTestHarnessCore = r'''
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

/// Finds the single rendered node marked with [contractId].
///
/// The emitted suite carries its own finder so it does not depend on the
/// flutter_test-coupled harness that `zuraffa_ui_testing` 8.0.0-dev.70 moved
/// out of its public library.
Finder _byContractId(String contractId) => find.byWidgetPredicate(
  (widget) => widget is ZfaContractMarker && widget.contractId == contractId,
  description: 'contract id "$contractId"',
);

/// Pumps [screen] through the real v8 renderer inside the ambient widgets a
/// widget test needs: direction, media query, theme scope and overlay.
Future<void> _pumpUiScreen(
  WidgetTester tester,
  UiScreenDocument screen, {
  required ZfaController<Object, ZorphyIntentBase, Object> controller,
  required ZfaStore store,
  TextDirection textDirection = TextDirection.ltr,
  MediaQueryData? mediaQuery,
}) {
  // Inherit the ambient view instead of defaulting to Size.zero, which would
  // shadow tester.view (#2157), and carry the brightness into the theme so a
  // dark cell renders dark instead of light.
  final effective = mediaQuery ?? MediaQueryData.fromView(tester.view);
  final themeData = ShadThemeData(
    brightness: effective.platformBrightness,
  );
  return tester.pumpWidget(
    Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: effective,
        child: ShadTheme(
          data: themeData,
          child: ZfaThemeScope(
            tokens: ZfaThemeTokens.fromThemeData(themeData),
            child: Overlay(
              initialEntries: <OverlayEntry>[
                OverlayEntry(
                  builder: (context) => UiScreenRenderer.fromDocument(
                    screen,
                    controller: controller,
                    store: store,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A deterministic view so the whole workspace lays out.
///
/// [size] defaults to phone-width but tall; the matrix harness passes each
/// viewport's real logical size.
void _sizeView(WidgetTester tester, [Size size = const Size(480, 4000)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpWorkspace(
  WidgetTester tester,
  UiScreenDocument screen, {
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
}) async {
  await _pumpUiScreen(
    tester,
    screen,
    controller: _RecordingController(),
    store: ZfaStore(registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[])),
    textDirection: textDirection,
    mediaQuery: MediaQueryData.fromView(tester.view).copyWith(
      textScaler: TextScaler.linear(textScale),
      platformBrightness: brightness,
      disableAnimations: disableAnimations,
    ),
  );
  await tester.pump();
}
''';

/// The declarations only the visual (socket and golden) suite uses.
const String visualTestHarnessExtras = r'''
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

/// The single element [contractId]'s marker resolves, or a [TestFailure]
/// naming the id and how many widgets matched.
Element _singleContractMarker(String contractId) {
  final elements = _byContractId(contractId).evaluate();
  if (elements.length != 1) {
    throw TestFailure(
      'contract id "$contractId" resolved to ${elements.length} widgets; '
      'expected exactly one',
    );
  }
  return elements.single;
}

/// Asserts that the node marked with [contractId] is rendered and visible,
/// and records the `verify.v1` receipt `zfa verify` scans for.
void _expectContractVisible(String contractId) {
  void emit(String status, [String? detail]) {
    print(
      'ZFA_VERIFY_V1: ${jsonEncode(<String, Object?>{
        'schema': 'verify.v1',
        'kind': 'ui_contract',
        'contractId': contractId,
        'role': 'expectVisible',
        'status': status,
        'detail': ?detail,
      })}',
    );
  }

  final marker = _byContractId(contractId);
  try {
    expect(
      marker,
      findsOneWidget,
      reason: 'contract id "$contractId" is not rendered',
    );
    final renderObject = _singleContractMarker(contractId).renderObject;
    expect(
      renderObject,
      isA<RenderBox>(),
      reason: 'contract id "$contractId" has no render box',
    );
    final box = renderObject! as RenderBox;
    expect(
      box.hasSize && !box.size.isEmpty,
      isTrue,
      reason: 'contract id "$contractId" is rendered but has no size',
    );
    emit('passed');
  } on Object catch (error, stackTrace) {
    emit('failed', error.toString());
    Error.throwWithStackTrace(error, stackTrace);
  }
}
''';

/// Both halves in one string: what the visual suite splices.
const String visualTestHarness =
    '$visualTestHarnessCore$visualTestHarnessExtras';
