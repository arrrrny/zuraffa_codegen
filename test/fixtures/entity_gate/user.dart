import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'user.zorphy.dart';

/// The spec `user.zorphy.dart` is the real `zorphy build` output for: `$User`
/// with a `String` id and name, identified by `#id`.
@ZorphyEntity(principalKey: #id)
abstract class $User {
  String get id;
  String get name;
}
