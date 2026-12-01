/// Appends a barrel `export` directive to a library, non-destructively.
library;

import '../ast_modifier.dart';
import 'append_strategy.dart';

/// Adds `export '<uri>';` unless the library already exports [uri].
class ExportAppendStrategy implements AppendStrategy {
  /// The exported library URI (e.g. `'demo.g.dart'`).
  final String uri;

  /// Creates an export-append strategy.
  const ExportAppendStrategy({required this.uri});

  @override
  String apply(String source) =>
      AstModifier.addExport(source, "export '$uri';");
}
