/// The per-bridge Flutter widget emitters for the `zuraffa_flutter` Layer 3
/// package (issue #489).
///
/// [flutterBridgeLibrary] turns one [WidgetBridgeDescriptor] into a real
/// contract over the kernel's public API instead of the identical pass-through
/// every bridge used to emit:
///
/// - `ZfaSignalBuilder` subscribes to a `ZfaSignal` / `ZfaComputed` through a
///   `ZfaEffect`, rebuilds only its subtree, releases the effect on unmount and
///   exposes a `ZfaSignalLeakDetector` for the verification harness.
/// - `ControlledWidget` owns and disposes a `ZfaController`, scopes it through
///   an `InheritedWidget` (`ControlledWidget.of<C>(context)`), rebuilds on its
///   selector state and dispatches intents.
/// - `CleanView` renders the four `AsyncSlice` slots (loading / empty / ready /
///   error) and scopes a `ZfaContext` for the subtree.
/// - `ZuraffaAppRunner` awaits `ZuraffaBootstrap.run`, renders boot / loading /
///   error from its `Result`, and mounts the `ZfaContainer` scope plus the
///   router seam.
/// - `FlutterUncaughtErrorBridge` routes `FlutterError.onError` and
///   `PlatformDispatcher.instance.onError` into `AppFailure`, restoring both
///   handlers on teardown.
/// - `ZfaScope<T>` is the minimal typed `InheritedWidget` scope, with no
///   third-party state-management or dependency-injection package behind it.
///
/// Every emitted constructor takes `super.key`. Emission is 100%
/// `package:code_builder` (no `StringBuffer`), matching the rest of the
/// generator.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

part 'flutter_bridge_resilience.dart';
part 'flutter_bridge_runtime.dart';
part 'flutter_bridge_controlled_widgets.dart';
part 'flutter_bridge_widgets.dart';
part 'flutter_bridge_screens.dart';
part 'flutter_bridge_platform.dart';
part 'flutter_bridge_platform_windows.dart';
part 'flutter_bridge_data.dart';
part 'flutter_bridge_reactions.dart';
part 'flutter_bridge_forms.dart';
part 'flutter_bridge_test_emitters.dart';
part 'flutter_bridge_test_suites.dart';
part 'flutter_bridge_test_suites_tail.dart';
part 'flutter_bridge_shortcuts.dart';

/// The Flutter widgets runtime every bridge is built on.
const String _flutterWidgets = 'package:flutter/widgets.dart';

/// The `dart:ui` types the uncaught-error bridge names.
const String _dartUi = 'dart:ui';

/// The `dart:async` types the stream/subscription bridges name.
const String _dartAsync = 'dart:async';

/// Builds the bridge library for [bridge].
///
/// An unknown bridge name falls back to a keyed pass-through: a manifest may
/// declare a widget this generator does not know yet, and a widget that renders
/// its builder is still more useful than a build failure.
Library flutterBridgeLibrary(WidgetBridgeDescriptor bridge) =>
    switch (bridge.widgetClass) {
      'ZfaSignalBuilder' => _signalBuilder(),
      'ControlledWidget' => _controlledWidget(),
      'CleanView' => _cleanView(),
      'ZuraffaAppRunner' => _appRunner(),
      'FlutterUncaughtErrorBridge' => _uncaughtErrorBridge(),
      'ZfaScope' => _zfaScope(),
      'ZfaAppLifecycleBridge' => _appLifecycleBridge(),
      'ZfaStoreQueryBuilder' => _storeQueryBuilder(),
      'ZfaTaskProgressBuilder' => _taskProgressBuilder(),
      'ZfaSyncStatusBuilder' => _syncStatusBuilder(),
      'ZfaReactionListener' => _reactionListener(),
      'ZfaFormField' => _formField(),
      'ZfaPlatformMenuBar' => _platformMenuBar(),
      'ZfaIntentShortcuts' => _intentShortcuts(),
      'ZfaWindowScope' => _windowScope(),
      'ZfaMarketScope' => _marketScope(),
      'ZfaConnectivityBanner' => _connectivityBanner(),
      'ZfaFeatureFlagBuilder' => _featureFlagBuilder(),
      'ZfaAppVersionGate' => _appVersionGate(),
      'ZfaFlightRecorderTrigger' => _flightRecorderTrigger(),
      'ZfaComputeBuilder' => _computeBuilder(),
      _ => _passThrough(bridge),
    };

