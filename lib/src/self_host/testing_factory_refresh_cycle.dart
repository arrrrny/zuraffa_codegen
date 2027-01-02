part of 'testing_factory.dart';

extension _TestingFactoryRefreshCycle on TestingFactory {
  Class _refreshCycleProofClass() => Class(
    (b) => b
      ..name = 'RefreshCycleProof'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// Drives refresh cycles under a [ZfaVirtualClock] and records what',
        '/// fired.',
        '///',
        '/// No wall-clock wait is ever performed: [runCycle] advances simulated',
        '/// time by [interval], runs the cycle, and records the virtual instant',
        '/// it fired at.',
      ])
      ..fields.addAll([
        cb.Field(
          (f) => f
            ..name = 'clock'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaVirtualClock'),
        ),
        cb.Field(
          (f) => f
            ..name = 'interval'
            ..modifier = FieldModifier.final$
            ..type = refer('Duration'),
        ),
        cb.Field(
          (f) => f
            ..name = '_firedAtMillis'
            ..modifier = FieldModifier.final$
            ..type = refer('List<int>')
            ..assignment = Code('<int>[]'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'clock'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'interval'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'firedAtMillis'
            ..type = MethodType.getter
            ..returns = refer('List<int>')
            ..docs.add('/// The virtual instants a refresh fired at, in order.')
            ..body = Code('return List<int>.unmodifiable(_firedAtMillis);'),
        ),
        Method(
          (m) => m
            ..name = 'runCycle'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Advances one [interval], runs [onRefresh], and records the '
              'instant it fired at.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'onRefresh'
                  ..type = refer('Future<void> Function(ZfaClock clock)'),
              ),
            )
            ..body = Code(
              'clock.advance(interval);\n'
              'final firedAt = clock.nowMillis;\n'
              'await onRefresh(clock);\n'
              '_firedAtMillis.add(firedAt);',
            ),
        ),
        Method(
          (m) => m
            ..name = 'run'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Runs [cycles] refresh cycles under the virtual clock.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'cycles'
                  ..type = refer('int'),
              ),
              Parameter(
                (p) => p
                  ..name = 'onRefresh'
                  ..type = refer('Future<void> Function(ZfaClock clock)'),
              ),
            ])
            ..body = Code(
              'for (var i = 0; i < cycles; i++) {\n'
              '  await runCycle(onRefresh);\n'
              '}',
            ),
        ),
        Method(
          (m) => m
            ..name = 'expectFired'
            ..returns = refer('void')
            ..docs.add('/// Asserts exactly [count] refreshes fired.')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'count'
                  ..type = refer('int'),
              ),
            )
            ..body = Code(
              'if (_firedAtMillis.length != count) {\n'
              '  throw ZfaMisuseError(\n'
              "    'expected \$count refresh cycles, fired "
              "\${_firedAtMillis.length}',\n"
              "    fixHint: 'run the cycles before asserting the fired count',\n"
              '  );\n'
              '}',
            ),
        ),
      ]),
  );

  /// The restartable refresh cycle: kill a phase, restart, and prove fetch
  /// memoization plus publish idempotency.
  Class _refreshCycleScenarioClass() => Class(
    (b) => b
      ..name = 'RefreshCycleScenario'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// A restartable refresh cycle: each seller fetches its targets',
        '/// (memoized, so a committed fetch never repeats) and publishes each',
        '/// listing exactly once (idempotent, so a restart never republishes).',
        '///',
        '/// [killBefore] simulates the process dying mid-phase and [restart]',
        '/// re-runs the cycle over the same memo and idempotency sets, which is',
        '/// the refresh-cycle proof: a fetch phase that committed is not',
        '/// re-fetched, and a publish is not redone.',
      ])
      ..fields.addAll([
        _finalField('loadListings', 'Future<List<Object?>> Function()', [
          '/// Reads the listings the cycle refreshes.',
        ]),
        _finalField('publish', 'Future<void> Function(Object? listing)', [
          '/// Publishes one listing.',
        ]),
        _finalField('listingKey', 'String Function(Object? listing)', [
          '/// The stable key of a listing, used for the publish identity.',
        ]),
        _finalIntField('sellers', 'How many sellers run each cycle.'),
        _finalIntField(
          'targetsPerSeller',
          'How many listings each seller refreshes.',
        ),
        _mutableField('_fetched', 'Set<String>', '<String>{}'),
        _mutableField('_published', 'Set<String>', '<String>{}'),
        _mutableField('_fetchCounts', 'Map<int, int>', '<int, int>{}'),
        _mutableField('_publishCounts', 'Map<String, int>', '<String, int>{}'),
        _mutableField(
          '_killBefore',
          'Map<int, Set<String>>',
          '<int, Set<String>>{}',
        ),
        cb.Field(
          (f) => f
            ..name = '_restart'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'loadListings'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'publish'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'listingKey'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'sellers'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalNum(1).code,
              ),
              Parameter(
                (p) => p
                  ..name = 'targetsPerSeller'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalNum(1).code,
              ),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'killBefore'
            ..returns = refer('RefreshCycleScenario')
            ..docs.add(
              '/// Kills [seller]\'s [phase] on the first pass (`fetch` or '
              '`publish`), simulating the process dying mid-phase.',
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'phase'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'seller'
                  ..named = true
                  ..required = true
                  ..type = refer('int'),
              ),
            ])
            ..body = Block.of([
              refer('_killBefore')
                  .property('putIfAbsent')
                  .call([
                    refer('seller'),
                    Method(
                      (m) => m
                        ..lambda = true
                        ..body = literalSet({}, refer('String')).code,
                    ).closure,
                  ])
                  .property('add')
                  .call([refer('phase')])
                  .statement,
              refer('this').returned.statement,
            ]),
        ),
        Method(
          (m) => m
            ..name = 'restart'
            ..returns = refer('RefreshCycleScenario')
            ..docs.add(
              '/// Re-runs the cycle after the kill over the same memo and '
              'idempotency sets. One restart per run is supported.',
            )
            ..body = Block.of([
              refer('_restart').assign(literalTrue).statement,
              refer('this').returned.statement,
            ]),
        ),
        Method(
          (m) => m
            ..name = 'run'
            ..returns = refer('Future<RefreshCycleScenarioProof>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Runs the scenario under [clock] and returns its proof.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'clock'
                  ..type = refer('ZfaVirtualClock'),
              ),
            )
            ..body = Code(
              'final listings = await loadListings();\n'
              'for (var pass = 0; pass < 2; pass++) {\n'
              '  var killed = false;\n'
              '  outer:\n'
              '  for (var seller = 0; seller < sellers; seller++) {\n'
              '    final targets = listings\n'
              '        .skip(seller * targetsPerSeller)\n'
              '        .take(targetsPerSeller)\n'
              '        .toList(growable: false);\n'
              '    for (final listing in targets) {\n'
              '      final fetchKey = listingKey(listing);\n'
              '      if (!_fetched.contains(fetchKey)) {\n'
              "        if (_consumeKill(seller, 'fetch')) {\n"
              '          killed = true;\n'
              '          break outer;\n'
              '        }\n'
              '        _fetched.add(fetchKey);\n'
              '        _fetchCounts[seller] = (_fetchCounts[seller] ?? 0) + 1;\n'
              '        clock.advance(const Duration(milliseconds: 1));\n'
              '      }\n'
              '      final publishKey = listingKey(listing);\n'
              '      if (!_published.contains(publishKey)) {\n'
              "        if (_consumeKill(seller, 'publish')) {\n"
              '          killed = true;\n'
              '          break outer;\n'
              '        }\n'
              '        await publish(listing);\n'
              '        _published.add(publishKey);\n'
              '        _publishCounts[publishKey] =\n'
              '            (_publishCounts[publishKey] ?? 0) + 1;\n'
              '        clock.advance(const Duration(milliseconds: 1));\n'
              '      }\n'
              '    }\n'
              '  }\n'
              '  if (!killed || !_restart) break;\n'
              '  _restart = false;\n'
              '}\n'
              '_restart = false;\n'
              'return RefreshCycleScenarioProof(\n'
              '  fetchCounts: Map<int, int>.unmodifiable(_fetchCounts),\n'
              '  publishCounts: Map<String, int>.unmodifiable(_publishCounts),\n'
              '  listings: List<Object?>.unmodifiable(listings),\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = '_consumeKill'
            ..returns = refer('bool')
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'seller'
                  ..type = refer('int'),
              ),
              Parameter(
                (p) => p
                  ..name = 'phase'
                  ..type = refer('String'),
              ),
            ])
            ..body = Code(
              'final phases = _killBefore[seller];\n'
              'if (phases == null) return false;\n'
              'return phases.remove(phase);',
            ),
        ),
      ]),
  );

  /// What a [RefreshCycleScenario] observed.
  Class _refreshCycleScenarioProofClass() => Class(
    (b) => b
      ..name = 'RefreshCycleScenarioProof'
      ..modifier = ClassModifier.final$
      ..docs.add('/// What a [RefreshCycleScenario] observed.')
      ..fields.addAll([
        _finalField('fetchCounts', 'Map<int, int>', [
          '/// Fetches performed, by seller.',
        ]),
        _finalField('publishCounts', 'Map<String, int>', [
          '/// Publishes performed, by listing key.',
        ]),
        _finalField('listings', 'List<Object?>', [
          '/// The listings the scenario last read from its store.',
        ]),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'fetchCounts'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'publishCounts'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'listings'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'fetchCount'
            ..returns = refer('int')
            ..docs.add('/// How many fetches [seller] performed.')
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'seller'
                  ..named = true
                  ..required = true
                  ..type = refer('int'),
              ),
            )
            ..body = Code('return fetchCounts[seller] ?? 0;'),
        ),
        Method(
          (m) => m
            ..name = 'publishCount'
            ..returns = refer('int')
            ..docs.add('/// How many times [listing] was published.')
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'listing'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
            )
            ..body = Code('return publishCounts[listing] ?? 0;'),
        ),
      ]),
  );

  /// A non-final field with an initializer.
  cb.Field _mutableField(String name, String type, String initializer) =>
      cb.Field(
        (f) => f
          ..name = name
          ..type = refer(type)
          ..assignment = Code(initializer),
      );

  /// A `final` field with a doc comment.
  cb.Field _finalField(String name, String type, List<String> docs) => cb.Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type)
      ..docs.addAll(docs),
  );

  /// A `final int` field with a doc comment.
  cb.Field _finalIntField(String name, String doc) => cb.Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('int')
      ..docs.add('/// $doc'),
  );
}
