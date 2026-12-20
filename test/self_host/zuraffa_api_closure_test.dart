import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import '../support/zuraffa_core_gate.dart';

/// Analyzer-backed API closure of the emitted `package:zuraffa` facade
/// (issue #553, Oracle Guardrail 1).
///
/// The emitted facade is materialized, resolved with the real analyzer, and its
/// `lib/zuraffa.dart` export namespace is walked: every type named by a public
/// parameter, return type or field of an exported element must itself be
/// nameable through `package:zuraffa/zuraffa.dart` alone (a `dart:` type is
/// always available). A consumer must never need a direct
/// `package:zuraffa_core` import to use the facade.
///
/// The same resolution proves the two halves of Guardrail 1:
/// `ZfaSignalLeakDetector` is reachable from `zuraffa.dart`, while every
/// test-only harness is absent from it and present in `zuraffa_testing.dart`.
void main() {
  test('the facade API is closed over its own barrel', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the API-closure gate needs the resolved kernel dependency',
      );
      return;
    }
    final manifest = ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();
    final temp = await Directory.systemTemp.createTemp('zcg_api_closure_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final facade = Directory('${temp.path}/zuraffa')..createSync();
    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      final file = File('${facade.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }
    overrideCore(facade, coreRoot);

    final get = await Process.run(Platform.resolvedExecutable, [
      'pub',
      'get',
    ], workingDirectory: facade.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final collection = AnalysisContextCollection(
      includedPaths: <String>[facade.path],
    );
    addTearDown(collection.dispose);
    final barrelPath = p.join(facade.path, 'lib', 'zuraffa.dart');
    final testingPath = p.join(facade.path, 'lib', 'zuraffa_testing.dart');
    final session = collection.contextFor(barrelPath).currentSession;

    final barrel = await _libraryAt(session, barrelPath);
    final testing = await _libraryAt(session, testingPath);
    final namespace = barrel.exportNamespace.definedNames2;
    final testingNamespace = testing.exportNamespace.definedNames2;

    // Oracle Guardrail 1: the leak detector is runtime surface.
    expect(
      namespace,
      contains('ZfaSignalLeakDetector'),
      reason: 'ZfaSignalLeakDetector must stay exported from zuraffa.dart',
    );

    // The kernel returned ZfaVirtualClock to the runtime barrel in dev.53
    // (#421) while keeping it reachable from the testing barrel: it is part of
    // both namespaces, unlike the proof harnesses below.
    expect(
      namespace,
      contains('ZfaVirtualClock'),
      reason: 'ZfaVirtualClock is runtime surface since zuraffa_core dev.53',
    );
    expect(
      testingNamespace,
      contains('ZfaVirtualClock'),
      reason: 'ZfaVirtualClock must stay exported by zuraffa_testing.dart',
    );

    // Oracle Guardrail 1: test-only harnesses live in the testing barrel only.
    const testOnly = <String>[
      'ZfaProofHarness',
      'ZfaProofSuite',
      'ZfaBoundaryFuzzRunner',
      'ZfaWorldDifferentialGate',
      'ZfaSeededMutant',
      'FaultInjectingStoreAdapter',
    ];
    for (final name in testOnly) {
      expect(
        namespace,
        isNot(contains(name)),
        reason: '$name is test-only and must not be exported by zuraffa.dart',
      );
      expect(
        testingNamespace,
        contains(name),
        reason: '$name must be exported by zuraffa_testing.dart',
      );
    }

    // The closure walk covers the facade's OWN declarations (every
    // `package:zuraffa/...` library the barrel exports): those are the API the
    // facade adds, and every type they name must be nameable through the
    // barrel. Re-exported kernel/zorphy vocabulary is checked only by the
    // explicit Guardrail assertions above, because a full-namespace walk is
    // dominated by third-party and private helper types no consumer names.
    final holes = <String>{};
    for (final element in namespace.values) {
      final uri = element.library?.uri.toString() ?? '';
      if (!uri.startsWith('package:zuraffa/')) continue;
      _walkElement(element, namespace, holes);
    }
    expect(holes.toList()..sort(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));
}

Future<LibraryElement> _libraryAt(dynamic session, String path) async {
  final resolved = await session.getResolvedLibrary(path);
  if (resolved is! ResolvedLibraryResult) {
    throw StateError('could not resolve $path: $resolved');
  }
  return resolved.element;
}

/// Adds every API type of [element] to [holes] when it is not nameable.
void _walkElement(
  Element element,
  Map<String, Element> namespace,
  Set<String> holes,
) {
  final owner = element.name ?? element.displayName;
  if (element is InstanceElement) {
    for (final field in element.fields.where((m) => m.isPublic)) {
      _walkType(field.type, '$owner.${field.name}', namespace, holes);
    }
    for (final getter in element.getters.where((m) => m.isPublic)) {
      _walkType(getter.type, '$owner.${getter.name}', namespace, holes);
    }
    for (final setter in element.setters.where((m) => m.isPublic)) {
      for (final parameter in setter.formalParameters) {
        _walkType(parameter.type, '$owner.${setter.name}', namespace, holes);
      }
    }
    for (final method in element.methods.where((m) => m.isPublic)) {
      _walkFunction(method, '$owner.${method.name}', namespace, holes);
    }
  }
  if (element is InterfaceElement) {
    for (final constructor in element.constructors.where((m) => m.isPublic)) {
      _walkFunction(constructor, '$owner.<init>', namespace, holes);
    }
    final supertype = element.supertype;
    if (supertype != null) {
      _walkType(supertype, '$owner extends', namespace, holes);
    }
    for (final interface in element.interfaces) {
      _walkType(interface, '$owner implements', namespace, holes);
    }
  }
  if (element is ExtensionElement) {
    _walkType(element.extendedType, '$owner on', namespace, holes);
  }
  if (element is FunctionTypedElement) {
    _walkFunction(element, owner, namespace, holes);
  }
  if (element is VariableElement) {
    _walkType(element.type, owner, namespace, holes);
  }
  if (element is TypeAliasElement) {
    _walkType(element.aliasedType, owner, namespace, holes);
  }
}

/// Adds [element]'s return and parameter types to [holes].
void _walkFunction(
  FunctionTypedElement element,
  String owner,
  Map<String, Element> namespace,
  Set<String> holes,
) {
  _walkType(element.returnType, '$owner return', namespace, holes);
  for (final parameter in element.formalParameters) {
    _walkType(parameter.type, '$owner(${parameter.name})', namespace, holes);
  }
}

/// Adds [type] and its component types to [holes] when not nameable.
///
/// [visitedTypeParameters] breaks cycles among type-parameter bounds: a
/// self-bounded generic (`class X<T extends Comparable<T>>`) walks
/// `T -> Comparable<T> -> T` forever without it.
void _walkType(
  DartType type,
  String owner,
  Map<String, Element> namespace,
  Set<String> holes, [
  Set<Element>? visitedTypeParameters,
]) {
  final visited = visitedTypeParameters ?? <Element>{};
  if (type is DynamicType ||
      type is VoidType ||
      type is NeverType ||
      type is InvalidType) {
    return;
  }
  if (type is TypeParameterType) {
    final element = type.element;
    if (!visited.add(element)) return;
    final bound = element.bound;
    if (bound != null) {
      _walkType(bound, '$owner<$type>', namespace, holes, visited);
    }
    return;
  }
  final element = type.element;
  // The contract is about the kernel: an app importing only the facade must
  // never need a direct `package:zuraffa_core` import. A type from another
  // declared dependency (`zorphy_annotation`, `http`) is reached by importing
  // that package, exactly as a `dart:` type is; a private element is nameable
  // by nobody outside its library.
  if (element != null &&
      element.isPublic &&
      _isKernel(element) &&
      !_nameable(element, namespace)) {
    holes.add('$owner: ${type.getDisplayString()}');
  }
  if (type is InterfaceType) {
    for (final argument in type.typeArguments) {
      _walkType(argument, owner, namespace, holes, visited);
    }
  } else if (type is FunctionType) {
    _walkType(type.returnType, owner, namespace, holes, visited);
    for (final parameter in type.formalParameters) {
      _walkType(parameter.type, owner, namespace, holes, visited);
    }
  } else if (type is RecordType) {
    for (final field in type.positionalFields) {
      _walkType(field.type, owner, namespace, holes, visited);
    }
    for (final field in type.namedFields) {
      _walkType(field.type, owner, namespace, holes, visited);
    }
  }
}

/// Whether [element] belongs to the kernel the barrel must fully re-export.
bool _isKernel(Element element) =>
    (element.library?.uri.toString() ?? '').startsWith('package:zuraffa_core/');

/// Whether an app can name [element] through the barrel alone.
///
/// `dart:` library types are always available (implicit `dart:core`, and the
/// `Future`/`Stream` it re-exports), and a type parameter is bound by the
/// generic context that declares it. Everything else must be in the export
/// namespace under its own name.
bool _nameable(Element element, Map<String, Element> namespace) {
  final library = element.library;
  if (library != null && library.uri.scheme == 'dart') return true;
  if (element is TypeParameterElement) return true;
  final name = element.name;
  return name != null && namespace[name] == element;
}