/// A keyed pass-through for a bridge name this generator does not know.
Library _passThrough(WidgetBridgeDescriptor bridge) {
  final widget = bridge.widgetClass;
  return _library(
    [_flutterImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        docs: ['/// `$widget` bridge widget (Layer 3).'],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([_key(), _namedToThis('builder')]);
          }),
        ],
        fields: [_field('builder', _flutter('WidgetBuilder'))],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return builder(context);'),
          ),
        ],
      ),
    ],
  );
}

/// The `package:flutter/widgets.dart` import directive.
final Directive _flutterImport = Directive.import(_flutterWidgets);

/// The `package:flutter/foundation.dart` import for the release guard.
///
/// `kReleaseMode` is a compile-time constant, so the guarded branch (and
/// everything it references) is eliminated from a release build.
final Directive _foundationImport = Directive.import(
  'package:flutter/foundation.dart',
  show: ['kReleaseMode'],
);

/// The scheduler types a bridge names when it must defer a rebuild out of the
/// build phase (`setState` during `persistentCallbacks` throws).
final Directive _flutterSchedulerImport = Directive.import(
  'package:flutter/scheduler.dart',
  show: ['SchedulerBinding', 'SchedulerPhase'],
);

/// The `dart:ui` import directive (the uncaught-error bridge names
/// `PlatformDispatcher`).
final Directive _dartUiImport = Directive.import(
  _dartUi,
  show: ['PlatformDispatcher'],
);

/// The `package:zuraffa_core/zuraffa_core.dart` import directive.
final Directive _zuraffaImport = Directive.import(SpecUrls.zuraffaCore);

/// The `dart:async` import directive (subscriptions, timers, `unawaited`).
final Directive _dartAsyncImport = Directive.import(_dartAsync);

/// The `dart:ui` import directive for the desktop exit response.
final Directive _appExitImport = Directive.import(
  _dartUi,
  show: ['AppExitResponse'],
);

/// The sibling `ControlledWidget` bridge library.
///
/// `ZfaIntentShortcuts` dispatches through the controller the nearest
/// `ControlledWidget` scopes, and each bridge is emitted as its own library
/// under `lib/src/bridges/`, so the reference needs this relative import.
final Directive _controlledWidgetImport = Directive.import(
  'controlled_widget.dart',
);

/// The sibling `CleanView` bridge library.
///
/// `ControlledWidget.dispatch` defaults its context to `CleanView.of`, and
/// each bridge is emitted as its own library under `lib/src/bridges/`, so the
/// reference needs this relative import to resolve.
final Directive _cleanViewImport = Directive.import('clean_view.dart');

/// The generic bound every controller-scoped bridge shares.
Reference _controllerBound() => _zfa('ZfaController', [
  refer('Object'),
  _zfa('ZorphyIntentBase'),
  refer('Object'),
]);

/// A Layer 3 reference (`package:zuraffa_core/zuraffa_core.dart`).
Reference _zfa(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..url = SpecUrls.zuraffaCore
        ..types.addAll(types),
    );

/// A Flutter reference (resolved by the explicit widgets import).
Reference _flutter(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// [inner] marked nullable, whichever spec kind it is.
Reference _nullable(Reference inner) {
  if (inner is TypeReference) {
    return inner.rebuild((t) => t.isNullable = true);
  }
  if (inner is FunctionType) {
    return inner.rebuild((f) => f.isNullable = true);
  }
  // `refer(...)` builds the base [Reference], which carries no nullability
  // flag of its own: widen it to a [TypeReference] so `T?` is expressible.
  return TypeReference(
    (t) => t
      ..symbol = inner.symbol
      ..url = inner.url
      ..isNullable = true,
  );
}

/// A plain reference (a local type or a `dart:core` type).
Reference _type(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// A function type returning [returns] and taking [parameters].
Reference _function(Reference returns, List<Reference> parameters) =>
    FunctionType((f) {
      f.returnType = returns;
      f.requiredParameters.addAll(parameters);
    });

/// A class type parameter with an optional [bound].
Reference _typeParam(String name, {Reference? bound}) => TypeReference(
  (t) => t
    ..symbol = name
    ..bound = bound,
);

/// A `super.key` parameter.
Parameter _key() => Parameter(
  (p) => p
    ..name = 'key'
    ..named = true
    ..toSuper = true,
);

/// A required named parameter [name] of [type].
Parameter _named(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type
    ..named = true
    ..required = true,
);

/// A named parameter [name] forwarded to the field of the same name.
Parameter _namedToThis(String name, {bool required = true}) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..required = required
    ..toThis = true,
);

/// A named parameter [name] with an inline default [value], forwarded to the
/// field of the same name.
///
/// An initializing formal takes its type from the field it initializes, so the
/// parameter carries no annotation: writing one emits
/// `Duration this.interval = …`, which `dart analyze` reports as
/// `type_init_formals` in generated output.
Parameter _namedDefault(String name, Code value) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..toThis = true
    ..defaultTo = value,
);

