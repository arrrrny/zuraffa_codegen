// zci-manifest-check: ignore-file — command test — names banned symbols / proof.v2 headers as data
/// The `zuraffa_flutter` testing-entrypoint emitter.
///
/// Emits the facade testing surface of `package:zuraffa_flutter`
/// (zuraffa_codegen#1431):
///
/// - `lib/zuraffa_flutter_testing.dart` — the testing entrypoint barrel,
/// - `lib/src/testing/zfa_e2e_driver.dart` — the backend-agnostic E2E API,
/// - `lib/src/testing/zfa_vm_service_e2e_driver.dart` — the live VM-service
///   backend,
/// - `test/testing/zfa_widget_e2e_driver.dart` — the in-process
///   `flutter_test` backend (issue 2736: emitted under `test/`, outside the
///   published `lib/`, and NOT re-exported by the barrel — a lib/ export
///   would force `flutter_test` into the companion's production dependencies),
/// - `test/testing/zfa_e2e_driver_test.dart` — the generated suite that runs
///   one E2E function against both backends.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and every emitted file carries the `proof.v2`
/// provenance header.
library;

import 'package:code_builder/code_builder.dart';
import 'package:pub_semver/pub_semver.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/version.dart';

part 'zuraffa_flutter_testing_api.dart';
part 'zuraffa_flutter_testing_api_helpers.dart';
part 'zuraffa_flutter_testing_api_channel.dart';
part 'zuraffa_flutter_testing_api_diagnostics.dart';
part 'zuraffa_flutter_testing_api_driver.dart';
part 'zuraffa_flutter_testing_api_ui.dart';
part 'zuraffa_flutter_testing_widget.dart';
part 'zuraffa_flutter_testing_vm.dart';
part 'zuraffa_flutter_testing_vm_helpers.dart';
part 'zuraffa_flutter_testing_xray.dart';
part 'zuraffa_flutter_testing_facet.dart';
part 'zuraffa_flutter_testing_test.dart';
part 'zuraffa_flutter_testing_test_fixtures.dart';

/// Emits the `zuraffa_flutter` testing entrypoint from a [Manifest].
final class ZuraffaFlutterTestingEmitter {
  /// Creates an emitter.
  const ZuraffaFlutterTestingEmitter();

  /// The testing entrypoint barrel.
  static const String barrelPath = 'lib/zuraffa_flutter_testing.dart';

  /// The backend-agnostic E2E API.
  static const String apiPath = 'lib/src/testing/zfa_e2e_driver.dart';

  /// The in-process `flutter_test` backend.
  ///
  /// Issue 2736: this backend imports `package:flutter_test`, so it is emitted
  /// under `test/` (non-published) and is NOT re-exported by the entrypoint
  /// barrel — shipping it in `lib/` and re-exporting it would put a
  /// flutter_test-backed API in the published package and force `flutter_test`
  /// into the companion's production dependencies, which the zuraffa_ci
  /// manifest-check gate rejects and `dart pub publish` rejects if left in
  /// `dev_dependencies`. It is a test-only companion file, not part of the
  /// published `lib/`.
  static const String widgetPath = 'test/testing/zfa_widget_e2e_driver.dart';

  /// The live VM-service backend.
  static const String vmPath = 'lib/src/testing/zfa_vm_service_e2e_driver.dart';

  /// The live widget-tree walker + gesture injector (zuraffa_flutter#110).
  static const String xrayPath = 'lib/src/testing/zfa_flutter_xray_driver.dart';

  /// The durable hydration-facet refresh task (zuraffa_flutter#1709).
  static const String facetPath = 'lib/src/testing/hydrate_facet.dart';

  /// The generated suite.
  static const String testPath = 'test/testing/zfa_e2e_driver_test.dart';

  /// The driver's widget test.
  static const String xrayTestPath =
      'test/testing/zfa_flutter_xray_driver_test.dart';

