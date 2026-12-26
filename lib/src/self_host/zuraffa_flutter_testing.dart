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
/// - `test/src/testing/zfa_widget_e2e_driver.dart` — the in-process
///   `flutter_test` backend (issue 1445 finding 8: emitted under `test/`,
///   outside production `lib/`, since it imports `flutter_test`),
/// - `test/testing/zfa_e2e_driver_test.dart` — the generated suite that runs
///   one E2E function against both backends.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and every emitted file carries the `proof.v2`
/// provenance header.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

part 'zuraffa_flutter_testing_api.dart';
part 'zuraffa_flutter_testing_api_channel.dart';
part 'zuraffa_flutter_testing_api_diagnostics.dart';
part 'zuraffa_flutter_testing_api_driver.dart';
part 'zuraffa_flutter_testing_api_ui.dart';
part 'zuraffa_flutter_testing_widget.dart';
part 'zuraffa_flutter_testing_vm.dart';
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
  /// Issue 1445 finding 8: this backend imports `package:flutter_test`, so it
  /// is emitted under `test/` — outside production `lib/` — and is referenced
  /// by the generated suite through a relative import. It is a test-only
  /// companion file, not part of the published `lib/`.
  static const String widgetPath =
      'test/src/testing/zfa_widget_e2e_driver.dart';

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

  /// The testing entrypoint: the API and the VM-service backend.
  ///
  /// Issue 1445 finding 8: the `flutter_test`-based WidgetTester backend is
  /// emitted under `test/` (not `lib/`) and is deliberately NOT exported here,
  /// so production `lib/` never imports `package:flutter_test` and the facade
  /// pubspec keeps `flutter_test` in `dev_dependencies` only. Consumers get
  /// the backend-agnostic API and the live VM-service backend from the barrel;
  /// the in-process backend stays test-only beside the generated suite.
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