/// A required named parameter [name] forwarded to `super`.
Parameter _superNamed(String name) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..required = true
    ..toSuper = true,
);

/// A required positional parameter.
Parameter _param(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type,
);

/// An optional named parameter.
Parameter _namedParam(String name, Reference type, {bool required = false}) =>
    Parameter(
      (p) => p
        ..name = name
        ..type = type
        ..named = true
        ..required = required,
    );

/// A field named [name] of [type].
Field _field(
  String name,
  Reference type, {
  Code? assignment,
  bool finalField = true,
  bool static = false,
}) => Field((f) {
  f.name = name;
  f.type = type;
  if (finalField) f.modifier = FieldModifier.final$;
  if (static) f.static = true;
  if (assignment != null) f.assignment = assignment;
});

/// A getter named [name] returning [returns], with [body]. When [override] is
/// set the getter is annotated `@override` (for reimplementations of a base
/// member that the analyzer requires to be annotated).
Method _getter(
  String name,
  Reference returns,
  Code body, {
  bool override = false,
}) => Method((m) {
  m.name = name;
  m.type = MethodType.getter;
  m.returns = returns;
  m.body = body;
  if (override) m.annotations.add(refer('override'));
});

/// A method named [name].
Method _method(
  String name, {
  Reference? returns,
  List<Reference> types = const [],
  List<Parameter> required = const [],
  List<Parameter> named = const [],
  Code? body,
  bool static = false,
  bool override = false,
  bool async = false,
  List<String> docs = const [],
}) => Method((m) {
  m.name = name;
  if (returns != null) m.returns = returns;
  m.types.addAll(types);
  m.requiredParameters.addAll(required);
  m.optionalParameters.addAll(named);
  if (body != null) m.body = body;
  if (async) m.modifier = MethodModifier.async;
  m.static = static;
  if (override) m.annotations.add(refer('override'));
  m.docs.addAll(docs);
});

/// A class named [name].
Class _class(
  String name, {
  Reference? extend,
  ClassModifier? modifier,
  bool abstract = false,
  List<Reference> types = const [],
  List<Constructor> constructors = const [],
  List<Field> fields = const [],
  List<Method> methods = const [],
  List<String> docs = const [],
}) => Class((b) {
  b.name = name;
  if (extend != null) b.extend = extend;
  if (modifier != null) b.modifier = modifier;
  b.abstract = abstract;
  b.types.addAll(types);
  b.constructors.addAll(constructors);
  b.fields.addAll(fields);
  b.methods.addAll(methods);
  b.docs.addAll(docs);
});

/// A library with [directives] and [body].
Library _library(List<Directive> directives, List<Spec> body) => Library((b) {
  b.directives.addAll(directives);
  b.body.addAll(body);
});

/// The shared `_rebuild` both reactive bridges emit: a write that lands while
/// the tree is building must defer one frame instead of calling setState
/// synchronously, which the framework rejects during build.
Method _rebuild(String whenBuilding) => _method(
  '_rebuild',
  returns: refer('void'),
  body: Code('''
if (SchedulerBinding.instance.schedulerPhase ==
    SchedulerPhase.persistentCallbacks) {
  // $whenBuilding
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      setState(() {});
    }
  });
  return;
}
setState(() {});
'''),
);
