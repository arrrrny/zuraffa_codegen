part of 'durable_dda_plugin.dart';

extension _DurableDdaPluginReaders on DurableDdaPlugin {
  DurablePhase _readPhase(
    DecoratorAST node,
    DecoratorMethod method,
    DecoratorAnnotation annotation,
  ) {
    final name = _string(annotation.arguments['name']) ?? method.name;
    if (method.parameters.isEmpty || method.parameters.first.type.isEmpty) {
      throw ZfaMisuseError(
        'durable phase "$name" declares no typed input parameter',
        fixHint:
            'declare the phase as '
            'Future<Result<Output, AppFailure>> $name(Input input, '
            'ZfaPhaseRuntime runtime)',
      );
    }
    final inputType = method.parameters.first.type;
    final outputType = _resultValueType(method.returnType, phase: name);

    final compensate = _symbol(annotation.arguments['compensate']);
    if (compensate != null && node.method(compensate.name) == null) {
      throw ZfaMisuseError(
        'durable phase "$name" compensates with #${compensate.name}, which '
        'names no method on "${node.name}"',
        fixHint:
            'declare ${compensate.name}(committedOutput, runtime) on '
            '${node.name}, or drop `compensate:`',
      );
    }
    final compensatePending = _symbol(
      annotation.arguments['compensatePending'],
    );
    if (compensatePending != null &&
        node.method(compensatePending.name) == null) {
      throw ZfaMisuseError(
        'durable phase "$name" compensates its pending attempt with '
        '#${compensatePending.name}, which names no method on "${node.name}"',
        fixHint:
            'declare ${compensatePending.name}(pendingInput, runtime) on '
            '${node.name}, or drop `compensatePending:`',
      );
    }

    final children = _symbols(annotation.arguments['children']);
    final memoized = annotation.arguments['memoized'] == true;
    DurableFanOut? fanOut;
    if (children.isNotEmpty) {
      if (children.length != 1) {
        throw ZfaMisuseError(
          'durable phase "$name" declares ${children.length} child '
          'declarations',
          fixHint: 'name exactly one child-map method in `children:`',
        );
      }
      final childMethod = node.method(children.single.name);
      if (childMethod == null) {
        throw ZfaMisuseError(
          'durable phase "$name" fans out to #${children.single.name}, which '
          'names no method on "${node.name}"',
          fixHint:
              'declare '
              'Map<String, ZfaTask<ChildInput, ChildOutput>> '
              '${children.single.name}(phaseInput) on ${node.name}',
        );
      }
      final childTypes = _childTypes(childMethod.returnType);
      if (method.parameters.length != 3) {
        throw ZfaMisuseError(
          'fan-out phase "$name" takes ${method.parameters.length} '
          'parameter(s)',
          fixHint:
              'declare it as '
              'Future<Result<Output, AppFailure>> $name(Input input, '
              'Map<String, ${childTypes.output}> committed, '
              'ZfaPhaseRuntime runtime)',
        );
      }
      final committedMapType = method.parameters[1].type;
      final mapOpen = committedMapType.indexOf('Map<');
      final committedArgs = mapOpen < 0
          ? const <String>[]
          : splitTopLevel(
              typeArguments(committedMapType, mapOpen + 'Map'.length),
            );
      if (committedArgs.length != 2 ||
          committedArgs.last.trim() != childTypes.output) {
        throw ZfaMisuseError(
          'fan-out phase "$name" takes "${method.parameters[1].type}" as its '
          'committed map, but #${childMethod.name} builds '
          'ZfaTask<..., ${childTypes.output}>',
          fixHint:
              'type the second parameter '
              'Map<String, ${childTypes.output}>',
        );
      }
      if (memoized) {
        throw ZfaMisuseError(
          'fan-out phase "$name" is also memoized',
          fixHint:
              'drop `memoized: true` from a fan-out phase; each child '
              'already resumes from its own committed checkpoint',
        );
      }
      fanOut = DurableFanOut(
        childMapMethod: childMethod.name,
        childInputType: childTypes.input,
        childOutputType: childTypes.output,
      );
    }

    return DurablePhase(
      name: name,
      inputType: inputType,
      outputType: outputType,
      serviceField: dependencyFieldName(node.name),
      executeMethod: method.name,
      compensateMethod: compensate?.name,
      compensatePendingMethod: compensatePending?.name,
      call: DurablePhaseCall.phaseRuntime,
      memoized: memoized,
      fanOut: fanOut,
    );
  }

