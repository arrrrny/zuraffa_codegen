/// The `WalCorruption` failure emitter (split out of `PersistenceFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_config.dart';

extension PersistenceWalCorruptionEmitters on PersistenceFactoryTarget {
  /// The typed failure a corrupt segment line raises (issue #418): a torn
  /// tail is reported, never silently skipped.
  Class walCorruption() => Class(
    (b) => b
      ..name = 'WalCorruption'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('Exception'))
      ..docs.add(
        '/// A segment line that is not a decodable record.\n'
        '///\n'
        '/// [tornTail] is true when the offending line is the last one: a '
        'crash mid-append leaves a half-written record there, which is a '
        'different story from corruption in the middle of the log.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'collection'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = 'lineNumber'
            ..modifier = FieldModifier.final$
            ..type = refer('int'),
        ),
        Field(
          (f) => f
            ..name = 'line'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = 'tornTail'
            ..modifier = FieldModifier.final$
            ..type = refer('bool'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'lineNumber'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'line'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'tornTail'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toString'
            ..returns = refer('String')
            ..annotations.add(refer('override'))
            ..body = Code(
              "return 'WalCorruption(\$collection, line \$lineNumber'\n"
              "    '\${tornTail ? ', torn tail' : ''}): \$line';",
            ),
        ),
      ),
  );
}
