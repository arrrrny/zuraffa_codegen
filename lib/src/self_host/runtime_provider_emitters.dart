/// The provider-emitter half of the Layer 3 runtime-axis factory
/// (issue #789): the market context, app version gate, flight recorder
/// and compute pool providers, kept in a part of the same library so
/// both halves share the one set of code_builder helpers.
part of 'runtime_factory.dart';

// ---------------------------------------------------------------------------
// App version gate
// ---------------------------------------------------------------------------

/// The version-gate provider: remote policy source plus cache.
Library _appVersionGateLibrary() => _library(
  [
    Directive.import('dart:convert'),
    Directive.import('dart:io'),
    Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
    _runtimeImport,
  ],
  [
    _class(
      'AppVersionGateProvider',
      modifier: ClassModifier.final$,
      implement: [_zfa('AppVersionPolicySource')],
      docs: [
        '/// The remote source and the cold-start cache of',
        '/// [AppVersionGateService].',
        '///',
        '/// [fetch] is the app\'s transport for the version policy; [file]',
        '/// keeps the last good policy so the gate still blocks a deprecated',
        '/// client on a cold start without a link.',
      ],
      constructors: [
        Constructor((c) {
          c.optionalParameters.addAll([
            _namedToThis('fetchPolicy'),
            _namedToThis('file'),
          ]);
        }),
      ],
      fields: [
        _field(
          'fetchPolicy',
          _function(
            _type('Future', [
              _zfa('Result', [
                _nullable(_zfa('ZfaAppVersionPolicy')),
                _zfa('AppFailure'),
              ]),
            ]),
            const [],
          ),
        ),
        _field('file', _type('File')),
        Field(
          (f) => f
            ..name = '_tempSeq'
            ..type = refer('int')
            ..static = true
            ..assignment = Code('0'),
        ),
        Field(
          (f) => f
            ..name = '_isolateTag'
            ..modifier = FieldModifier.final$
            ..static = true
            ..type = refer('int')
            ..assignment = Code('identityHashCode(Object())'),
        ),
      ],
      methods: [
        _method(
          'fetch',
          returns: _type('Future', [
            _zfa('Result', [
              _nullable(_zfa('ZfaAppVersionPolicy')),
              _zfa('AppFailure'),
            ]),
          ]),
          override: true,
          body: Code('return fetchPolicy();'),
        ),
        _method(
          'read',
          returns: _nullable(_zfa('ZfaAppVersionPolicy')),
          body: Code(
            '\nif (!file.existsSync()) return null;\ntry {\nfinal decoded = jsonDecode(file.readAsStringSync());\nif (decoded is! Map<String, Object?>) return null;\nfinal parsed = ZfaAppVersionPolicy.fromWire(decoded);\nreturn parsed is BoundaryOk<ZfaAppVersionPolicy> ? parsed.value : null;\n} on FileSystemException {\nreturn null;\n} on FormatException {\nreturn null;\n}',
          ),
        ),
        _method(
          'write',
          returns: refer('void'),
          required: [_param('policy', _zfa('ZfaAppVersionPolicy'))],
          body: Code(r'''
file.parent.createSync(recursive: true);
final temp = File('${file.parent.path}/.zfa-$pid-$_isolateTag-${_tempSeq++}.tmp');
try {
temp.writeAsStringSync(jsonEncode(policy.toWire()));
temp.renameSync(file.path);
} finally {
if (temp.existsSync()) {
try {
temp.deleteSync();
} on FileSystemException {
// Cleanup is best effort: never mask the write/rename failure.
}
}
}'''),
        ),
      ],
    ),
  ],
);

// ---------------------------------------------------------------------------
// Flight recorder
// ---------------------------------------------------------------------------