  /// The import URI of every type the emitted use case names.
  ///
  /// The annotated library is the default because the generated file is
  /// colocated with it. A type the source imported from elsewhere resolves to
  /// that import's URI instead (followed through re-exports and parts), so a
  /// phase input declared in a sibling file or a foreign package imports
  /// exactly the library the source imported. An explicit [typeImports]
  /// override always wins.
  Map<String, String> _typeImportsFor(DecoratorAST node, DeclaredTask task) {
    final origin = node.origin;
    if (origin == null) return typeImports;
    final sourceUri = p.basename(origin);
    final resolver = fileSystem == null
        ? null
        : _TypeImportResolver(
            fileSystem: fileSystem!,
            origin: origin,
            imports: node.imports,
          );
    final defaults = <String, String>{node.name: sourceUri};
    for (final type in <String>[
      task.inputType,
      task.outputType,
      for (final phase in task.phases) ...<String>[
        phase.inputType,
        phase.outputType,
        if (phase.fanOut != null) ...<String>[
          phase.fanOut!.childInputType,
          phase.fanOut!.childOutputType,
        ],
      ],
    ]) {
      if (defaults.containsKey(type) || typeImports.containsKey(type)) {
        continue;
      }
      defaults[type] = resolver?.uriFor(type) ?? sourceUri;
    }
    return <String, String>{...defaults, ...typeImports};
  }

