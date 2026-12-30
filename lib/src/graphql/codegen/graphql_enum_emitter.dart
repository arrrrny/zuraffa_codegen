import 'package:code_builder/code_builder.dart';

import '../mapping/dart_type_namer.dart';
import '../types/graphql_type.dart';

/// Emits a Dart `enum` from a GraphQL ENUM type.
///
/// GraphQL enum values are wire tokens (`TRY`, `SHIPPING_DELAY`); Dart members
/// are camelCase (reserved words escaped) and keep the wire token beside them,
/// so a decode is one table lookup and an encode is the member's own token.
/// An unknown wire token is a hard [ArgumentError]: a value the client does not
/// know is a schema drift the caller must see, never a silently swallowed
/// enum. Output is 100% `package:code_builder`.
class GraphqlEnumEmitter {
  const GraphqlEnumEmitter();

  /// Emits the enum for [type].
  Library emit(GraphQLEnumType type) {
    final className = DartTypeNamer.className(type.name);
    final members = _members(type.values);
    return Library(
      (b) => b.body.add(
        Enum(
          (e) => e
            ..name = className
            ..values.addAll([
              for (final member in members)
                EnumValue(
                  (v) => v
                    ..name = member.dartName
                    ..arguments.add(literalString(member.wire)),
                ),
            ])
            ..fields.add(
              Field(
                (f) => f
                  ..name = 'wire'
                  ..modifier = FieldModifier.final$
                  ..type = refer('String'),
              ),
            )
            ..constructors.add(
              Constructor(
                (c) => c
                  ..constant = true
                  ..requiredParameters.add(
                    Parameter(
                      (p) => p
                        ..name = 'wire'
                        ..toThis = true,
                    ),
                  ),
              ),
            )
            ..fields.add(
              Field(
                (f) => f
                  ..name = '_byWire'
                  ..modifier = FieldModifier.constant
                  ..static = true
                  ..type = refer('Map<String, $className>')
                  ..assignment = literalMap({
                    for (final member in members)
                      member.wire: refer(className).property(member.dartName),
                  }).code,
              ),
            )
            ..methods.addAll([
              Method(
                (m) => m
                  ..name = 'fromWire'
                  ..static = true
                  ..returns = refer(className)
                  ..requiredParameters.add(
                    Parameter(
                      (p) => p
                        ..name = 'wire'
                        ..type = refer('String'),
                    ),
                  )
                  ..body = refer('_byWire')
                      .index(refer('wire'))
                      .ifNullThen(
                        CodeExpression(
                          Code(
                            "(throw ArgumentError.value(wire, 'wire', "
                            "'Unknown $className'))",
                          ),
                        ),
                      )
                      .returned
                      .statement,
              ),
              Method(
                (m) => m
                  ..name = 'toWire'
                  ..returns = refer('String')
                  ..body = refer('wire').returned.statement,
              ),
            ]),
        ),
      ),
    );
  }

  /// One Dart member per wire value, in declaration order, de-duplicated.
  ///
  /// The member keeps the GraphQL wire token verbatim whenever that token is a
  /// usable Dart identifier (`USD`, `SHIPPING_DELAY`): zorphy's enum codec
  /// resolves an enum field with `values.byName`, so a member renamed to
  /// camelCase would fail to decode the server's value. A token that is a
  /// reserved word, collides with the enum's own members or the implicit
  /// `Enum` members, or starts with `_` is escaped with the documented `$`
  /// suffix and keeps its wire token in [wire].
  static String _constantName(String wire) {
    final verbatim = _isDartIdentifier(wire) && !DartTypeNamer.isReserved(wire);
    var sanitized = verbatim ? wire : DartTypeNamer.fieldName(wire);
    final escaped = sanitized.startsWith('_') || _collides(sanitized);
    if (sanitized.startsWith('_')) {
      // A leading underscore would make the constant private; drop it and
      // mark the rewrite with `$` instead of emitting a private constant.
      sanitized = sanitized.replaceAll(RegExp(r'^_+'), '');
      if (sanitized.isEmpty) sanitized = 'value';
    }
    if (escaped) sanitized = '$sanitized\$';
    return sanitized;
  }

  /// Names a Dart enum constant shares with the enum's own members (the
  /// `wire` field, the `fromWire` / `toWire` methods, the `_byWire` map) or
  /// with an implicit `Enum` member — each would be a duplicate identifier.
  static bool _collides(String name) => _reservedConstantNames.contains(name);

  static const Set<String> _reservedConstantNames = {
    // The universal implicit-`Enum` + codec-member names, shared with
    // `DartTypeNamer.enumConstantCollisions` so `TypeMapper.enumValue` and
    // this emitter cannot disagree on the collision set.
    ...DartTypeNamer.enumConstantCollisions,
    // This emitter's own generated map field. A member can never equal it (a
    // leading `_` would be escaped), kept here so the emitter's set is unchanged.
    '_byWire',
  };

  static List<_EnumMember> _members(List<String> wireValues) {
    final used = <String>{};
    final members = <_EnumMember>[];
    for (final wire in wireValues) {
      final base = _constantName(wire);
      var name = base;
      var suffix = 2;
      while (!used.add(name)) {
        name = '$base\$$suffix';
        suffix += 1;
      }
      members.add(_EnumMember(name, wire));
    }
    return members;
  }
}

/// Whether [value] is a valid Dart identifier (letters, digits, `_`, `$`).
bool _isDartIdentifier(String value) =>
    RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$').hasMatch(value);

final class _EnumMember {
  const _EnumMember(this.dartName, this.wire);

  final String dartName;
  final String wire;
}
