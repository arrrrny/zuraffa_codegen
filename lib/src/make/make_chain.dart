/// `chain.yaml` parsing for `zfa make --from chain.yaml` (issue #131 / L2-004).
///
/// A chain file is the replayable, on-disk form of a make run: it parses to the
/// same [MakeStep] list the CLI assembles from `--then`, so
/// `zfa make --all --from chain.yaml` reproduces exactly the tree `zfa init`
/// seeded. The grammar is a `steps:` list whose entries are either a
/// `plugin[:Target]` token or a map carrying that token plus an inline `spec`.
///
/// Parsing lives in `chain_file.dart` — the single canonical parser (issue
/// #2045), which accepts every shape and rejects unknown/mixed keys and empty
/// targets. This library is a thin adapter that keeps the `FormatException`
/// contract the CLI commands (`make_command.dart`, `init_command.dart`) catch,
/// without duplicating any parsing logic.
library;

import 'dart:io';

import 'chain_file.dart' as canonical;
import '../cli/cli_runner.dart' show CliUsageException;
import 'make_step.dart';

/// Parses [text] (a `chain.yaml` document) into the make steps it declares.
///
/// Throws [FormatException] — the CLI maps it onto exit `2` — for a document
/// with no `steps` list or an empty one, because an empty chain is a usage
/// error, never a quiet success. Accepts every shape the canonical parser knows
/// (string tokens, `plugin:`/`target:` maps, and `step:` maps).
List<MakeStep> parseChainYaml(String text) {
  try {
    return canonical.parseChainYaml(text);
  } on CliUsageException catch (error) {
    throw FormatException(error.message);
  }
}

/// Reads and parses the chain file at [file].
List<MakeStep> parseChainFile(File file) {
  final String text;
  try {
    text = file.readAsStringSync();
  } on FileSystemException catch (error) {
    throw FormatException('cannot read chain file ${file.path}: $error');
  }
  return parseChainYaml(text);
}
