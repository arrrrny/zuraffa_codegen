part of 'agent_tools_plugin.dart';

/// One agent tool: the command an LLM dispatches and the use case that runs it.
class AgentToolSpec {
  /// The wire name the agent calls, e.g. `'browser_open'`.
  final String name;

  /// The one-line description the pack advertises to the model.
  final String description;

  /// The arguments the tool accepts, as the intent's fields.
  final List<PatternField> arguments;

  /// The success output type the use case produces.
  final String outputType;

  /// Whether replaying this command is side-effect-safe.
  final bool replaySafe;

  /// Creates an agent-tool spec.
  const AgentToolSpec({
    required this.name,
    required this.description,
    this.arguments = const [],
    this.outputType = 'Object?',
    this.replaySafe = false,
  });

  /// The command class name: the tool name in PascalCase plus `Intent`.
  String get intentName => '${_pascal(name)}Intent';

  /// The use-case class name: the tool name in PascalCase plus one `UseCase`.
  ///
  /// Resolved through [useCaseClassName] so the framework's suffix rule stays
  /// in one place: a tool named `browser_open_use_case` keeps its single
  /// suffix instead of growing a second one.
  String get useCaseName => useCaseClassName(_pascal(name));

  /// The intent library path, e.g. `lib/src/domain/intents/browser_open_intent.dart`.
  String get intentPath =>
      'lib/src/domain/intents/${snakeCase(intentName)}.dart';

  /// The use-case library path, e.g.
  /// `lib/src/domain/usecases/browser_open_use_case.dart`.
  String get useCasePath =>
      'lib/src/domain/usecases/${snakeCase(useCaseName)}.dart';

  /// Every reason this spec cannot be emitted, in the order checked.
  List<String> get problems {
    final seenArguments = <String>{};
    return [
      if (!_identifier.hasMatch(name))
        '"$name" is not a valid tool name (expected a letter followed by '
            'letters, digits or "_")',
      if (description.trim().isEmpty) '"$name" declares no description',
      if (outputType.trim().isEmpty) '"$name" declares outputType with no type',
      for (final argument in arguments)
        if (!_identifier.hasMatch(argument.name))
          '"$name" declares argument "${argument.name}", which is not a valid '
              'identifier',
      for (final argument in arguments)
        if (dartReservedWords.contains(argument.name))
          '"$name" declares argument "${argument.name}", which is a Dart '
              'reserved word',
      for (final argument in arguments)
        if (!seenArguments.add(argument.name))
          '"$name" declares argument "${argument.name}" more than once',
      for (final argument in arguments)
        if (argument.type.trim().isEmpty)
          '"$name" declares argument "${argument.name}" with no type',
    ];
  }
}

/// One neutral agent tool pack.
class AgentToolPackSpec {
  /// The pack class name, e.g. `'ZuraffaBrowserToolPack'`.
  final String name;

  /// The agent id the pack advertises, e.g. `'zuraffa_browser'`.
  final String agent;

  /// The one-line description of the pack.
  final String description;

  /// The tools the pack composes.
  final List<AgentToolSpec> tools;

  /// Creates a pack spec.
  const AgentToolPackSpec({
    required this.name,
    required this.agent,
    required this.description,
    this.tools = const [],
  });

  /// The pack library path, e.g.
  /// `lib/src/domain/agent_tools/zuraffa_browser_tool_pack.dart`.
  String get path => 'lib/src/domain/agent_tools/${snakeCase(name)}.dart';

  /// Every reason this pack cannot be emitted, in the order checked.
  List<String> get problems {
    final seenIntentByTool = <String, String>{};
    final seenUseCaseByTool = <String, String>{};
    final reasons = <String>[
      if (!_identifier.hasMatch(name)) 'pack "$name" is not a valid class name',
      if (!_identifier.hasMatch(agent))
        'pack "$name" declares agent id "$agent", which is not a valid '
            'identifier',
      if (description.trim().isEmpty) 'pack "$name" declares no description',
      if (tools.isEmpty) 'pack "$name" declares no tools',
      for (final tool in tools) ...tool.problems,
    ];
    for (final tool in tools) {
      final firstIntent = seenIntentByTool[tool.intentName];
      if (firstIntent == null) {
        seenIntentByTool[tool.intentName] = tool.name;
      } else if (firstIntent == tool.name) {
        reasons.add('pack "$name" declares tool "${tool.name}" more than once');
      } else {
        reasons.add(
          'pack "$name" declares tools "$firstIntent" and "${tool.name}" '
          'with the same intent ${tool.intentName}',
        );
      }
      final firstUseCase = seenUseCaseByTool[tool.useCaseName];
      if (firstUseCase == null) {
        seenUseCaseByTool[tool.useCaseName] = tool.name;
      } else if (firstUseCase != tool.name) {
        reasons.add(
          'pack "$name" declares tools "$firstUseCase" and "${tool.name}" '
          'with the same use case ${tool.useCaseName}',
        );
      }
    }
    return reasons;
  }
}

/// A valid Dart identifier: a letter, then letters, digits or `_`.
final RegExp _identifier = RegExp(r'^[A-Za-z][A-Za-z0-9_]*$');

/// `browser_open` → `BrowserOpen`; an already-PascalCase name is preserved.
String _pascal(String value) {
  final parts = value
      .split(RegExp(r'[_\-\s]+'))
      .where((part) => part.isNotEmpty);
  return [for (final part in parts) part[0].toUpperCase() + part.substring(1)]
      .join();
}

/// Cross-pack problems: a pack name or path, or a tool intent/use-case name,
/// declared more than once across [packs]. Within-pack duplicates are reported
/// by [AgentToolPackSpec.problems]; this only flags a collision with an
/// earlier pack, so a single pack with an internal duplicate is not
/// double-reported.
List<String> crossPackProblems(List<AgentToolPackSpec> packs) {
  final reasons = <String>[];
  final seenPackNames = <String>{};
  final seenPackPaths = <String>{};
  final seenIntents = <String>{};
  final seenUseCases = <String>{};
  for (final pack in packs) {
    if (seenPackNames.contains(pack.name)) {
      reasons.add(
        'pack "${pack.name}" is declared more than once across packs',
      );
    }
    if (seenPackPaths.contains(pack.path)) {
      reasons.add(
        'pack "${pack.name}" writes path "${pack.path}" '
        'more than once across packs',
      );
    }
    for (final tool in pack.tools) {
      if (seenIntents.contains(tool.intentName)) {
        reasons.add(
          'tool "${tool.name}" intent ${tool.intentName} '
          'collides with a tool in an earlier pack',
        );
      }
      if (seenUseCases.contains(tool.useCaseName)) {
        reasons.add(
          'tool "${tool.name}" use case ${tool.useCaseName} '
          'collides with a tool in an earlier pack',
        );
      }
    }
    seenPackNames.add(pack.name);
    seenPackPaths.add(pack.path);
    for (final tool in pack.tools) {
      seenIntents.add(tool.intentName);
      seenUseCases.add(tool.useCaseName);
    }
  }
  return reasons;
}
