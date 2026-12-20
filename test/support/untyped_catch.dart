import 'package:test/test.dart';

/// Matches an untyped `catch (` clause in emitted Dart source: a closing
/// brace followed by `catch (`, with no `on <Type>` between them.
final RegExp untypedCatch = RegExp(r'}\s*catch\s*\(');

/// Fails when [source] carries an untyped catch clause.
///
/// [subject] names what was emitted (`operation.path`, an emitter name) so a
/// failure points at the template that produced it.
void expectNoUntypedCatch(String source, {String? subject}) {
  final match = untypedCatch.firstMatch(source);
  if (match == null) {
    return;
  }
  final lineStart = source.lastIndexOf('\n', match.start) + 1;
  final lineEnd = source.indexOf('\n', match.end);
  final line = source.substring(
    lineStart,
    lineEnd == -1 ? source.length : lineEnd,
  );
  fail(
    'untyped catch clause${subject == null ? '' : ' in $subject'}: '
    '${line.trim()}',
  );
}
