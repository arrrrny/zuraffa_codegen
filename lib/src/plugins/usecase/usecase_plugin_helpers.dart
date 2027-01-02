part of 'usecase_plugin.dart';

extension _UseCasePluginHelpers on UseCasePlugin {
  /// the factory references the token as written, so the map needs the token
  /// alongside its resolved named parts (zuraffa_codegen#2211).
  Iterable<String> _fullTypeTokens(UseCaseSpec spec) => [
    spec.intentType,
    spec.outputType,
    for (final phase in spec.phases) ...[phase.inputType, phase.outputType],
    if (spec.storeFreshness?.storeType case final String storeType) storeType,
    for (final field in spec.shell?.fields ?? const <UseCaseShellField>[])
      field.type,
    if (spec.shell?.entry case final UseCaseEntrySpec entry) ...[
      entry.returnType,
      for (final parameter in entry.parameters) parameter.type,
    ],
    ...(spec.inputIntentFields ?? const <({String name, String type})>[]).map(
      (f) => f.type,
    ),
  ];

  /// Every type name the specs reference: the named parts of intent, output,
  /// each phase's wire types and store type, plus each injected interface.
  /// Composites contribute their named parts, never the raw token
  /// (zuraffa_codegen#2211).
  Set<String> _referencedTypeNames() => <String>{
    for (final spec in usecases) ...[
      ...UseCasePatterns.namedTypesIn(spec.intentType),
      ...UseCasePatterns.namedTypesIn(spec.outputType),
      for (final phase in spec.phases) ...[
        ...UseCasePatterns.namedTypesIn(phase.inputType),
        ...UseCasePatterns.namedTypesIn(phase.outputType),
      ],
      ...spec.dependencies,
      if (spec.storeFreshness?.storeType case final String storeType)
        ...UseCasePatterns.namedTypesIn(storeType),
      for (final field in spec.shell?.fields ?? const <UseCaseShellField>[])
        ...UseCasePatterns.namedTypesIn(field.type),
      if (spec.shell?.entry case final UseCaseEntrySpec entry) ...[
        ...UseCasePatterns.namedTypesIn(entry.returnType),
        for (final parameter in entry.parameters)
          ...UseCasePatterns.namedTypesIn(parameter.type),
      ],
      ...(spec.inputIntentFields ?? const <({String name, String type})>[])
          .expand((f) => UseCasePatterns.namedTypesIn(f.type)),
    ],
  };
}

/// A use-case spec names a type that does not resolve to exactly one library.
///
/// Extends [ZfaMisuseError], so the CLI funnel renders its `--> fix:` line and
/// no file is committed: planning aborts before the transaction.
final class UnresolvedTypeException extends ZfaMisuseError {
  /// Describes [resolution]'s unresolved and ambiguous names for [useCase].
  UnresolvedTypeException({
    required String useCase,
    required TypeImportResolution resolution,
  }) : this._(
         'usecase "$useCase" references type(s) that do not resolve to '
         'exactly one library: ${_problems(resolution)}',
         fixHint:
             'declare each named type in exactly one library under lib/, '
             'then re-run the make',
       );

  UnresolvedTypeException._(super.message, {required super.fixHint});

  static String _problems(TypeImportResolution resolution) => <String>[
    for (final name in resolution.unresolved)
      '"$name" is declared by no library',
    for (final entry in resolution.ambiguous.entries)
      '"${entry.key}" is declared by ${entry.value.join(' and ')}',
  ].join('; ');
}
