/// Localization members of the Layer 3 capability providers
/// (split out of `CapabilitySessionStoreMembers`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/capability_emit_support.dart';

extension CapabilityLocalizationMembers on ClassBuilder {
  /// Configures the members of CapabilityProvider.mapI18n.
  void configureMapI18n() {
    final b = this;
    b
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_messages'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, String>'),
        ),
        Field(
          (f) => f
            ..name = 'activeLocale'
            ..modifier = FieldModifier.final$
            ..type = refer('String')
            ..annotations.add(refer('override')),
        ),
        Field(
          (f) => f
            ..name = 'defaultLocale'
            ..modifier = FieldModifier.final$
            ..type = refer('String')
            ..annotations.add(refer('override')),
        ),
        Field(
          (f) => f
            ..name = '_overlayUpdates'
            ..modifier = FieldModifier.final$
            ..type = refer('StreamController<Map<String, String>>')
            ..assignment = Code(
              'StreamController<Map<String, String>>.broadcast()',
            ),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'messages'
                  ..type = refer('Map<String, String>'),
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'activeLocale'
                  ..type = refer('String')
                  ..named = true
                  ..defaultTo = Code("'en'"),
              ),
              Parameter(
                (p) => p
                  ..name = 'defaultLocale'
                  ..type = refer('String')
                  ..named = true
                  ..defaultTo = Code("'en'"),
              ),
            ])
            ..initializers.addAll([
              Code('_messages = <String, String>{...messages}'),
              Code('activeLocale = activeLocale'),
              Code('defaultLocale = defaultLocale'),
            ]),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          'fallbackChain',
          'return I18nService.fallbackChainFor(\n'
              '  activeLocale,\n'
              '  defaultLocale: defaultLocale,\n'
              ');',
          returnType: 'List<String>',
          getter: true,
          override: false,
        ),
        capabilityMethod(
          'overlayUpdates',
          r'return _overlayUpdates.stream;',
          returnType: 'Stream<Map<String, String>>',
          getter: true,
        ),
        capabilityMethod(
          't',
          r'return _interpolate(_messages[key] ?? key, params);',
          returnType: 'String',
          params: [(name: 'key', type: 'String')],
          optionalParams: [(name: 'params', type: 'Map<String, Object?>?')],
        ),
        capabilityMethod(
          'resolve',
          r'return _messages[key];',
          returnType: 'String?',
          params: [(name: 'key', type: 'String')],
          override: false,
        ),
        capabilityMethod(
          'plural',
          r'''final category = _pluralCategory(count);
final template = _messages['$key.$category'] ??
    _messages['$key.other'] ??
    _messages[key] ??
    key;
return _interpolate(
  template,
  <String, Object?>{...?params, 'count': count},
);''',
          returnType: 'String',
          params: [(name: 'key', type: 'String'), (name: 'count', type: 'num')],
          optionalParams: [(name: 'params', type: 'Map<String, Object?>?')],
          override: false,
        ),
        capabilityMethod(
          'applyOverlay',
          r'''_messages.addAll(messages);
if (!_overlayUpdates.isClosed) {
  _overlayUpdates.add(Map<String, String>.unmodifiable(messages));
}''',
          returnType: 'Future<void>',
          params: [(name: 'messages', type: 'Map<String, String>')],
          modifier: MethodModifier.async,
          override: false,
        ),
        capabilityMethod(
          '_interpolate',
          r'''var result = template;
for (final entry in (params ?? const <String, Object?>{}).entries) {
  result = result.replaceAll('{${entry.key}}', '${entry.value}');
}
return result;''',
          returnType: 'String',
          params: [
            (name: 'template', type: 'String'),
            (name: 'params', type: 'Map<String, Object?>?'),
          ],
          override: false,
        ),
        capabilityMethod(
          '_pluralCategory',
          r'''if (count == 1) return 'one';
return 'other';''',
          returnType: 'String',
          params: [(name: 'count', type: 'num')],
          override: false,
        ),
        capabilityMethod(
          'close',
          'return _overlayUpdates.close();',
          returnType: 'Future<void>',
          docs: ['/// Closes the [overlayUpdates] broadcast stream.'],
          override: false,
        ),
      ]);
  }
}