  /// The guard a `@ZfaPhase` declares, or null when it declares none.
  ///
  /// `idempotent: true` turns the guard on; `replaySafe`, `journalFirst`,
  /// `commitOnTerminalFailure` and `idempotencyKey` configure it. A knob
  /// without `idempotent: true`, or a value of the wrong shape, is refused
  /// instead of silently dropped, so a declared fence is never lost.
  UseCaseDurableGuardSpec? _readGuard(
    String phase,
    DecoratorAnnotation annotation,
  ) {
    final arguments = annotation.arguments;
    final idempotent = arguments['idempotent'];
    if (idempotent != null && idempotent is! bool) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotent: $idempotent, which is '
        'not a bool',
        fixHint: 'write `idempotent: true` to fence the phase',
      );
    }
    const knobs = <String>[
      'replaySafe',
      'journalFirst',
      'commitOnTerminalFailure',
      'idempotencyKey',
    ];
    if (idempotent != true) {
      final declared = <String>[
        for (final knob in knobs)
          if (arguments.containsKey(knob)) knob,
      ];
      if (declared.isNotEmpty) {
        throw ZfaMisuseError(
          'durable phase "$phase" declares ${declared.join(', ')} without '
          'idempotent: true',
          fixHint:
              'those knobs configure the idempotency guard; turn it on with '
              '`idempotent: true`',
        );
      }
      return null;
    }
    bool flag(String name, bool fallback) {
      if (!arguments.containsKey(name)) return fallback;
      final value = arguments[name];
      if (value is! bool) {
        throw ZfaMisuseError(
          'durable phase "$phase" declares $name: $value, which is not a bool',
          fixHint: 'pass true or false',
        );
      }
      return value;
    }

    final key = arguments['idempotencyKey'];
    if (key != null && key is! String) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: $key, which is not '
        'a string expression',
        fixHint:
            'pass a Dart expression string evaluated in the phase scope, or '
            'omit it to use runtime.idempotencyKey()',
      );
    }
    if (key is String) _validateIdempotencyKey(key, phase: phase);
    return UseCaseDurableGuardSpec(
      journalFirst: flag('journalFirst', true),
      commitOnTerminalFailure: flag('commitOnTerminalFailure', true),
      replayPolicy: flag('replaySafe', false)
          ? UseCaseReplayPolicy.safe
          : UseCaseReplayPolicy.unsafe,
      idempotencyKeyTemplate: key as String?,
    );
  }

  /// The identifiers an `idempotencyKey` template may name: the emitted phase
  /// closure's own parameters (see [UseCaseDurableGuardSpec]).
  static const Set<String> _idempotencyKeyScope = <String>{
    'stepInput',
    'runtime',
  };

  /// Refuses an `idempotencyKey` that is not one expression over the phase
  /// scope.
  ///
  /// The template is spliced verbatim into `requestId: <template>` inside the
  /// emitted `(stepInput, runtime)` closure, so a malformed expression or a
  /// name outside [_idempotencyKeyScope] would reach the generated source and
  /// fail there as an opaque compile error instead of a [ZfaMisuseError].
  static void _validateIdempotencyKey(
    String template, {
    required String phase,
  }) {
    final trimmed = template.trim();
    if (trimmed.isEmpty) return;
    const fixHint =
        'pass one expression over the phase scope, e.g. '
        '"runtime.idempotencyKey(\'commit\')" or "stepInput.<field>"';
    final CompilationUnit unit;
    try {
      unit = FileParser.parseStrict('final _zfaKey = $trimmed;');
    } on FileParserException {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
        'not a Dart expression',
        fixHint: fixHint,
      );
    }
    final declaration = unit.declarations.length == 1
        ? unit.declarations.single
        : null;
    final variable =
        declaration is TopLevelVariableDeclaration &&
            declaration.variables.variables.length == 1
        ? declaration.variables.variables.single
        : null;
    final expression = variable?.initializer;
    if (expression == null) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
        'not exactly one Dart expression',
        fixHint: fixHint,
      );
    }
    final named = _NamedIdentifiers();
    expression.accept(named);
    final unknown = named.names.difference(_idempotencyKeyScope).toList()
      ..sort();
    if (unknown.isNotEmpty) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: "$trimmed", which '
        'names ${unknown.map((name) => '"$name"').join(', ')} outside the '
        'phase scope',
        fixHint: fixHint,
      );
    }
  }

  /// The `O` of a `Future<Result<O, AppFailure>>` return type.
  String _resultValueType(String returnType, {required String phase}) {
    final open = returnType.indexOf('Result<');
    if (open < 0) {
      throw ZfaMisuseError(
        'durable phase "$phase" returns "$returnType", which is not a Result',
        fixHint:
            'declare it as Future<Result<Output, AppFailure>> so the '
            'generated phase has a wire-encodable output',
      );
    }
    final arguments = typeArguments(returnType, open + 'Result'.length);
    final value = splitTopLevel(arguments).first.trim();
    if (value.isEmpty) {
      throw ZfaMisuseError(
        'durable phase "$phase" returns a Result with no value type',
        fixHint:
            'name the committed output type: '
            'Future<Result<Output, AppFailure>>',
      );
    }
    return value;
  }

  /// The `ChildInput` / `ChildOutput` of a
  /// `Map<String, ZfaTask<ChildInput, ChildOutput>>` return type.
  ({String input, String output}) _childTypes(String returnType) {
    final mapOpen = returnType.indexOf('Map<');
    final taskOpen = returnType.indexOf('ZfaTask<');
    if (mapOpen < 0 || taskOpen < 0) {
      throw ZfaMisuseError(
        'child-map method returns "$returnType"',
        fixHint: 'return Map<String, ZfaTask<ChildInput, ChildOutput>>',
      );
    }
    final mapArguments = splitTopLevel(
      typeArguments(returnType, mapOpen + 'Map'.length),
    );
    final taskType = mapArguments.last.trim();
    final taskArguments = splitTopLevel(
      typeArguments(taskType, taskType.indexOf('ZfaTask<') + 'ZfaTask'.length),
    );
    if (taskArguments.length != 2) {
      throw ZfaMisuseError(
        'child-map value "$taskType" is not a ZfaTask<ChildInput, ChildOutput>',
        fixHint: 'return Map<String, ZfaTask<ChildInput, ChildOutput>>',
      );
    }
    return (input: taskArguments[0].trim(), output: taskArguments[1].trim());
  }

  String? _string(Object? value) => value is String ? value : null;

  DecoratorSymbol? _symbol(Object? value) =>
      value is DecoratorSymbol ? value : null;

  List<DecoratorSymbol> _symbols(Object? value) => <DecoratorSymbol>[
    if (value is List)
      for (final element in value)
        if (element is DecoratorSymbol) element,
  ];
}

