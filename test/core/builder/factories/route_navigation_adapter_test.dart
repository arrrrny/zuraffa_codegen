import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_navigation_adapter.dart';

import '../../../support/untyped_catch.dart';

void main() {
  group('routeNavigationAdapterClass', () {
    final source = DartEmitter(useNullSafetySyntax: true)
        .visitClass(routeNavigationAdapterClass())
        .toString();

    test('adapts GoRouter to the kernel navigation port', () {
      expect(
        source,
        contains(
          'class GoRouterNavigationAdapter implements ZfaNavigationPort',
        ),
      );
      expect(source, contains('final GoRouter router;'));
      expect(
        source,
        contains('router.routerDelegate.addListener(_onChanged);'),
      );
    });

    test('exposes the router state as a broadcast stream', () {
      expect(source, contains('StreamController<ZfaRouteState>.broadcast()'));
      expect(source, contains('Stream<ZfaRouteState> get stateStream'));
      expect(source, contains('ZfaRouteState get currentState'));
      expect(source, contains('matchedLocation: configuration.uri.path'));
    });

    test('every named navigation answers a typed Result', () {
      for (final name in ['goNamed', 'pushNamed', 'replaceNamed']) {
        expect(source, contains('$name('), reason: name);
      }
      expect(
        source,
        contains('Future<Result<void, AppFailure>> pop(ZfaContext context)'),
      );
      expect(source, contains('required ZfaContext context'));
    });

    test('translates GoError, cancellation and unknown errors', () {
      expect(source, contains('context.throwIfCancelled();'));
      expect(source, contains('on ZfaContextAbortedException catch (aborted)'));
      expect(source, contains('aborted.failure'));
      expect(source, contains('on GoError catch (error)'));
      expect(source, contains('NotFoundFailure(message: error.message)'));
      expect(source, contains('AppFailure.from(error, stackTrace)'));
      expect(source, contains('on Object catch (error, stackTrace)'));
    });

    test('emits no untyped catch clause', () {
      expectNoUntypedCatch(source);
    });

    test('dispose is idempotent and closes the stream', () {
      expect(source, contains('Future<void> dispose() async'));
      expect(source, contains('if (_disposed) return;'));
      expect(
        source,
        contains('router.routerDelegate.removeListener(_onChanged);'),
      );
      expect(source, contains('await _states.close();'));
    });
  });
}