/// The flight-recorder provider: the disk archive and the bundle export.
Library _flightRecorderLibrary() => _library(
  [
    Directive.import('dart:convert'),
    Directive.import('dart:io'),
    Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
    _durableImport,
    _runtimeImport,
  ],
  [
    _class(
      'FileFlightRecorderArchive',
      modifier: ClassModifier.final$,
      implement: [_durable('ZfaFlightRecorderArchive')],
      docs: [
        '/// A JSONL [ZfaFlightRecorderArchive] on disk.',
        '///',
        '/// One record per line, oldest first, bounded by [maxBytes]: a write',
        '/// keeps the newest records that fit, so the recorder\'s entry cap',
        '/// and this byte cap bound the file together. A line that no longer',
        '/// decodes is skipped on read rather than dropping the archive.',
      ],
      constructors: [
        Constructor((c) {
          c.optionalParameters.addAll([
            _namedToThis('file'),
            _namedToThisWithDefault('maxBytes', Code('4 * 1024 * 1024')),
          ]);
        }),
      ],
      fields: [
        _field('file', _type('File')),
        _field('maxBytes', refer('int')),
        Field(
          (f) => f
            ..name = '_tempSeq'
            ..type = refer('int')
            ..static = true
            ..assignment = Code('0'),
        ),
        Field(
          (f) => f
            ..name = '_isolateTag'
            ..modifier = FieldModifier.final$
            ..static = true
            ..type = refer('int')
            ..assignment = Code('identityHashCode(Object())'),
        ),
      ],
      methods: [
        _method(
          'read',
          returns: _type('List', [_durable('ZfaFlightRecord')]),
          override: true,
          body: Code(
            '\nif (!file.existsSync()) return const <ZfaFlightRecord>[];\ntry {\nfinal records = <ZfaFlightRecord>[];\nfor (final line in file.readAsLinesSync()) {\nif (line.trim().isEmpty) continue;\ntry {\n  final decoded = jsonDecode(line);\n  if (decoded is! Map<String, Object?>) continue;\n  final parsed = ZfaFlightRecord.fromWire(decoded);\n  if (parsed is BoundaryOk<ZfaFlightRecord>) records.add(parsed.value);\n} on FormatException {\n  continue;\n}\n}\nreturn records;\n} on FileSystemException {\nreturn const <ZfaFlightRecord>[];\n}',
          ),
        ),
        _method(
          'write',
          returns: refer('void'),
          required: [
            _param('records', _type('List', [_durable('ZfaFlightRecord')])),
          ],
          override: true,
          body: Code(r'''
final kept = <String>[];
var total = 0;
for (final record in records.reversed) {
final line = jsonEncode(record.toWire());
final bytes = utf8.encode(line).length + 1;
if (kept.isNotEmpty && total + bytes > maxBytes) break;
kept.add(line);
total += bytes;
}
final content = kept.reversed.join('\n');
file.parent.createSync(recursive: true);
final temp = File('${file.parent.path}/.zfa-$pid-$_isolateTag-${_tempSeq++}.tmp');
try {
temp.writeAsStringSync(content.isEmpty ? '' : '$content\n');
temp.renameSync(file.path);
} finally {
if (temp.existsSync()) {
try {
temp.deleteSync();
} on FileSystemException {
// Cleanup is best effort: never mask the write/rename failure.
}
}
}'''),
        ),
        _method(
          'clear',
          returns: refer('void'),
          override: true,
          body: Code('if (file.existsSync()) file.deleteSync();'),
        ),
      ],
    ),
    _class(
      'ZfaFlightRecorderProvider',
      modifier: ClassModifier.final$,
      docs: [
        '/// Owns a [ZfaFlightRecorder] over a [FileFlightRecorderArchive] and',
        '/// exports incident bundles as `.zfa.trace.json` artifacts.',
      ],
      constructors: [
        Constructor((c) {
          c.optionalParameters.addAll([
            _named('clock', _zfa('ZfaClock')),
            _namedToThis('directory'),
            _namedWithDefault('maxEntries', refer('int'), Code('256')),
            _namedWithDefault('maxBytes', refer('int'), Code('1024 * 1024')),
            _namedWithDefault(
              'archiveMaxBytes',
              refer('int'),
              Code('4 * 1024 * 1024'),
            ),
          ]);
          c.initializers.add(
            Code(r'''
_recorder = ZfaFlightRecorder(
clock: clock,
maxEntries: maxEntries,
maxBytes: maxBytes,
archive: FileFlightRecorderArchive(
  file: File('${directory.path}/zfa_flight_records.jsonl'),
  maxBytes: archiveMaxBytes,
),
)'''),
          );
        }),
      ],
      fields: [
        _field('directory', _type('Directory')),
        _field('_recorder', _durable('ZfaFlightRecorder')),
      ],
      methods: [
        _getter(
          'recorder',
          _durable('ZfaFlightRecorder'),
          Code('return _recorder;'),
        ),
        _method(
          'exportBundle',
          returns: _type('File'),
          named: [
            _named('appVersion', refer('String')),
            _namedParam('bootId', _nullable(refer('String'))),
            _namedParam('failure', _nullable(_zfa('AppFailure'))),
          ],
          body: Code(r'''
final bundle = _recorder.export(
appVersion: appVersion,
bootId: bootId,
failure: failure,
);
directory.createSync(recursive: true);
final stamp = bundle.createdAt.millisecondsSinceEpoch;
var file = File('${directory.path}/zfa-$stamp.zfa.trace.json');
var suffix = 1;
while (true) {
try {
file.createSync(exclusive: true);
break;
} on PathExistsException {
file = File('${directory.path}/zfa-$stamp-$suffix.zfa.trace.json');
suffix++;
}
}
file.writeAsStringSync(bundle.toTraceJson());
return file;'''),
          docs: [
            '/// Freezes the ring into a bundle and writes it beside the',
            '/// archive.',
            '///',
            '/// Returns the artifact file. Its name carries the export',
            '/// instant, and an occupied name gains a numeric suffix, so two',
            '/// exports never overwrite each other.',
          ],
        ),
      ],
    ),
  ],
);

// ---------------------------------------------------------------------------
// Market context
// ---------------------------------------------------------------------------

/// The market provider: one signal, one fan-out.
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