/// Resolves a referenced type name against the annotated library's imports.
///
/// The import table is the whole search space: a type is only resolved to a
/// library the source actually imported, so the generated file never imports a
/// library the annotated one did not. A name declared by two imports is
/// ambiguous and refused rather than guessed, and a type reached only through
/// an import prefix is refused too: the generated library cannot re-emit a
/// prefixed import through its type map.
class _TypeImportResolver {
  _TypeImportResolver({
    required this.fileSystem,
    required this.origin,
    required this.imports,
  });

  final FileSystem fileSystem;
  final String origin;
  final List<DecoratorImport> imports;

  /// Top-level declarations read so far, per library file: resolving a type
  /// walks re-exports and parts, so the same file is visited repeatedly.
  final Map<String, Set<String>> _declarations = <String, Set<String>>{};

  /// Parsed libraries, cached beside [_declarations]: the export walk needs
  /// the unit's directives on every lookup, not only the first one.
  final Map<String, CompilationUnit> _units = <String, CompilationUnit>{};

  /// How deep a re-export / part chain is followed before giving up.
  static const int _maxDepth = 8;

  static final RegExp _simpleName = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

  /// The one import URI declaring [type], or null when none does.
  String? uriFor(String type) {
    if (!_simpleName.hasMatch(type)) return _prefixedUriFor(type);
    final candidates = <String>{};
    for (final import in imports) {
      if (import.prefix != null || !import.exposes(type)) continue;
      final path = _pathOf(import.uri, from: p.dirname(origin));
      if (path == null) continue;
      if (!_declares(path, type, <String>{}, 0)) continue;
      candidates.add(import.uri);
    }
    if (candidates.length > 1) {
      throw ZfaMisuseError(
        'type "$type" is declared by more than one import of '
        '"${p.basename(origin)}": ${candidates.join(', ')}',
        fixHint:
            'import the declaring library under a single URI, or pass '
            'typeImports: {"$type": "<uri>"} to DurableDdaPlugin',
      );
    }
    return candidates.isEmpty ? null : candidates.single;
  }

  /// Refuses a type only an import prefix can reach, with the fix.
  String? _prefixedUriFor(String type) {
    final dot = type.indexOf('.');
    if (dot < 0) return null;
    final prefix = type.substring(0, dot);
    final name = type.substring(dot + 1);
    for (final import in imports) {
      if (import.prefix != prefix) continue;
      final path = _pathOf(import.uri, from: p.dirname(origin));
      if (path == null) continue;
      if (!_declares(path, name, <String>{}, 0)) continue;
      throw ZfaMisuseError(
        'type "$type" is referenced through the import prefix "$prefix", '
        'which the generated library cannot re-emit',
        fixHint:
            'import the library unprefixed, or pass '
            'typeImports: {"$type": "<uri>"} to DurableDdaPlugin',
      );
    }
    return null;
  }

