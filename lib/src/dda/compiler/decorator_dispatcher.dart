/// Stage 3 of the DDA pipeline: dispatch scanned nodes to plugins.
///
/// A [DdaPlugin] owns a slice of the decorators and emits one `code_builder`
/// [Spec] per node. The [DecoratorDispatcher] routes each decorator to the
/// plugin that claims it and reports any it could not place, so an unknown
/// annotation is a visible diagnostic rather than a silent drop.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// One DDA emitter: it claims a set of decorators and emits a spec for each.
abstract class DdaPlugin {
  /// Stable identifier, unique within a discovery run.
  String get id;

  /// The generated file this plugin's specs are written into.
  String get outputFile;

  /// The decorator names this plugin handles.
  Set<String> get annotations;

  /// Whether this plugin handles [annotation].
  bool handles(String annotation) => annotations.contains(annotation);

  /// Emits the member spec for [node] under the handled decorator.
  Spec emit(DecoratorAST node);

  /// Every spec [emit] produces for [node].
  ///
  /// Defaults to the single [emit] result; a plugin that emits a whole library
  /// (a use case class plus its registry helper) overrides this so one
  /// annotation can contribute several declarations to one file.
  List<Spec> emitAll(DecoratorAST node) => <Spec>[emit(node)];

  /// Every spec to emit for [node] under [annotation].
  ///
  /// The dispatcher calls this once per decorator the plugin handles, so a
  /// node carrying `@Auth` and `@Retry` records both. Defaults to
  /// [emitAll]; a plugin whose emission depends on WHICH decorator is being
  /// recorded overrides it, and a plugin that emits one declaration per node
  /// returns an empty list for every annotation but the first.
  List<Spec> emitAllFor(DecoratorAST node, String annotation) => emitAll(node);

  /// The import URIs the file holding [node]'s emission needs.
  ///
  /// [outputDir] is the directory the generated file is written under, so a
  /// plugin referencing the annotated declaration can resolve a relative
  /// import back to its origin library. Defaults to no imports.
  List<String> importsFor(DecoratorAST node, {String outputDir = '.'}) =>
      const <String>[];

  /// The relative import URI of [node]'s origin library from a generated
  /// file under [outputDir], or `null` when the node carries no origin.
  String? originImport(DecoratorAST node, String outputDir) {
    final origin = node.origin;
    if (origin == null) return null;
    final relative = p.relative(origin, from: outputDir);
    // p.split, not p.posix.split: on Windows p.relative yields backslashes,
    // which p.posix.split does not split, leaking a non-Dart import URI (issue 2214).
    return p.posix.joinAll(p.split(relative));
  }

  /// The generated file [node]'s specs are written into, relative to the run's
  /// output directory.
  ///
  /// Defaults to the plugin-wide [outputFile]; a plugin that emits one file
  /// per annotated declaration (colocated beside its source) overrides this.
  String outputFileFor(DecoratorAST node, {String outputDir = '.'}) =>
      outputFile;

  /// The provenance header written at the top of every file this plugin
  /// contributes to, or null for none.
  String? get generatedHeader => null;

  /// Extra file operations this plugin wants committed alongside [node]'s
  /// emission, or empty for the common case.
  ///
  /// A plugin that must touch a file its [outputFile] does not own — e.g. an
  /// annotated-library companion a same-library shim needs — returns the
  /// operations here; the [BuildPipeline] commits them with the outputs in one
  /// atomic transaction (issue #1760).
  List<FileOperation> companionOperations(DecoratorAST node) =>
      const <FileOperation>[];
}

/// One plugin's emission for one decorator on one node.
class DdaEmitResult {
  const DdaEmitResult({
    required this.pluginId,
    required this.outputFile,
    required this.annotation,
    required this.spec,
    this.header,
    this.origin,
    this.imports = const <String>[],
  });

  final String pluginId;
  final String outputFile;
  final String annotation;
  final Spec spec;

  /// The plugin's provenance header for [outputFile], or null.
  final String? header;

  /// The import URIs the emitted file needs for this result.
  final List<String> imports;

  /// The origin library the annotated declaration came from, or null when the
  /// node carries no origin.
  final String? origin;
}

