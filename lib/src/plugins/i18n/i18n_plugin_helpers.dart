part of 'i18n_plugin.dart';

extension _I18nPluginHelpers on I18nPlugin {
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
