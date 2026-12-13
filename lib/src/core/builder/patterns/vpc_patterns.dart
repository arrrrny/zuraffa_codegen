/// The presentation-tier descriptors every v8 emitter shares.
///
/// `StatePlugin`, `ControllerPlugin`, `PresenterPlugin`, `ViewPlugin` and
/// `RoutePlugin` all emit from one [VpcFeature] (the entity and the intents
/// that command it) and one [RouteSpec] (a `@ZfaRoute`-annotated view), so the
/// shape a feature is described in lives in exactly one place.
library;

import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../shared/naming.dart';

part 'vpc_patterns.zorphy.dart';

/// One `@ZorphyIntent` command of a feature, and the slice it writes.
class VpcIntent {
  /// The intent's clean type name, e.g. `'LoadProduct'`.
  ///
  /// The emitter appends the `Intent` suffix the Zorphy v3 archetype requires
  /// (`LoadProductIntent`), so callers name the command, not the class.
  final String name;

  /// The `UseCase` class the dispatch loop runs for this intent.
  final String usecase;

  /// The entity type the intent produces, e.g. `'Product'`.
  final String resultType;

  /// The `UiState` slice accessor the dispatch loop writes, e.g.
  /// `'activeSlice'`.
  final String slice;

  /// The package-relative library that declares [usecase], or `null` to derive
  /// it from [VpcFeature.usecaseRoot] and the use-case class name.
  ///
  /// A consumer whose use cases are not one class per file at
  /// `domain/usecases/<snake>.dart` declares the real path here
  /// (zuraffa_codegen#639).
  final String? usecasePath;

  /// Creates an intent descriptor.
  const VpcIntent({
    required this.name,
    required this.usecase,
    required this.resultType,
    required this.slice,
    this.usecasePath,
  });
}

/// One feature's presentation descriptor: its entity, its intents, the state
/// pair and any route it exposes.
class VpcFeature {
  /// The entity's clean type name, e.g. `'Product'`.
  final String entity;

  /// The feature's kebab/lowercase identifier, e.g. `'product'`. Drives file
  /// names and the `<Feature>RouteParams` symbols.
  final String feature;

  /// The commands this feature's controller dispatches.
  final List<VpcIntent> intents;

  /// The entity library this feature describes, relative to the package root.
  ///
  /// Defaults to [defaultEntityPath]; a `zfa make entity --spec '{"path": …}'`
  /// override is passed through here so an emitted import follows the entity
  /// instead of dangling on the default layout.
  final String? entityPath;

  /// The library that declares this feature's `@ZorphyIntent` command classes,
  /// relative to the package root, or `null` when they live in the entity
  /// library.
  ///
  /// A consumer that keeps intents in their own libraries passes this so the
  /// controller and presenter import them from where they are declared
  /// (zuraffa_codegen#643).
  final String? intentsPath;

  /// The package-relative root every VPC artifact is written under.
  ///
  /// Defaults to [defaultOutputRoot] (`lib/src/features`), the v8 feature
  /// layout. A consumer whose presentation tier lives elsewhere passes its own
  /// root (`lib/src/presentation`) and the state pair, controller, presenter
  /// and view all move with it (zuraffa_codegen#637).
  final String? outputRoot;

  /// The package-relative directory holding this feature's use-case libraries.
  ///
  /// Defaults to [defaultUsecaseRoot]; an intent without its own
  /// [VpcIntent.usecasePath] imports
  /// `<usecaseRoot>/<snake_case(usecase)>.dart` (zuraffa_codegen#639).
  final String? usecaseRoot;

  /// Creates a feature descriptor.
  const VpcFeature({
    required this.entity,
    required this.feature,
    this.intents = const [],
    this.entityPath,
    this.intentsPath,
    this.outputRoot,
    this.usecaseRoot,
  });

  /// The default package-relative root of the VPC artifacts.
  static const defaultOutputRoot = 'lib/src/features';

  /// The default package-relative root of the use-case libraries.
  static const defaultUsecaseRoot = 'lib/src/domain/usecases';

  /// The colocated directory every VPC artifact of this feature is written to.
  String get directory => '${outputRoot ?? defaultOutputRoot}/$feature';

  /// The default entity library location for [entity].
  static String defaultEntityPath(String entity) =>
      'lib/src/domain/entities/${snakeCase(entity)}/${snakeCase(entity)}.dart';

  /// The entity library as an import relative to [directory].
  String get entityImport => p.posix.relative(
    entityPath ?? defaultEntityPath(entity),
    from: directory,
  );

