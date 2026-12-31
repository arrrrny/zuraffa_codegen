part of 'durable_dda_plugin.dart';

/// The custom wire codec an annotation argument names, or null when absent.
///
/// A string names a public top-level function in the annotated library (or an
/// unprefixed import); a `#method` symbol names a public instance method on the
/// declared class (called on its injected field with the task input prepended
/// where the hook has one), whose parameters are all positional required and
/// count [parameters]. Anything private, reserved, unresolved, static, wrong
/// arity, non-positional or not a name is refused instead of silently falling
/// back to the `.fromWire` / `.toWire` default.
DurableCodec? _readCodec(
  DecoratorAST node,
  Object? value, {
  required String argument,
  required String annotation,
  required int parameters,
  required String signature,
  required FileSystem? fileSystem,
}) {
  if (value == null) return null;
  final owner = node.name;
  final declare = 'declare `$argument$signature` on $owner';
  final fixHint =
      'name a public top-level function as a string, or $declare and pass '
      '#$argument';
  Never refuse(String message, {String? hint}) =>
      throw ZfaMisuseError(message, fixHint: hint ?? fixHint);
  if (value is String) {
    final name = value.trim();
    if (!codecFunctionName.hasMatch(name) || dartReservedWords.contains(name)) {
      refuse(
        '$annotation on "$owner" declares $argument: "$value", which is '
        'not a callable public name',
      );
    }
    final importUri = codecFunctionUri(node, name, fileSystem);
    if (fileSystem != null && node.origin != null && importUri == null) {
      refuse(
        '$annotation on "$owner" declares $argument: "$name", which names '
        'no public top-level function declared by the annotated library or '
        'an unprefixed import',
        hint:
            'declare a public top-level function `$name$signature` in the '
            'annotated library (or an import it names unprefixed), or '
            '$declare and pass #$argument',
      );
    }
    return DurableCodec(name, importUri: importUri);
  }
  if (value is DecoratorSymbol) {
    final name = value.name;
    if (name.contains('.') || name.startsWith('_')) {
      refuse(
        '$annotation on "$owner" declares $argument: #$name, which is '
        'not a public method on "$owner"',
        hint: '$declare and pass #$argument',
      );
    }
    final method = node.method(name);
    if (method == null) {
      refuse(
        '$annotation on "$owner" declares $argument: #$name, which names '
        'no method on "$owner"',
        hint: declare,
      );
    }
    if (method.parameters.length != parameters) {
      refuse(
        '$annotation on "$owner" declares $argument: #$name, which takes '
        '${method.parameters.length} parameter(s) instead of $parameters',
        hint: declare,
      );
    }
    if (method.isStatic) {
      refuse(
        '$annotation on "$owner" declares $argument: #$name, which is a '
        'static method on "$owner" and cannot be called on the injected '
        'declaration field',
        hint:
            'declare $name as an instance method on $owner, or name a '
            'public top-level function as a string',
      );
    }
    if (method.parameters.any(
      (parameter) => parameter.isNamed || parameter.isOptional,
    )) {
      refuse(
        '$annotation on "$owner" declares $argument: #$name, whose '
        'parameters are not all positional required',
        hint: declare,
      );
    }
    return DurableCodec(name, receiver: dependencyFieldName(owner));
  }
  refuse(
    '$annotation on "$owner" declares $argument: $value, which is not a '
    'codec name',
  );
}

/// The public name a codec string may spell: a simple identifier.
final RegExp codecFunctionName = RegExp(r'^[A-Za-z$][A-Za-z0-9_$]*$');

/// The library a named top-level codec function is called from, or null when
/// the node carries no origin (an in-memory scan) or when [fileSystem] is
/// given and no unprefixed library declares [name].
///
/// The annotated library's own declaration wins; otherwise the one import that
/// declares [name] is imported into the generated file exactly as a type from
/// that import would be. Under a [fileSystem] a name nothing declares resolves
/// to null so the caller can refuse it; without one (an in-memory scan) it
/// falls back to the annotated library, like an unresolved type does.
String? codecFunctionUri(
  DecoratorAST node,
  String name,
  FileSystem? fileSystem,
) {
  final origin = node.origin;
  if (origin == null) return null;
  if (fileSystem == null) return p.basename(origin);
  return TypeImportResolver(
    fileSystem: fileSystem,
    origin: origin,
    imports: node.imports,
  ).functionUriFor(name);
}