/// The outcome of one dispatch pass.
class DispatchResult {
  const DispatchResult({
    required this.results,
    required this.undispatched,
    this.companionOperations = const <FileOperation>[],
  });

  /// Every successful emission, in node-then-decorator order.
  final List<DdaEmitResult> results;

  /// Decorator names no plugin handled.
  final List<String> undispatched;

  /// Extra file operations the handling plugins contribute alongside their
  /// outputs (same-library shims that must also touch the annotated library),
  /// deduplicated by path and content (issue #1760).
  final List<FileOperation> companionOperations;
}

/// Routes [DecoratorAST] decorators to the plugins that handle them.
class DecoratorDispatcher {
  DecoratorDispatcher(this.plugins);

  final List<DdaPlugin> plugins;

  DispatchResult dispatch(List<DecoratorAST> nodes, {String outputDir = '.'}) {
    final results = <DdaEmitResult>[];
    final undispatched = <String>[];
    final companionOperations = <FileOperation>[];
    final seenCompanions = <String>{};
    for (final node in nodes) {
      final handled = <String>{};
      for (final plugin in plugins) {
        final matched = <DecoratorAnnotation>[];
        final emittedNames = <String>{};
        for (final decorator in node.decorators) {
          if (!plugin.handles(decorator.name)) continue;
          // A repeated same-name annotation emits once (issue 2214:
          // duplicate_definition); distinct annotations the plugin handles
          // (e.g. @Auth + @Retry) still each emit.
          if (!emittedNames.add(decorator.name)) continue;
          matched.add(decorator);
        }
        if (matched.isEmpty) continue;
        handled.addAll(matched.map((d) => d.name));
        // A plugin may contribute companion operations (a same-library shim
        // that also touches the annotated library); collect them once per
        // node and commit them with the outputs.
        for (final companion in plugin.companionOperations(node)) {
          // Deduplicate on type, path and content: two distinct operations
          // (e.g. an append and an update) that share a path and content are
          // different file mutations and both must survive (issue #2289).
          final key =
              '${companion.type.name}\u0000${companion.path}\u0000${companion.content}';
          if (seenCompanions.add(key)) companionOperations.add(companion);
        }
        // Emit every spec the plugin produces once per matched decorator, so
        // a node carrying two decorators the SAME plugin handles (e.g.
        // @Auth + @Retry) records both instead of silently dropping all but
        // the first.
        for (final decorator in matched) {
          final imports = plugin.importsFor(node, outputDir: outputDir);
          for (final spec in plugin.emitAllFor(node, decorator.name)) {
            results.add(
              DdaEmitResult(
                pluginId: plugin.id,
                outputFile: plugin.outputFileFor(node, outputDir: outputDir),
                annotation: decorator.name,
                spec: spec,
                header: plugin.generatedHeader,
                origin: node.origin,
                imports: imports,
              ),
            );
          }
        }
      }
      for (final decorator in node.decorators) {
        if (!handled.contains(decorator.name)) {
          undispatched.add(decorator.name);
        }
      }
    }
    // Companion appends are one per file: several nodes in one annotated file
    // each needing a same-library shim would otherwise emit one append op per
    // declaration on the same path, and the transaction rejects a batch with
    // two operations on one path (`duplicate operation in one batch`). Merge
    // them into a single append — concatenated content, one previousContent
    // read — identical to applying the appends in order (issue #1760).
    final companionsByPath = <String, List<FileOperation>>{};
    for (final companion in companionOperations) {
      (companionsByPath[companion.path] ??= <FileOperation>[]).add(companion);
    }
    final mergedCompanions = <FileOperation>[];
    for (final entry in companionsByPath.entries) {
      final companions = entry.value;
      final appends = companions
          .where((c) => c.type == FileOperationType.append)
          .toList();
      if (appends.length == companions.length && appends.length > 1) {
        mergedCompanions.add(
          FileOperation.append(
            path: entry.key,
            previousContent: appends.first.previousContent!,
            content: appends.map((c) => c.content!).join(),
          ),
        );
      } else {
        mergedCompanions.addAll(companions);
      }
    }
    return DispatchResult(
      results: results,
      undispatched: undispatched,
      companionOperations: mergedCompanions,
    );
  }
}