  /// The library declaring this feature's intent commands as an import
  /// relative to [directory].
  ///
  /// [intentsPath] wins; without it the intents are assumed to live in the
  /// entity library, the layout a `zfa make entity` produces by default.
  String get intentsImport => p.posix.relative(
    intentsPath ?? entityPath ?? defaultEntityPath(entity),
    from: directory,
  );

  /// The use-case library for [intent] as an import relative to [directory].
  ///
  /// An intent that declares [VpcIntent.usecasePath] wins; otherwise the path
  /// is `<usecaseRoot>/<snake_case(usecase)>.dart`, resolving to
  /// [defaultUsecaseRoot] when the feature declares no root.
  String usecaseImport(VpcIntent intent) => p.posix.relative(
    intent.usecasePath ??
        '${usecaseRoot ?? defaultUsecaseRoot}/'
            '${snakeCase(intent.usecase)}.dart',
    from: directory,
  );

  /// The normalized domain-state class name (`ProductDomainState`).
  String get domainStateClass => '${entity}DomainState';

  /// The patch-draft UI-state class name (`ProductUiState`).
  String get uiStateClass => '${entity}UiState';

  /// The controller class name (`ProductController`).
  String get controllerClass => '${entity}Controller';

  /// Every distinct slice this feature's UI state exposes, in first-declared
  /// order: one per intent, deduplicated by name (two intents may settle the
  /// same slice). The `submit` slice the form draft commits through is declared
  /// on the UI state but not derived here, so it is not part of this list.
  List<({String name, String type})> get slices {
    final seen = <String>{};
    return [
      for (final intent in intents)
        if (seen.add(intent.slice))
          (name: intent.slice, type: intent.resultType),
    ];
  }
}

/// One `@ZfaRoute`-annotated view and the parameters it carries.
@ZorphyValue()
class $RouteSpec {
  /// The view's clean type name, e.g. `'ProductDetailView'`.
  final String className;

  /// The URL path pattern, e.g. `'/products/:id'`.
  final String path;

  /// Path parameter name → Dart type, e.g. `{'id': 'String'}`.
  final Map<String, String> pathParameters;

  /// Query parameter name → Dart type, e.g. `{'tab': 'int'}`.
  final Map<String, String> queryParameters;

  /// Guard classes checked before the route activates.
  ///
  /// A guard is referenced by class name in the emitted library, so each one
  /// needs an import: [guardImports] maps the class to its library URI, and a
  /// guard without an entry cannot resolve when the emitted file is analyzed
  /// on its own.
  final List<String> guards;

  /// Guard class name → library URI, imported beside the route definition.
  final Map<String, String> guardImports;

  /// The `@ZorphyValue` route-args schema class name this route binds, e.g.
  /// `'ProductDetailViewArgs'`. Defaults to `<View>Args` when omitted.
  final String? argsSchema;

  /// Nested tab routes this route hosts as a stateful shell (ZCG-006). A
  /// non-empty list makes this route a tab shell; the children keep their
  /// state alive across tab switches.
  final List<$RouteSpec> tabs;

  /// Creates a route descriptor.
  const $RouteSpec({
    required this.className,
    required this.path,
    this.pathParameters = const {},
    this.queryParameters = const {},
    this.guards = const [],
    this.guardImports = const {},
    this.argsSchema,
    this.tabs = const [],
  });
}

/// The derived names and predicates a [RouteSpec] carries.
extension RouteSpecNames on RouteSpec {
  /// The `<View>RouteParams` class name this route emits.
  String get paramsClass => '${className}RouteParams';

  /// The bound `@ZorphyValue` route-args schema class name.
  String get argsSchemaClass => argsSchema ?? '${className}Args';

  /// Whether the route carries any typed parameter.
  bool get hasParameters =>
      pathParameters.isNotEmpty || queryParameters.isNotEmpty;

  /// Whether this route hosts nested tabs as a stateful shell.
  bool get isTabShell => tabs.isNotEmpty;

  /// The `<View>TabShell` class name this route emits when it is a tab shell.
  String get tabShellClass => '${className}TabShell';
}

/// The whole application's route table.
@ZorphyValue()
class $RouterSpec {
  /// The emitted router factory's function name.
  final String functionName;

  /// Every route the router registers.
  final List<RouteSpec> routes;

  /// The fallback route class a bad deep-link redirects to on a
  /// `BoundaryViolationFailure` (ZCG-006). Defaults to `'NotFoundRoute'`.
  final String notFoundRoute;

  /// Creates a router descriptor.
  const $RouterSpec({
    required this.functionName,
    this.routes = const [],
    this.notFoundRoute = 'NotFoundRoute',
  });
}
