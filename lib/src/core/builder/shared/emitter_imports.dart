/// Emits imports for the app-defined types a plugin's classes reference.
///
/// The axis plugins (datasource/provider/service) build a bare `Class` and
/// hand it to `CodeBuilderFactory.emit`, which allocates imports only for the
/// kernel symbols it can see. The app-defined types an emitted class names —
/// the entity, its repository contract, the driver backend, the payload types —
/// are unprefixed references with no URI, so those files emitted with no import
/// for them and did not compile standalone (zuraffa_codegen#2476).
///
/// [resolveEmitterImports] resolves every referenced type against the project's
/// package graph and maps it to the import a file in [emittingDirRelativeToLib]
/// needs: a relative path for a same-package type, a `package:` URI for a
/// dependency, or the type's conventional home when the graph does not declare
/// it yet — a type the same run generates before this emitter. A type that
/// resolves to nothing and has no conventional home is a real error, surfaced
/// as [ZfaMisuseError]: emitting it unimported would reproduce the defect.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';

import '../code_builder_factory.dart';
import '../../errors/zfa_misuse_error.dart';
import 'spec_library.dart';
import '../../../make/type_library_resolver.dart';

/// Resolves [typeNames] against the package graph at [root] and returns type
/// name -> the import string for a file in [emittingDirRelativeToLib]
/// (relative to `lib/`).
///
/// A type the graph declares resolves to a relative path when the app's own
/// package declares it and to a `package:` URI otherwise. A type the graph
/// does not declare falls back to its conventional home in
/// [conventionalRelativeFiles] (type name -> lib-relative file) — the shape the
/// repository plugin has always written for the entity/contract pair. A name
/// that is ambiguous across the graph, or unresolved with no conventional home,
/// throws [ZfaMisuseError] rather than emitting an uncompilable import.
Future<Map<String, String>> resolveEmitterImports({
  required String root,
  required String packageName,
  required String emittingDirRelativeToLib,
  required Iterable<String> typeNames,
  required Map<String, String> conventionalRelativeFiles,
}) async {
  final resolution = await TypeLibraryResolver(root: root).resolve(typeNames);
  final ambiguous = <String>[
    for (final entry in resolution.ambiguous.entries)
      '${entry.key} (${entry.value.join(', ')})',
  ];
  if (ambiguous.isNotEmpty) {
    throw ZfaMisuseError(
      'the emitter needs to import ambiguous types: ${ambiguous.join('; ')}',
      fixHint: 'keep one declaration of each type reachable from the app',
    );
  }
  final imports = <String, String>{};
  for (final name in typeNames) {
    final uri = resolution.imports[name];
    if (uri != null) {
      imports[name] = _importString(uri, packageName, emittingDirRelativeToLib);
    } else {
      final conventional = conventionalRelativeFiles[name];
      if (conventional == null) {
        throw ZfaMisuseError(
          'the emitter cannot resolve "$name" and it has no conventional home',
          fixHint:
              'declare "$name" in the app, or generate it in an earlier '
              'step, so the emitted class can import it',
        );
      }
      imports[name] = _relativeImport(emittingDirRelativeToLib, conventional);
    }
  }
  return imports;
}

/// Emits [clazz] as a library carrying imports for [typeNames] plus the kernel
/// barrel and — when [usesAsync] — `dart:async` for the `Stream` the emission
/// uses. The relative imports come from [importsByKey] (see
/// [resolveEmitterImports]); a type with no entry is a caller defect and throws.
String emitEmitterClass(
  Class clazz,
  Iterable<String> typeNames,
  Map<String, String> importsByKey, {
  bool usesAsync = false,
  String? coreVersion,
}) {
  final directives = <Directive>[
    Directive.import(SpecUrls.zuraffaCore),
    if (usesAsync) Directive.import('dart:async'),
    for (final name in typeNames) Directive.import(importsByKey[name]!),
  ];
  final emitted = CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll(directives)
        ..body.add(clazz),
    ),
  );
  // The allocator allocates the annotation symbols (e.g. `ZorphyPatch`) to
  // `package:zorphy_annotation` while `zuraffa_core` re-exports them, leaving a
  // redundant import the analyzer flags as `unnecessary_import` (the repo's
  // #2004 drop only fires from dev.68). Drop that redundant direct import when
  // the kernel re-exports the annotation surface; the compiling-clean gates
  // verify the stripped output still analyzes clean.
  return _stripRedundantZorroAnnotation(emitted, coreVersion);
}

/// Removes the redundant unprefixed `zorphy_annotation` import when
/// [emitted] also imports `zuraffa_core` and [coreVersion] is one whose umbrella
/// re-exports the annotation symbols the axis emitters use (this repo's locked
/// `8.0.0-dev.62` core and later). The compiling-clean gates verify the stripped
/// output still analyzes clean.
String _stripRedundantZorroAnnotation(String emitted, String? coreVersion) {
  if (coreVersion == null) return emitted;
  if (!emitted.contains("import 'package:zuraffa_core/zuraffa_core.dart';")) {
    return emitted;
  }
  final zorroImport =
      "import 'package:zorphy_annotation/zorphy_annotation.dart';\n";
  if (!emitted.contains(zorroImport)) return emitted;
  if (Version.parse(coreVersion.trim()) < _zorroReexportFloor) return emitted;
  return emitted.replaceAll(zorroImport, '');
}

/// The oldest kernel whose umbrella re-exports the annotation symbols the axis
/// emitters reference (zuraffa_core 8.0.0-dev.62; the repo's #2004 umbrella
/// drop is dev.68, but `ZorphyPatch` is re-exported earlier and the analyzer
/// flags the redundant import below dev.68).
final _zorroReexportFloor = Version(8, 0, 0, pre: 'dev.62');

/// The import string for a resolved [uri] as seen from a file in
/// [emittingDirRelativeToLib]: a relative path inside the app's own package,
/// the package URI for a dependency.
String _importString(
  String uri,
  String packageName,
  String emittingDirRelativeToLib,
) {
  if (uri.startsWith('package:$packageName/')) {
    return _relativeImport(
      emittingDirRelativeToLib,
      uri.substring('package:$packageName/'.length),
    );
  }
  return uri;
}

/// The relative import from [emittingDirRelativeToLib] to a lib-relative file.
String _relativeImport(
  String emittingDirRelativeToLib,
  String libRelativeFile,
) {
  final rel = p.posix.relative(libRelativeFile, from: emittingDirRelativeToLib);
  return rel.startsWith('.') ? rel : './$rel';
}