  /// The filesystem path [uri] names, read from [from], or null when it is not
  /// a session-local library (`dart:` is the SDK, `http:` is not in the tree).
  String? _pathOf(String uri, {required String from}) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null) return null;
    if (parsed.scheme == 'package') return _packagePath(parsed, from);
    if (parsed.scheme.isNotEmpty) return null;
    return p.normalize(p.join(from, uri));
  }

  /// The file a `package:` URI names, via the nearest `package_config.json`.
  String? _packagePath(Uri uri, String from) {
    final segments = uri.pathSegments;
    if (segments.isEmpty) return null;
    final configPath = _packageConfigPath(from);
    if (configPath == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(fileSystem.readSync(configPath));
    } on FormatException {
      return null;
    }
    if (decoded is! Map || decoded['packages'] is! List) return null;
    final configDir = p.dirname(configPath);
    for (final entry in decoded['packages'] as List) {
      if (entry is! Map || entry['name'] != segments.first) continue;
      final rootUri = entry['rootUri'];
      // A malformed entry is skipped, never guessed: leaving the loop on the
      // first one would hide a later valid entry for the same package.
      if (rootUri is! String) continue;
      final root = _resolveRootUri(rootUri, configDir);
      final packageUri = entry['packageUri'];
      final lib = packageUri is String
          ? p.join(root, packageUri)
          : p.join(root, 'lib');
      return p.normalize(p.join(lib, segments.skip(1).join('/')));
    }
    return null;
  }

  /// The nearest `package_config.json` above [from], walking only its parents.
  String? _packageConfigPath(String from) {
    var dir = p.normalize(from);
    while (true) {
      final candidate = p.normalize(
        p.join(dir, '.dart_tool', 'package_config.json'),
      );
      if (fileSystem.existsSync(candidate)) return candidate;
      // A relative path bottoms out at '.', an absolute one at its root:
      // `dirname` is then its own input, so one check ends both.
      final parent = p.dirname(dir);
      if (parent == dir) return null;
      dir = parent;
    }
  }

  static String _resolveRootUri(String rootUri, String configDir) {
    if (rootUri.startsWith('file:')) {
      final parsed = Uri.tryParse(rootUri);
      // A `file:` URI is a path with a scheme; anything the parser cannot
      // turn into one falls through to the plain-path reading below.
      if (parsed != null && parsed.hasScheme && parsed.isScheme('file')) {
        return p.normalize(parsed.toFilePath());
      }
    }
    return p.normalize(
      p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri),
    );
  }

  /// Whether the library at [path] declares [name], directly or through its
  /// re-exports and parts.
  bool _declares(String path, String name, Set<String> visited, int depth) {
    if (depth > _maxDepth || !visited.add(path)) return false;
    if (!fileSystem.existsSync(path)) return false;
    final unit = _units[path] ??= FileParser.parseString(
      fileSystem.readSync(path),
    );
    final names = _declarations[path] ??= _topLevelNames(unit);
    if (names.contains(name)) return true;
    for (final directive in unit.directives) {
      final uri = switch (directive) {
        ExportDirective() => directive.uri.stringValue,
        PartDirective() => directive.uri.stringValue,
        _ => null,
      };
      if (uri == null) continue;
      // An export's combinators narrow what it re-exports, exactly as an
      // import's narrow what it contributes; a part contributes everything.
      final exposed = switch (directive) {
        ExportDirective() => _exportExposes(directive.combinators, name),
        PartDirective() => true,
        _ => false,
      };
      if (!exposed) continue;
      final target = _pathOf(uri, from: p.dirname(path));
      if (target == null) continue;
      if (_declares(target, name, visited, depth + 1)) return true;
    }
    return false;
  }

  /// Whether an export directive's combinators let [name] through.
  ///
  /// The same rule [DecoratorImport.exposes] applies to an import: `hide`
  /// removes a name, and a `show` list keeps only the names it names.
  static bool _exportExposes(List<Combinator> combinators, String name) {
    final shown = <String>[];
    final hidden = <String>[];
    for (final combinator in combinators) {
      switch (combinator) {
        case ShowCombinator():
          shown.addAll(combinator.shownNames.map((name) => name.name));
        case HideCombinator():
          hidden.addAll(combinator.hiddenNames.map((name) => name.name));
      }
    }
    return !hidden.contains(name) && (shown.isEmpty || shown.contains(name));
  }

  /// The names of every top-level type declaration in [unit].
  static Set<String> _topLevelNames(CompilationUnit unit) {
    final names = <String>{};
    for (final declaration in unit.declarations) {
      final name = switch (declaration) {
        ClassDeclaration() => declaration.namePart.typeName.lexeme,
        MixinDeclaration() => declaration.name.lexeme,
        EnumDeclaration() => declaration.namePart.typeName.lexeme,
        ExtensionTypeDeclaration() => declaration.namePart.typeName.lexeme,
        TypeAlias() => declaration.name.lexeme,
        _ => null,
      };
      if (name != null) names.add(name);
    }
    return names;
  }
}

/// Collects the identifiers an expression names as values.
///
/// A property name, a method name and a named-argument label are not
/// references: `runtime.idempotencyKey('x')` names only `runtime`.
final class _NamedIdentifiers extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_isReference(node)) names.add(node.name);
    super.visitSimpleIdentifier(node);
  }

  static bool _isReference(SimpleIdentifier node) => switch (node.parent) {
    PrefixedIdentifier(:final identifier) => !identical(identifier, node),
    PropertyAccess(:final propertyName) => !identical(propertyName, node),
    MethodInvocation(:final methodName) => !identical(methodName, node),
    Label() => false,
    _ => true,
  };
}
