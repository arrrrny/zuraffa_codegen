import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The generated suite's fixtures: a minimal app, an in-memory state plane and
/// the one fake VM client the VM backend runs over.
void main() {
  final suite = emitTesting()['test/testing/zfa_e2e_driver_test.dart']!;

  group('the generated fixtures', () {
    test('the widget harness renders every contract the suite touches', () {
      for (final key in <String>[
        'zfa:label.count',
        'zfa:button.save',
        'zfa:form.name',
        'zfa:toggle.active',
        'zfa:select.color',
        'zfa:button.far',
      ]) {
        expect(suite, contains(key), reason: 'the harness never renders $key');
      }
    });

    test('the fake app answers the same protocol as the live seam', () {
      for (final extension in <String>[
        "case 'describe':",
        "case 'store.seed':",
        "case 'query':",
        "case 'dispatch':",
        "case 'navigate':",
        "case 'task.waitIdle':",
      ]) {
        expect(
          suite,
          contains(extension),
          reason: 'the fake never answers $extension',
        );
      }
      expect(
        suite,
        contains("'pendingTasks': <String>[if (pendingTasks > 0) 'sync'],"),
      );
    });

    test('UI extensions route to the widget driver', () {
      expect(suite, contains("extension == 'tree' ||"));
      expect(suite, contains("extension.startsWith('ui.')"));
      expect(suite, contains('await _widget.ui.tap(target!);'));
    });

    test('the fake VM client decodes the request envelope', () {
      expect(suite, contains("import 'dart:convert';"));
      expect(suite, contains("final payload = args['request'];"));
      expect(suite, contains('if (payload is! String) {'));
      expect(suite, contains('final decoded = jsonDecode(payload);'));
      expect(suite, contains('return _callUi(extension, request);'));
      expect(suite, contains('return _app.call(extension, request);'));
    });

    test('the fake VM client reports one main isolate', () {
      expect(suite, contains("name: 'main',"));
      expect(
        suite,
        contains(
          "extensionRPCs: <String>['ext.zuraffa.describe', 'ext.zuraffa.ui.act'],",
        ),
      );
    });
  });
}
