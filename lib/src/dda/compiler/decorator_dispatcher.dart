/// Stage 3 of the DDA pipeline: dispatch scanned nodes to plugins.
///
/// A [DdaPlugin] owns a slice of the decorators and emits one `code_builder`
/// [Spec] per node. The [DecoratorDispatcher] routes each decorator to the
/// plugin that claims it and reports any it could not place, so an unknown
/// annotation is a visible diagnostic rather than a silent drop.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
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
    return p.posix.joinAll(p.posix.split(relative));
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
}

/// One plugin's emission for one decorator on one node.
class DdaEmitResult {
  const DdaEmitResult({
    required this.pluginId,
    required this.outputFile,
    required this.annotation,
    required this.spec,
    this.header,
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
}

/// The outcome of one dispatch pass.
class DispatchResult {
  const DispatchResult({required this.results, required this.undispatched});

  /// Every successful emission, in node-then-decorator order.
  final List<DdaEmitResult> results;

  /// Decorator names no plugin handled.
  final List<String> undispatched;
}

/// Routes [DecoratorAST] decorators to the plugins that handle them.
class DecoratorDispatcher {
  DecoratorDispatcher(this.plugins);

  final List<DdaPlugin> plugins;

  DispatchResult dispatch(List<DecoratorAST> nodes, {String outputDir = '.'}) {
    final results = <DdaEmitResult>[];
    final undispatched = <String>[];
    for (final node in nodes) {
      final handled = <String>{};
      for (final plugin in plugins) {
        final matched = <DecoratorAnnotation>[];
        for (final decorator in node.decorators) {
          if (plugin.handles(decorator.name)) matched.add(decorator);
        }
        if (matched.isEmpty) continue;
        handled.addAll(matched.map((d) => d.name));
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
    return DispatchResult(results: results, undispatched: undispatched);
  }
}
