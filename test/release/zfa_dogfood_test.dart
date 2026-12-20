/// The repository dogfoods its own project memory (zuraffa_codegen#1180):
/// `.zfa.json` is a valid v8 package manifest and `.zfa/context.json` is the
/// project-memory document beside it.
///
/// Reading the manifest through the same [packageManifestFromJson] a consumer
/// goes through keeps the dogfood honest: a field this package stops accepting
/// turns this repository's own manifest red in the same change.
library;

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/zfa_json.dart';

void main() {
  test('.zfa.json is a valid v8 package manifest', () {
    final document = jsonDecode(File('.zfa.json').readAsStringSync());
    final manifest = packageManifestFromJson(document, source: '.zfa.json');
    expect(manifest.name, 'zuraffa_codegen');
    expect(manifest.mode, 'zfa.package_mode');
  });

  test('.zfa/context.json carries the project-memory keys', () {
    final document = jsonDecode(
      File('.zfa/context.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(document['version'], isNotEmpty);
    expect(document['domain_root'], isNotEmpty);
    expect(document['workflow'], isNotEmpty);
    expect(document['generated_zones'], isNotEmpty);
    expect(document['manual_zones'], isNotEmpty);
  });
}
