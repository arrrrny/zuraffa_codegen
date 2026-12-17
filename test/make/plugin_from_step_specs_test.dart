import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';

/// Pairing test for the spec defaults (AGENTS.md rule 11): what a bare step
/// fills in and what it synthesizes from the target.
void main() {
  test('an entity step defaults to a String scalar principal key', () {
    expect(defaultSpecFor(MakeStep(plugin: 'entity', target: 'Product')), {
      'principalKey': 'id',
      'fields': {'id': 'String'},
    });
  });

  test('a browser-rpc step defaults to one read-only ping method', () {
    final spec = defaultSpecFor(
      MakeStep(plugin: 'browser_rpc', target: 'BrowserRpc'),
    );
    expect(spec['capability'], 'Example');
    expect(spec['version'], '1.0.0');
    expect(
      (spec['methods']! as List<Object?>).single,
      containsPair('name', 'ping'),
    );
  });

  test('a usecase step synthesizes a run phase from the target', () {
    expect(synthesizedSpecFor(MakeStep(plugin: 'usecase', target: 'Product')), {
      'outputType': 'Product',
      'identityFields': ['id'],
      'phases': [
        {
          'name': 'run',
          'inputType': 'ProductIntent',
          'outputType': 'Product',
          'serviceField': '_service',
          'executeMethod': 'run',
        },
      ],
    });
  });

  test('a plugin with no defaults stays empty', () {
    expect(
      defaultSpecFor(MakeStep(plugin: 'repository', target: 'Product')),
      {<String, Object?>{}}.single,
    );
  });
}
