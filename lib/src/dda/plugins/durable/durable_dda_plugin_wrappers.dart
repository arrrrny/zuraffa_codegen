part of 'durable_dda_plugin.dart';

/// The same-library wrapper that calls [methodName] when it is
/// library-private, or null when it is public and callable directly.
///
/// Deterministic and collision-free per task: the task name with the
/// private method's underscore kept, so `_fetch` on `PrivateTask` becomes
/// `zfaPrivateTask_fetch`. The readers and the companion emitter share this
/// one function so the generated call and the appended definition always
/// name the same wrapper (issue #1760).
String? _wrapperName(String taskName, String methodName) =>
    methodName.startsWith('_') ? 'zfa$taskName$methodName' : null;

/// A top-level function in the ANNOTATED library that calls one private
/// method, so the generated library can reach it through a public name.
///
/// The wrapper mirrors the method's signature with the instance prepended
/// and delegates, keeping the private call inside the library that owns the
/// privacy (issue #1760). It is emitted into the annotated library by
/// [companionOperations], never into the generated file.
String _wrapperSource(
  String taskName,
  String methodName,
  DecoratorMethod method,
) {
  final wrapper = _wrapperName(taskName, methodName)!;
  final params = method.parameters;
  if (params.isEmpty) {
    return '${method.returnType} $wrapper($taskName instance) => '
        'instance.$methodName();';
  }
  final requiredPositional = <DecoratorParameter>[];
  final optionalPositional = <DecoratorParameter>[];
  final requiredNamed = <DecoratorParameter>[];
  final optionalNamed = <DecoratorParameter>[];
  for (final p in params) {
    if (p.isNamed) {
      (p.isOptional ? optionalNamed : requiredNamed).add(p);
    } else if (p.isOptional) {
      optionalPositional.add(p);
    } else {
      requiredPositional.add(p);
    }
  }
  // Defaults travel on the scanner's parallel list, index-aligned with
  // [params]; parameter names are unique within a method, so keying by name
  // lets the renderer append the default the analyzer read from source.
  final defaults = <String, String>{};
  for (var index = 0; index < params.length; index++) {
    final defaultText = index < method.parameterDefaults.length
        ? method.parameterDefaults[index]
        : null;
    if (defaultText != null && defaultText.isNotEmpty) {
      defaults[params[index].name] = defaultText;
    }
  }

  String render(DecoratorParameter p, {bool required = false}) {
    final defaultText = defaults[p.name];
    final suffix = defaultText != null ? ' = $defaultText' : '';
    return '${required ? 'required ' : ''}${p.type} ${p.name}$suffix';
  }

  final positional = <String>[
    ...requiredPositional.map((p) => render(p)),
    if (optionalPositional.isNotEmpty)
      '[${optionalPositional.map((p) => render(p)).join(', ')}]',
  ];
  // ONE named group: Dart allows a single named parameter list, so required
  // and optional named params share one brace group, required first then
  // optional (review #2255, finding 1 — the old emitter emitted two groups
  // and the output did not parse).
  final namedParams = <String>[
    ...requiredNamed.map((p) => render(p, required: true)),
    ...optionalNamed.map((p) => render(p)),
  ];
  final named = <String>[
    if (namedParams.isNotEmpty) '{${namedParams.join(', ')}}',
  ];
  final rendered = [...positional, ...named].join(', ');
  final forwarded = <String>[
    ...requiredPositional.map((p) => p.name),
    ...optionalPositional.map((p) => p.name),
    ...requiredNamed.map((p) => '${p.name}: ${p.name}'),
    ...optionalNamed.map((p) => '${p.name}: ${p.name}'),
  ].join(', ');
  return '${method.returnType} $wrapper($taskName instance, $rendered) => '
      'instance.$methodName($forwarded);';
}