  /// The facet's test.
  static const String facetTestPath = 'test/testing/hydrate_facet_test.dart';

  /// The companion package name consumers add to their `dev_dependencies`
  /// (issue 2079): the dev-only home of the E2E drivers.
  static const String companionPackageName = 'zuraffa_flutter_testing';

  /// The companion's repository — the companion ships in the facade's
  /// repository, so it declares the same URL (issue #267).
  static const String companionRepositoryUrl =
      'https://github.com/arrrrny/zuraffa_flutter';

  /// Plans the standalone `zuraffa_flutter_testing` companion package:
  /// its pubspec plus the testing entrypoint, the E2E drivers and their
  /// suites, with every package identity repointed from the facade to the
  /// companion so the drivers resolve inside the dev-only package (issue 2079).
  ///
  /// The companion is what lets the facade drop `flutter_test`/`vm_service`
  /// from its runtime `dependencies:` while the drivers stay available — a
  /// consumer adds `zuraffa_flutter_testing` to `dev_dependencies` and imports
  /// `package:zuraffa_flutter_testing/zuraffa_flutter_testing.dart`.
  List<FileOperation> emitCompanionPackage(Manifest manifest) {
    final files = <String, String>{'pubspec.yaml': _companionPubspec(manifest)};
    for (final op in emit(manifest)) {
      files[op.path] = _repointToCompanion(op.content!);
    }
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The companion pubspec: a dev-only package whose `dependencies` carry the
  /// backend the published `lib/` imports (`vm_service` for the live backend)
  /// and whose `dev_dependencies` carry `flutter_test` (the in-process
  /// backend, emitted under `test/` per issue 2736 — not a production
  /// dependency, so the manifest-check gate and pub publish stay happy) plus
  /// the zorphy build for the `zfa_e2e_driver.zorphy.dart` archetype part,
  /// the test-only Material API and lints. No tool-time package is a runtime
  /// dependency.
  String _companionPubspec(Manifest manifest) {
    final coreVersion = manifest.coreVersion;
    final lines = <String>[
      'name: $companionPackageName',
      'description: Dev-only companion to zuraffa_flutter carrying the E2E '
          'drivers (issue 2079).',
      'version: $coreVersion',
      'repository: $companionRepositoryUrl',
      'environment:',
      '  sdk: $emittedSdkConstraint',
      "  flutter: '$emittedFlutterConstraint'",
      'dependencies:',
      '  flutter:',
      '    sdk: flutter',
      '  zuraffa_core: \'>=$coreVersion <${Version.parse(coreVersion).major + 1}.0.0\'',
      '  zorphy_annotation: ${_companionZorphyAnnotationConstraint(manifest)}',
      // The live backend's transport is a regular dependency: the companion's
      // published lib/ imports vm_service (issue 2079).
      '  vm_service: ^15.4.0',
      'dev_dependencies:',
      // Issue 2736: the in-process flutter_test backend is emitted under
      // test/ (not the published lib/), so flutter_test is a DEV dependency,
      // not a production one — the zuraffa_ci manifest-check gate rejects
      // flutter_test in production dependencies and pub publish rejects a
      // lib/ import of a dev dependency.
      '  flutter_test:',
      '    sdk: flutter',
      // Issue #1998: `zfa_e2e_driver.dart` is a ZORPHY archetype (part
      // 'zfa_e2e_driver.zorphy.dart'), so the companion runs the zorphy build
      // for that part. The parts are build output — never emitter-emitted,
      // never hand-written (repo rules 7/12).
      '  build_runner: ^2.16.1',
      '  zorphy: $packageZorphyConstraint',
      // Issue #1940: the generated suites import the current Material API.
      '  material_ui: ^1.14.0',
      '  flutter_lints: ^6.0.0',
    ];
    return '${lines.join('\n')}\n';
  }

  /// The `zorphy_annotation` constraint the companion pubspec pins — the same
  /// intersection policy as the facade (`_zorphyAnnotationConstraint`):
  /// never below the kernel's pin nor the generator's floor.
  String _companionZorphyAnnotationConstraint(Manifest manifest) {
    final declared = VersionConstraint.parse(
      manifest.zorphyAnnotationConstraint,
    );
    final floorConstraint = VersionConstraint.parse(
      packageZorphyAnnotationConstraint,
    );
    final intersection = declared.intersect(floorConstraint);
    if (intersection == floorConstraint) {
      return packageZorphyAnnotationConstraint;
    }
    final selected = intersection == declared || intersection.isEmpty
        ? manifest.zorphyAnnotationConstraint
        : intersection.toString();
    return selected.startsWith('^') ? selected : "'$selected'";
  }

  /// Repoints the package identity in emitted testing content from the facade
  /// (`package:zuraffa_flutter`) to the companion
  /// (`package:zuraffa_flutter_testing`): the barrel imports and the `proof.v2`
  /// provenance headers. The facade-scoped content carries no other
  /// `package:zuraffa_flutter_testing` reference, so this cannot double-append.
  String _repointToCompanion(String content) => content.replaceAll(
    'package:zuraffa_flutter',
    'package:$companionPackageName',
  );

  /// Plans the testing entrypoint files, in sorted path order.
  List<FileOperation> emit(Manifest manifest) {
    final files = <String, String>{
      barrelPath: _testingBarrel(manifest.coreVersion),
      // Issue #1865: the E2E facade is a parent plus part siblings (<=600 LOC
      // each); _apiFiles contributes the parent and every part.
      ..._apiFiles(manifest.coreVersion),
      widgetPath: _widgetFile(manifest.coreVersion),
      vmPath: _vmFile(manifest.coreVersion),
      xrayPath: _xrayFile(manifest.coreVersion),
      facetPath: _facetFile(manifest.coreVersion),
      testPath: _testFile(manifest.coreVersion),
      xrayTestPath: _xrayTestFile(manifest.coreVersion),
      facetTestPath: _facetTestFile(manifest.coreVersion),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The testing entrypoint: the backend-agnostic API and the VM-service
  /// backend.
  ///
  /// Issue 2736: the `flutter_test`-based WidgetTester backend is emitted
  /// under `test/` and is deliberately NOT re-exported here — a lib/ export
  /// would put a flutter_test-backed API in the published package and force
  /// `flutter_test` into the companion's production dependencies (blocked by
  /// the zuraffa_ci manifest-check gate and by pub publish). The barrel
  /// exports only the flutter_test-free surfaces.
  String _testingBarrel(String coreVersion) => _file(
    coreVersion,
    Library((lib) {
      lib.directives.addAll([
        Directive.export('src/testing/zfa_e2e_driver.dart'),
        Directive.export('src/testing/zfa_vm_service_e2e_driver.dart'),
        Directive.export('src/testing/zfa_flutter_xray_driver.dart'),
        Directive.export('src/testing/hydrate_facet.dart'),
      ]);
    }),
  );

  /// The two-line `proof.v2` provenance header.
  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa_flutter | layer:3 | '
      'source:zuraffa_core@$coreVersion';

  /// A whole emitted file: the header, then [library].
  String _file(String coreVersion, Library library) =>
      '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(library)}';

  /// A library whose body is [body].
  Library _library(List<Directive> directives, List<Spec> body) =>
      Library((lib) {
        lib.directives.addAll(directives);
        lib.body.addAll(body);
      });

  /// A `final class` [name].
  Class _finalClass(
    String name, {
    List<String> docs = const <String>[],
    List<Constructor> constructors = const <Constructor>[],
    List<Field> fields = const <Field>[],
    List<Method> methods = const <Method>[],
    List<String> interfaces = const <String>[],
    List<String> generics = const <String>[],
  }) => Class((c) {
    c
      ..name = name
      ..modifier = ClassModifier.final$;
    c.docs.addAll(docs);
    c.constructors.addAll(constructors);
    c.fields.addAll(fields);
    c.methods.addAll(methods);
    c.types.addAll([for (final generic in generics) refer(generic)]);
    for (final interface in interfaces) {
      c.implements.add(refer(interface));
    }
  });

  /// One method or top-level function.
  Method _method(
    String name, {
    String? returns,
    bool async = false,
    bool static = false,
    List<String> docs = const <String>[],
    List<Parameter> required = const <Parameter>[],
    List<Parameter> optional = const <Parameter>[],
    String? body,
    List<String> annotations = const <String>[],
    List<String> generics = const <String>[],
    bool getter = false,
    bool syncStar = false,
  }) => Method((m) {
    m.name = name;
    m.types.addAll([for (final generic in generics) refer(generic)]);
    if (getter) m.type = MethodType.getter;
    if (syncStar) m.modifier = MethodModifier.syncStar;
    if (returns != null) m.returns = refer(returns);
    if (async) m.modifier = MethodModifier.async;
    if (static) m.static = true;
    m.docs.addAll(docs);
    m.requiredParameters.addAll(required);
    m.optionalParameters.addAll(optional);
    for (final annotation in annotations) {
      m.annotations.add(refer(annotation));
    }
    if (body != null) m.body = Code(body);
  });

  /// A required positional parameter.
  Parameter _positional(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );

  /// An optional positional parameter.
  Parameter _optional(String name, String type, {String? defaultTo}) =>
      Parameter((p) {
        p
          ..name = name
          ..type = refer(type);
        if (defaultTo != null) p.defaultTo = Code(defaultTo);
      });

  /// A named parameter.
  Parameter _named(
    String name,
    String type, {
    bool required = false,
    String? defaultTo,
  }) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..type = refer(type);
    if (required) p.required = true;
    if (defaultTo != null) p.defaultTo = Code(defaultTo);
  });

  /// A mutable field.
  Field _mutableField(
    String name,
    String type, {
    List<String> docs = const <String>[],
    String? assignment,
  }) => Field((f) {
    f
      ..name = name
      ..type = refer(type);
    f.docs.addAll(docs);
    if (assignment != null) f.assignment = Code(assignment);
  });

  /// A final field.
  Field _field(
    String name,
    String type, {
    List<String> docs = const <String>[],
    String? assignment,
    bool static = false,
    bool constant = false,
  }) => Field((f) {
    f
      ..name = name
      ..type = refer(type);
    if (constant) {
      f.modifier = FieldModifier.constant;
    } else {
      f.modifier = FieldModifier.final$;
    }
    if (static) f.static = true;
    f.docs.addAll(docs);
    if (assignment != null) f.assignment = Code(assignment);
  });

  /// A constructor.
  Constructor _constructor({
    String? name,
    bool constant = false,
    bool factory = false,
    List<Parameter> required = const <Parameter>[],
    List<Parameter> optional = const <Parameter>[],
    List<String> initializers = const <String>[],
    String? body,
  }) => Constructor((c) {
    if (name != null) c.name = name;
    if (constant) c.constant = true;
    if (factory) c.factory = true;
    for (final parameter in required) {
      if (parameter.named) {
        c.optionalParameters.add(parameter);
      } else {
        c.requiredParameters.add(parameter);
      }
    }
    c.optionalParameters.addAll(optional);
    for (final initializer in initializers) {
      c.initializers.add(Code(initializer));
    }
    if (body != null) c.body = Code(body);
  });

  /// A named `this.` parameter.
  Parameter _thisNamed(
    String name, {
    bool required = false,
    String? defaultTo,
  }) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..toThis = true;
    if (required) p.required = true;
    if (defaultTo != null) p.defaultTo = Code(defaultTo);
  });

  /// A required positional `this.` parameter.
  Parameter _thisPositional(String name) => Parameter(
    (p) => p
      ..name = name
      ..toThis = true,
  );
}
