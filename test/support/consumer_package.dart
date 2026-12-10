import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Writes a minimal resolvable consumer package into [root].
///
/// The use-case make path resolves every type its spec names through the
/// analyzer against the consumer package (zuraffa_codegen#349), so a test that
/// plans one needs a package with a name, a `package_config.json` entry that
/// maps `lib/` onto `package:` URIs, and one library declaring each referenced
/// type. The declarations are empty classes: resolution cares that the name is
/// a top-level element, not what it does.
void seedConsumerPackage(
  Directory root, {
  required Iterable<String> types,
  String packageName = 'consumer_app',
  String libraryPath = 'lib/src/domain/consumer_types.dart',
}) {
  File(p.join(root.path, 'pubspec.yaml'))
      .writeAsStringSync('name: $packageName\n');

  final config = File(p.join(root.path, '.dart_tool', 'package_config.json'));
  config.parent.createSync(recursive: true);
  config.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'configVersion': 2,
      'packages': [
        {
          'name': packageName,
          'rootUri': '../',
          'packageUri': 'lib/',
          'languageVersion': '3.9',
        },
      ],
    }),
  );

  final library = File(p.join(root.path, libraryPath));
  library.parent.createSync(recursive: true);
  library.writeAsStringSync(
    [for (final type in types) 'final class $type {}', ''].join('\n'),
  );
}
