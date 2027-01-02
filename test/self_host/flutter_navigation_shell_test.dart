import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart'
    show ClassDeclaration, MethodDeclaration;
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_shell.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The emitted `ZfaRouteInformationProvider` class, for structural assertions
/// on the emitted provider logic (issue #2109).
ClassDeclaration _providerClass(String source) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  for (final d in unit.declarations) {
    if (d is ClassDeclaration &&
        d.namePart.typeName.lexeme == 'ZfaRouteInformationProvider') {
      return d;
    }
  }
  throw StateError('ZfaRouteInformationProvider not found in emission');
}

/// One method's source on the emitted provider, so assertions target the real
/// emitted method body and not a substring of a neighbouring one.
String _methodSource(ClassDeclaration provider, String name) {
  for (final m in provider.body.members) {
    if (m is MethodDeclaration && m.name.lexeme == name) {
      return m.toSource();
    }
  }
  throw StateError('$name() not found on ZfaRouteInformationProvider');
}

/// The tab shell, provider and app router emitted into zuraffa_flutter
/// (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], flutterNavigationShellBody()),
  );

  group('flutterNavigationShellBody', () {
    test('emits the tab shell, the provider and the app router', () {
      final source = emit();
      expect(source, contains('final class ZfaTabShellNavigator'));
      expect(source, contains('final class ZfaRouteInformationProvider'));
      expect(source, contains('final class ZfaAppRouter'));
    });

    test(
      'the shell keeps one navigator key per tab behind an IndexedStack',
      () {
        final source = emit();
        expect(source, contains('IndexedStack('));
        expect(
          source,
          contains('Map<String, GlobalKey<NavigatorState>> navigatorKeys'),
        );
      },
    );

    test('each tab branch builds from its own resolved state', () {
      final source = emit();
      expect(source, contains('this.branchStates = const <ZfaRouteState>[],'));
      expect(source, contains('branchStates[branch]'));
    });

    test(
      'the app router exposes the RouterConfig the delegate mounts through',
      () {
        final source = emit();
        expect(source, contains('RouterConfig<ZfaRouteState>'));
        expect(source, contains('final ZfaRouterDelegate routerDelegate;'));
        expect(
          source,
          contains('final ZfaRouteInformationParser routeInformationParser;'),
        );
        expect(source, contains('final ZfaNavigationPort navigationPort;'));
      },
    );

    test('the provider never throws on a malformed initial location', () {
      expect(emit(), contains('Uri.tryParse(initialLocation) ?? Uri()'));
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });

  group('ZfaRouteInformationProvider deduplication (#2109 counter / #2777 tab keep-alive)', () {
    late String source;
    late ClassDeclaration provider;

    setUp(() {
      source = emit();
      provider = _providerClass(source);
    });

    test('the dedup notifies a single repeat and silences only a SUSTAINED loop (#2777)', () {
      final m = _methodSource(provider, 'routerReportsNewRouteInformation');
      // The counter exists and the silent early-return is INSIDE the count
      // guard, so a single redundant repeat (e.g. a tab switch back when
      // the epoch did not bump) falls through to notify. The old #2109
      // drop-all returned unconditionally and lost tab state.
      expect(m, contains('_sameRun++'));
      expect(m, contains('if (_sameRun > 3)'));
      final iInc = m.indexOf('_sameRun++');
      final iGuard = m.indexOf('if (_sameRun > 3)');
      final iSilentRet = m.indexOf('return;', iGuard);
      final iNotify = m.indexOf('_notifier.value++;');
      expect(iInc, greaterThan(-1), reason: 'counter present');
      expect(iGuard, greaterThan(iInc), reason: 'count guard after increment');
      expect(
        iSilentRet,
        greaterThan(iGuard),
        reason: 'silent return is inside the count guard',
      );
      expect(
        iNotify,
        greaterThan(iSilentRet),
        reason: 'notify is the fallthrough after the guard',
      );
    });

    test(
      'a redundant repeat still compares epoch once and notifies on any change',
      () {
        final m = _methodSource(provider, 'routerReportsNewRouteInformation');
        expect(m, contains('final epoch = _epochSource?.call();'));
        expect(m, contains('epoch != null'));
        expect(m, contains('epoch == _lastEpoch'));
        expect(m, isNot(contains('epochSource() ==')));
        expect(m, isNot(contains('last.uri.query')));
        // On a non-redundant (epoch bump / uri/state change) the counter
        // resets and the fallthrough notifies.
        expect(m, contains('_sameRun = 1;'));
      },
    );

    test('setRouteInformation notifies unconditionally, records state first, resets the counter', () {
      final s = _methodSource(provider, 'setRouteInformation');
      expect(s, contains('_lastReported = routeInformation;'));
      expect(s, contains('_lastEpoch = _epochSource?.call();'));
      expect(s, contains('_sameRun = 0;'));
      expect(s, contains('_notifier.value++;'));
      expect(s, isNot(contains('if ('))); // straight line: always notifies
      expect(s, isNot(contains('return;')));
      // State recorded before the notify.
      expect(
        s.indexOf('_lastReported'),
        lessThan(s.indexOf('_notifier.value++;')),
      );
      expect(
        s.indexOf('_lastEpoch'),
        lessThan(s.indexOf('_notifier.value++;')),
      );
    });
  });
}
