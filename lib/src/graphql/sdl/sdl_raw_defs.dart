part of 'sdl_parser.dart';

/// The named kinds the first pass registers before references resolve.
enum _DefKind { scalar, object, interface, union, enum_, input }

/// One parsed top-level definition, still holding raw (unresolved) type refs.
final class _RawDef {
  _RawDef(this.kind, this.name);

  final _DefKind kind;
  final String name;
  final List<String> interfaces = <String>[];
  final List<_RawField> fields = <_RawField>[];
  final List<_RawInput> inputFields = <_RawInput>[];
  final List<String> unionMembers = <String>[];
  final List<String> enumValues = <String>[];
}

final class _RawField {
  _RawField(this.name, this.type);

  final String name;
  final _RawTypeRef type;
  final List<_RawInput> args = <_RawInput>[];
  bool isDeprecated = false;
  String? deprecationReason;
}

final class _RawInput {
  _RawInput(this.name, this.type, this.defaultValue);

  final String name;
  final _RawTypeRef type;
  final Object? defaultValue;
}

/// A type reference as written: a named type optionally wrapped in list and
/// non-null markers.
final class _RawTypeRef {
  const _RawTypeRef.named(this.name)
    : ofType = null,
      isList = false,
      isNonNull = false;
  const _RawTypeRef.list(_RawTypeRef this.ofType)
    : name = null,
      isList = true,
      isNonNull = false;
  const _RawTypeRef.nonNull(_RawTypeRef this.ofType)
    : name = null,
      isList = false,
      isNonNull = true;

  final String? name;
  final _RawTypeRef? ofType;
  final bool isList;
  final bool isNonNull;

  String render() {
    if (isNonNull) return '${ofType!.render()}!';
    if (isList) return '[${ofType!.render()}]';
    return name!;
  }
}
