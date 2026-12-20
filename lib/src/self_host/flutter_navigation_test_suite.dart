/// The root `zuraffa_flutter` navigation test suite (issue #769).
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';
import 'flutter_navigation_test_core.dart';
import 'flutter_navigation_test_routing.dart';

Library navigationTestLibrary() => Library(
  (b) => b
    ..directives.addAll([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:flutter_test/flutter_test.dart'),
      // `zuraffa_flutter` re-exports the kernel surface the test uses, so a
      // second import of `zuraffa` is an unnecessary_import under
      // `--fatal-infos`.
      Directive.import('package:zuraffa_flutter/zuraffa_flutter.dart'),
    ])
    ..body.addAll([
      Method(
        (m) => m
          ..name = 'main'
          ..returns = refer('void')
          ..body = const Code(_navigationTestBody),
      ),
      Class(
        (b) => b
          ..name = '_Refresh'
          ..modifier = ClassModifier.final$
          ..extend = refer('ChangeNotifier')
          ..docs.addAll([
            '/// A notifier the test can fire from outside the delegate.',
          ])
          ..methods.add(
            navMethod(
              'trigger',
              returns: refer('void'),
              body: const Code('notifyListeners();'),
            ),
          ),
      ),
      Class(
        (b) => b
          ..name = '_Counter'
          ..modifier = ClassModifier.final$
          ..extend = navFlutter('StatefulWidget')
          ..docs.addAll([
            '/// A stateful tab body: its count survives a tab switch only when',
            '/// the tab\'s navigator stays alive.',
          ])
          ..constructors.add(
            Constructor(
              (c) => c
                ..constant = true
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'label'
                      ..named = true
                      ..required = true
                      ..toThis = true,
                  ),
                ),
            ),
          )
          ..fields.add(navField('label', refer('String')))
          ..methods.add(
            navMethod(
              'createState',
              returns: refer('State<_Counter>'),
              override: true,
              body: const Code('return _CounterState();'),
            ),
          ),
      ),
      Class(
        (b) => b
          ..name = '_CounterState'
          ..modifier = ClassModifier.final$
          ..extend = navType('State', [refer('_Counter')])
          ..fields.add(
            navField(
              '_count',
              refer('int'),
              assignment: const Code('0'),
              finalField: false,
            ),
          )
          ..methods.add(
            navMethod(
              'build',
              returns: navFlutter('Widget'),
              required: [navParam('context', navFlutter('BuildContext'))],
              override: true,
              body: const Code(
                'return Column(\n'
                '  children: <Widget>[\n'
                "    Text('\${widget.label}:\$_count'),\n"
                '    GestureDetector(\n'
                '      onTap: () => setState(() => _count++),\n'
                "      child: const Text('increment'),\n"
                '    ),\n'
                '  ],\n'
                ');',
              ),
            ),
          ),
      ),
    ]),
);

/// The delegate half of the suite: the pattern, parser, buffer and delegate
/// navigation contracts, followed by the routing half from
/// [navigationTestRoutingBody].
const String _navigationTestBody =
    '$navigationTestCoreBody$navigationTestRoutingBody';
