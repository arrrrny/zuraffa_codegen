part of 'runtime_factory.dart';

Library _marketContextLibrary() => _library(
  [_runtimeImport, _durableImport],
  [
    _class(
      'ZfaMarketContextProvider',
      modifier: ClassModifier.final$,
      docs: [
        '/// Owns the active [ZfaMarketContext] and fans every change out to',
        '/// the market-aware runtime services.',
        '///',
        '/// The market is a [ZfaSignal], so a builder can watch it, while',
        '/// [update] is the one write path that also re-targets feature flags',
        '/// and the version gate and captures the change in the flight',
        '/// recorder.',
      ],
      constructors: [
        Constructor((c) {
          c.requiredParameters.add(_param('initial', _zfa('ZfaMarketContext')));
          c.optionalParameters.addAll([
            _namedToThis('featureFlags', required: false),
            _namedToThis('versionGate', required: false),
            _namedToThis('flightRecorder', required: false),
          ]);
          c.body = Block.of([
            refer('_market')
                .assign(
                  refer('ZfaSignal').newInstance(
                    [refer('this'), refer('initial')],
                    {},
                    [_zfa('ZfaMarketContext')],
                  ),
                )
                .statement,
            refer('_apply').call([refer('initial')]).statement,
          ]);
        }),
      ],
      fields: [
        _lateFinalField(
          '_market',
          _zfa('ZfaSignal', [_zfa('ZfaMarketContext')]),
        ),
        _field('featureFlags', _nullable(_zfa('FeatureFlagService'))),
        _field('versionGate', _nullable(_zfa('AppVersionGateService'))),
        _field('flightRecorder', _nullable(_durable('ZfaFlightRecorder'))),
      ],
      methods: [
        _getter(
          'market',
          _zfa('ZfaSignal', [_zfa('ZfaMarketContext')]),
          Code('return _market;'),
        ),
        _getter(
          'current',
          _zfa('ZfaMarketContext'),
          Code('return _market.value;'),
        ),
        _getter(
          'languageTag',
          refer('String'),
          Code('return current.languageTag;'),
        ),
        _getter(
          'countryCode',
          refer('String'),
          Code('return current.countryCode;'),
        ),
        _getter(
          'currencyCode',
          refer('String'),
          Code('return current.currencyCode;'),
        ),
        _getter(
          'timeZoneId',
          refer('String'),
          Code('return current.timeZoneId;'),
        ),
        _getter('isRtl', refer('bool'), Code('return current.isRtl;')),
        _method(
          'update',
          returns: refer('void'),
          required: [_param('next', _zfa('ZfaMarketContext'))],
          body: Block.of([
            refer('_market').property('value').assign(refer('next')).statement,
            refer('_apply').call([refer('next')]).statement,
          ]),
          docs: [
            '/// Makes [next] the active market and re-targets every bound',
            '/// service.',
          ],
        ),
        _method(
          '_apply',
          returns: refer('void'),
          required: [_param('next', _zfa('ZfaMarketContext'))],
          body: Block.of([
            refer('featureFlags')
                .nullSafeProperty('market')
                .assign(refer('next'))
                .statement,
            refer('versionGate')
                .nullSafeProperty('market')
                .assign(refer('next'))
                .statement,
            refer('flightRecorder')
                .nullSafeProperty('recordMarketContext')
                .call([refer('next')])
                .statement,
          ]),
        ),
      ],
    ),
  ],
);

// ---------------------------------------------------------------------------
