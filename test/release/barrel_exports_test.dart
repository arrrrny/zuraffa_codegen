/// The public facade must re-export the symbols its own modules publish.
///
/// `lib/zuraffa_codegen.dart` is the only import surface a consumer sees. A
/// symbol a module publishes but the facade does not re-export is unreachable
/// from outside the package — the leak the issue reported (`EntityKey` and
/// `PortSpec` in public signatures, and six plugins the default registry
/// registers but the facade does not export). Each type argument below names
/// a facade export: the file will not compile while one is missing, and will
/// not compile if two exports collide under one name. The second test pins
/// the same nine libraries by parsing the facade.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/zuraffa_codegen.dart';

const String _facade = 'lib/zuraffa_codegen.dart';

const List<String> _requiredExportUris = [
  'src/core/builder/shared/entity_key.dart',
  'src/plugins/mock/port_spec.dart',
  'src/core/builder/patterns/form_patterns.dart',
  'src/plugins/agent_tools/agent_tools_plugin.dart',
  'src/plugins/browser_rpc/browser_rpc_plugin.dart',
  'src/plugins/dynamic_ui/dynamic_ui_plugin.dart',
  'src/plugins/form/form_plugin.dart',
  'src/plugins/platform/platform_plugin.dart',
  'src/plugins/presentation_test/presentation_test_plugin.dart',
];

List<String> _facadeExportUris(String source) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  return [
    for (final directive in unit.directives.whereType<ExportDirective>())
      ?directive.uri.stringValue,
  ];
}

void main() {
  test('the facade exports EntityKey, PortSpec, FormSpec and the six plugins by name', () {
    expect(<EntityKey>[], isEmpty);
    expect(<PortSpec>[], isEmpty);
    expect(<FormSpec>[], isEmpty);
    expect(<AgentToolsPlugin>[], isEmpty);
    expect(<BrowserRpcPlugin>[], isEmpty);
    expect(<DynamicUiPlugin>[], isEmpty);
    expect(<FormPlugin>[], isEmpty);
    expect(<PlatformPlugin>[], isEmpty);
    expect(<PresentationTestPlugin>[], isEmpty);
  });

  test('the facade declares the nine required export libraries', () {
    final exports = _facadeExportUris(File(_facade).readAsStringSync());
    final missing = [
      for (final uri in _requiredExportUris)
        if (!exports.contains(uri)) uri,
    ];
    expect(missing, isEmpty, reason: 'The facade does not export: $missing');
  });
}
