import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_router_methods.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

void main() {
  final navigatorKey = navType('GlobalKey', [navType('NavigatorState')]);
  final observers = navType('List', [navType('NavigatorObserver')]);

  /// The names of a method's required parameters, in order.
  List<String> requiredNames(Method method) => [
    for (final p in method.requiredParameters) p.name,
  ];

  group('flutter_navigation_router_methods', () {
    test('routerDelegateConstructor builds the delegate constructor', () {
      final c = routerDelegateConstructor(navigatorKey, observers);
      expect(c, isA<Constructor>());
      final names = [for (final p in c.optionalParameters) p.name];
      expect(
        names,
        containsAll([
          'context',
          'destinations',
          'homePath',
          'initialLocation',
          'isReady',
          'refreshListenable',
          'notFoundPath',
          'navigatorKey',
          'observers',
        ]),
      );
      expect(c.initializers, isNotEmpty);
    });

    test('selectTabGuardedMethod builds the guarded tab switch', () {
      final m = selectTabGuardedMethod();
      expect(m, isA<Method>());
      expect(m.name, '_selectTabGuarded');
      expect(requiredNames(m), ['destination', 'index', 'serial']);
      expect(m.body, isNotNull);
    });

    test('branchStateMethod builds the per-branch state resolution', () {
      final m = branchStateMethod();
      expect(m, isA<Method>());
      expect(m.name, '_branchState');
      expect(requiredNames(m), ['owner', 'tab']);
      expect(m.body, isNotNull);
    });
  });
}
