part of 'i18n_plugin.dart';

/// The private helper-method tail of [I18nPlugin] (the message-body,
/// constructor and locale-accessor builders), split out so the module
/// stays under the 500-line ceiling. The public plugin surface
/// (validate/plan/verify/stringsInterface/appStringsClass/emit*) stays
/// in the parent.
extension I18nPluginHelpers on I18nPlugin {
  /// The `<App>Strings` constructor: the `owner` scoping the emitted signal's
  /// reactive island, plus an optional `activeLocale` seed.
  ///
  /// `ZfaSignal` is owner-keyed in the kernel — `ZfaSignal(owner, initial)` —
  /// so the owner is mandatory. It is a constructor PARAMETER rather than a
  /// `this` reference because a Dart initializer list cannot reference `this`;
  /// the kernel's own `ZfaController` / `ZfaDocument` take the same parameter
  /// for the same reason.
  Constructor _constructor() => Constructor(
    (c) => c
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'owner'
            // `required` alone emits inside the named group, and a redundant
            // `..named = true` here would be an equivalent mutant — the group
            // braces come from `activeLocale`'s `named` flag, so flipping
            // `owner`'s changes no output and the strict gate cannot kill it.
            ..required = true
            ..type = refer('Object'),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'activeLocale'
            ..named = true
            ..type = TypeReference(
              (b) => b
                ..symbol = 'ZfaSignal<String>'
                ..isNullable = true,
            ),
        ),
      )
      ..initializers.add(
        Code(
          'activeLocale = activeLocale ?? '
          'ZfaSignal<String>(owner, ${_dartSingleQuoted(spec.defaultLocale)})',
        ),
      ),
  );

  Method _localeGetter() => Method(
    (m) => m
      ..name = 'locale'
      ..type = MethodType.getter
      ..returns = refer('String')
      ..annotations.add(refer('override'))
      ..body = Code('return activeLocale.value;'),
  );

  Method _setLocale() => Method(
    (m) => m
      ..name = 'setLocale'
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'locale'
            ..type = refer('String'),
        ),
      )
      ..body = Code('activeLocale.value = locale;'),
  );
}
