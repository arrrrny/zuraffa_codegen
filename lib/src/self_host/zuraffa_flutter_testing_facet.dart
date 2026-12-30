part of 'zuraffa_flutter_testing.dart';

/// Emits the durable hydration-facet task (`HydrateFacet`, zuraffa_flutter#1709
/// / zik_zak#1208) and its test into `package:zuraffa_flutter`.
///
/// `HydrateFacet` is the durable orchestration half of a facet refresh: the
/// app supplies a [HydrateFacetRefresher] for one facet and the task gives it a
/// durable identity (`facetId` + `configVersion` + optional `refreshKey`),
/// persisted input/output and a retry policy, so an E2E can dispatch the
/// refresh and await it with
/// `ZfaE2eDriver.waitForTaskIdle(taskName: 'HydrateFacet')`. The
/// family-specific projection stays in the app's refresher — the same seam
/// `dart_web_scraper`'s hydration engine uses.
extension ZuraffaFlutterTestingFacet on ZuraffaFlutterTestingEmitter {
  /// The emitted durable facet library.
  String _facetFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [Directive.import('package:zuraffa_core/zuraffa_core.dart')],
      [
        _facetRefresherTypeDef(),
        _facetRequestClass(),
        _facetSummaryClass(),
        _facetTaskClass(),
      ],
    ),
  );

  TypeDef _facetRefresherTypeDef() => TypeDef((t) {
    t
      ..name = 'HydrateFacetRefresher'
      ..docs.addAll([
        '/// Refreshes one facet and answers the run summary.',
        '///',
        '/// The family-specific half of a hydration: the app decides what a',
        '/// facet refresh reads and writes; [HydrateFacet] supplies the',
        '/// durable identity, persisted I/O and retry around it.',
      ])
      ..definition = FunctionType((f) {
        f
          ..returnType = refer(
            'Future<Result<HydrateFacetSummary, AppFailure>>',
          )
          ..requiredParameters.addAll([
            refer('HydrateFacetRequest'),
            refer('ZfaPhaseRuntime'),
          ]);
      });
  });

  Class _facetRequestClass() => _finalClass(
    'HydrateFacetRequest',
    docs: [
      '/// The durable input of one facet refresh: which facet, at which',
      '/// config version, and an optional refresh key to distinguish two',
      '/// refreshes of the same facet+version.',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('facetId', required: true),
          _thisNamed('configVersion', required: true),
        ],
        optional: [_thisNamed('refreshKey')],
      ),
    ],
    fields: [
      _field(
        'facetId',
        'String',
        docs: ['/// The facet\'s stable identity, e.g. `price`.'],
      ),
      _field(
        'configVersion',
        'int',
        docs: ['/// The config version the refresh targets.'],
      ),
      _field(
        'refreshKey',
        'String?',
        docs: ['/// Optional discriminator between same-input refreshes.'],
      ),
    ],
  );

  Class _facetSummaryClass() => _finalClass(
    'HydrateFacetSummary',
    docs: [
      '/// The durable output of one facet refresh: what was refreshed and',
      '/// how long it took.',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('facetId', required: true),
          _thisNamed('refreshedCount', required: true),
          _thisNamed('elapsedMillis', required: true),
          _thisNamed('ok', required: true),
        ],
      ),
    ],
    fields: [
      _field('facetId', 'String', docs: ['/// The refreshed facet.']),
      _field(
        'refreshedCount',
        'int',
        docs: ['/// How many rows the refresh covered.'],
      ),
      _field(
        'elapsedMillis',
        'int',
        docs: ['/// The refresh\'s wall cost, for observability.'],
      ),
      _field(
        'ok',
        'bool',
        docs: ['/// Whether the refresh completed without failure.'],
      ),
    ],
  );

  Class _facetTaskClass() => Class((c) {
    c
      ..name = 'HydrateFacet'
      ..modifier = ClassModifier.final$
      ..annotations.add(
        refer('ZfaDurableTask').call([], {
          'name': literalString('HydrateFacet'),
          'version': literal(1),
        }),
      )
      ..docs.addAll([
        '/// The durable hydration-facet refresh task (zuraffa_flutter#1709).',
        '///',
        '/// Builds a `ZfaTask` named `HydrateFacet` whose identity is the',
        '/// facet, config version, and the optional refresh key, so a refresh',
        '/// is persisted, retried and resumed by the task runner and',
        '/// awaitable via',
        '/// `ZfaE2eDriver.waitForTaskIdle(taskName: \'HydrateFacet\')`.',
      ]);
    c.constructors.add(
      _constructor(
        constant: true,
        optional: [_thisNamed('refresher', required: true)],
      ),
    );
    c.fields.addAll([
      _field(
        'refresher',
        'HydrateFacetRefresher',
        docs: ['/// The family-specific refresh half.'],
      ),
    ]);
    c.methods.add(
      _method(
        'build',
        returns: 'ZfaTask<HydrateFacetRequest, HydrateFacetSummary>',
        required: [_positional('request', 'HydrateFacetRequest')],
        docs: ['/// Builds the durable task for [request].'],
        body: r'''
    Map<String, Object?> encodeRequest(HydrateFacetRequest i) => <String, Object?>{
          'facetId': i.facetId,
          'configVersion': i.configVersion,
          if (i.refreshKey != null) 'refreshKey': i.refreshKey,
        };
    HydrateFacetRequest decodeRequest(Map<String, Object?> w) {
      final facetId = w['facetId'];
      if (facetId is! String) {
        throw FormatException(
          'facetId must be a String, was ${w['facetId']?.runtimeType}',
        );
      }
      final configVersion = w['configVersion'];
      if (configVersion is! int) {
        throw FormatException(
          'configVersion must be an int, was ${w['configVersion']?.runtimeType}',
        );
      }
      final rawRefreshKey = w['refreshKey'];
      final refreshKey = rawRefreshKey is String ? rawRefreshKey : null;
      if (rawRefreshKey != null && refreshKey == null) {
        throw FormatException(
          'refreshKey must be a String or null, was ${rawRefreshKey.runtimeType}',
        );
      }
      return HydrateFacetRequest(
        facetId: facetId,
        configVersion: configVersion,
        refreshKey: refreshKey,
      );
    }
    Map<String, Object?> encodeSummary(HydrateFacetSummary o) => <String, Object?>{
          'facetId': o.facetId,
          'refreshedCount': o.refreshedCount,
          'elapsedMillis': o.elapsedMillis,
          'ok': o.ok,
        };
    HydrateFacetSummary decodeSummary(Map<String, Object?> w) {
      final facetId = w['facetId'];
      if (facetId is! String) {
        throw FormatException(
          'facetId must be a String, was ${w['facetId']?.runtimeType}',
        );
      }
      final refreshedCount = w['refreshedCount'];
      if (refreshedCount is! int) {
        throw FormatException(
          'refreshedCount must be an int, was ${w['refreshedCount']?.runtimeType}',
        );
      }
      final elapsedMillis = w['elapsedMillis'];
      if (elapsedMillis is! int) {
        throw FormatException(
          'elapsedMillis must be an int, was ${w['elapsedMillis']?.runtimeType}',
        );
      }
      final ok = w['ok'];
      if (ok is! bool) {
        throw FormatException('ok must be a bool, was ${ok.runtimeType}');
      }
      return HydrateFacetSummary(
        facetId: facetId,
        refreshedCount: refreshedCount,
        elapsedMillis: elapsedMillis,
        ok: ok,
      );
    }
    final phase = ZfaTaskPhase<HydrateFacetRequest, HydrateFacetSummary>(
      name: 'refresh',
      decodeInput: decodeRequest,
      encodeInput: encodeRequest,
      decodeOutput: decodeSummary,
      encodeOutput: encodeSummary,
      execute: (input, runtime) => refresher(input, runtime),
    );
    return ZfaTask<HydrateFacetRequest, HydrateFacetSummary>(
      name: 'HydrateFacet',
      version: 1,
      input: request,
      extractIdentity: (input) => <String, Object?>{
        'facetId': input.facetId,
        'configVersion': input.configVersion,
        if (input.refreshKey != null) 'refreshKey': input.refreshKey,
      },
      encodeInitialInput: encodeRequest,
      decodeFinalOutput: decodeSummary,
      phases: <ZfaTaskPhase<Object?, Object?>>[phase],
    );''',
      ),
    );
  });

  /// The emitted test: the durable definition is correct and deterministic —
  /// name, version, identity, and an encode/decode round trip — without
  /// standing up the task runner.
  String _facetTestFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('package:flutter_test/flutter_test.dart'),
        Directive.import('package:zuraffa_core/zuraffa_core.dart'),
        Directive.import(
          'package:zuraffa_flutter/zuraffa_flutter_testing.dart',
        ),
      ],
      [
        Method((m) {
          m
            ..name = 'main'
            ..returns = refer('void');
          m.body = Code(r'''
  group('HydrateFacet', () {
    test('builds a durable HydrateFacet task with facet identity', () {
      final facet = HydrateFacet(
        refresher: (request, runtime) async => Ok(
          HydrateFacetSummary(
            facetId: request.facetId,
            refreshedCount: 1,
            elapsedMillis: 0,
            ok: true,
          ),
        ),
      );
      final request = HydrateFacetRequest(
        facetId: 'price',
        configVersion: 3,
      );
      final task = facet.build(request);
      expect(task.name, 'HydrateFacet');
      expect(task.version, 1);
      expect(task.taskId, contains('price'));
      expect(task.taskId, contains('v1'));
      expect(
        task.encodeInitialInput(request),
        containsPair('facetId', 'price'),
      );
      expect(
        task.extractIdentity(request),
        equals(<String, Object?>{'facetId': 'price', 'configVersion': 3}),
      );
    });

    test('the summary round-trips through the phase wire', () {
      final facet = HydrateFacet(
        refresher: (request, runtime) async => Ok(
          HydrateFacetSummary(
            facetId: request.facetId,
            refreshedCount: 7,
            elapsedMillis: 12,
            ok: true,
          ),
        ),
      );
      final request = HydrateFacetRequest(
        facetId: 'listing',
        configVersion: 1,
        refreshKey: 'k1',
      );
      final task = facet.build(request);
      final phase = task.phases.first; // ZfaTaskPhase<Object?, Object?> (erased)
      final encoded = phase.encodeOutput(
        HydrateFacetSummary(
          facetId: 'listing',
          refreshedCount: 7,
          elapsedMillis: 12,
          ok: true,
        ),
      );
      expect(encoded['refreshedCount'], 7);
      expect(
        (phase.decodeOutput(encoded) as HydrateFacetSummary).refreshedCount,
        7,
      );
      expect(
        (phase.decodeInput(phase.encodeInput(request)) as HydrateFacetRequest)
            .refreshKey,
        'k1',
      );
    });

    test('the identity carries refreshKey when the request has one', () {
      final facet = HydrateFacet(
        refresher: (request, runtime) async => Ok(
          HydrateFacetSummary(
            facetId: request.facetId,
            refreshedCount: 1,
            elapsedMillis: 0,
            ok: true,
          ),
        ),
      );
      final request = HydrateFacetRequest(
        facetId: 'price',
        configVersion: 3,
        refreshKey: 'k1',
      );
      final task = facet.build(request);
      expect(
        task.extractIdentity(request),
        equals(<String, Object?>{
          'facetId': 'price',
          'configVersion': 3,
          'refreshKey': 'k1',
        }),
      );
      final other = HydrateFacetRequest(
        facetId: 'price',
        configVersion: 3,
        refreshKey: 'k2',
      );
      expect(
        task.extractIdentity(other),
        isNot(equals(task.extractIdentity(request))),
      );
    });

    test('the phase wire rejects malformed maps with FormatException', () {
      final facet = HydrateFacet(
        refresher: (request, runtime) async => Ok(
          HydrateFacetSummary(
            facetId: request.facetId,
            refreshedCount: 1,
            elapsedMillis: 0,
            ok: true,
          ),
        ),
      );
      final task = facet.build(
        HydrateFacetRequest(facetId: 'price', configVersion: 3),
      );
      final phase = task.phases.first;
      expect(
        () => phase.decodeInput({'facetId': 42, 'configVersion': 1}),
        throwsFormatException,
      );
      expect(
        () => phase.decodeInput({'configVersion': 1}),
        throwsFormatException,
      );
      expect(
        () => phase.decodeInput({'facetId': 'price', 'configVersion': '1'}),
        throwsFormatException,
      );
      expect(
        () => phase.decodeInput(
          {'facetId': 'price', 'configVersion': 1, 'refreshKey': 123},
        ),
        throwsFormatException,
      );
      expect(
        () => phase.decodeOutput({
          'facetId': 'price',
          'refreshedCount': '1',
          'elapsedMillis': 0,
          'ok': true,
        }),
        throwsFormatException,
      );
      expect(
        () => phase.decodeOutput({
          'facetId': 'price',
          'refreshedCount': 1,
          'elapsedMillis': 0,
        }),
        throwsFormatException,
      );
      // valid maps still round-trip (negative control)
      final rt = phase.decodeInput(
        phase.encodeInput(
          HydrateFacetRequest(
            facetId: 'listing',
            configVersion: 1,
            refreshKey: 'k1',
          ),
        ),
      ) as HydrateFacetRequest;
      expect(rt.refreshKey, 'k1');
    });
  });
''');
        }),
      ],
    ),
  );
}
