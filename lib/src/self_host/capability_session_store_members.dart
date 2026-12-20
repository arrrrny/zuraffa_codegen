/// Localization and session members of the Layer 3 capability providers
/// (split out of `CapabilityFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/capability_emit_support.dart';

part 'capability_persisted_session_members.dart';

extension CapabilitySessionStoreMembers on ClassBuilder {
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
            ..initializers.add(
              Code('_messages = <String, String>{...messages}'),
            ),
        ),
      )
      ..methods.addAll([
        capabilityMethod(
          'activeLocale',
          "return 'en';",
          returnType: 'String',
          getter: true,
        ),
        capabilityMethod(
          'defaultLocale',
          "return 'en';",
          returnType: 'String',
          getter: true,
          override: false,
        ),
        capabilityMethod(
          'fallbackChain',
          // I18nService.fallbackChainFor's derivation, written out: that static
          // landed in zuraffa_core 8.0.0-dev.41, and this source still has to
          // compile on the 8.0.0-dev.40 line the repo locks.
          'final subtags = activeLocale.split(\'-\');\n'
              'final language = subtags.first;\n'
              'String? script;\n'
              'String? region;\n'
              'for (final subtag in subtags.skip(1)) {\n'
              '  if (script == null && subtag.length == 4) {\n'
              '    script = subtag;\n'
              '  } else if (region == null &&\n'
              '      (subtag.length == 2 || subtag.length == 3)) {\n'
              '    region = subtag;\n'
              '  } else {\n'
              '    break;\n'
              '  }\n'
              '}\n'
              'final chain = <String>[];\n'
              'void add(String tag) {\n'
              '  if (tag.isNotEmpty && !chain.contains(tag)) chain.add(tag);\n'
              '}\n'
              'if (script != null && region != null) {\n'
              '  add(\'\$language-\$script-\$region\');\n'
              '  add(\'\$language-\$region\');\n'
              '} else if (script != null) {\n'
              '  add(\'\$language-\$script\');\n'
              '} else if (region != null) {\n'
              '  add(\'\$language-\$region\');\n'
              '}\n'
              'add(language);\n'
              'add(defaultLocale);\n'
              'return chain;',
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
_overlayUpdates.add(Map<String, String>.unmodifiable(messages));''',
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
      ]);
  }

  /// Configures the members of CapabilityProvider.inMemorySession.
  void configureInMemorySession() {
    final b = this;
    b
      ..fields.add(
        Field(
          (f) => f
            ..name = '_tokens'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..initializers.add(
              refer('_tokens').assign(literalMap(<String, Object?>{})).code,
            ),
        ),
      )
      ..methods.addAll(capabilitySessionMethods());
  }
}
