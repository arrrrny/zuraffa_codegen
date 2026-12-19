import 'package:zorphy_annotation/zorphy_annotation.dart';

import './coordinate.dart';
part 'search_result_asset.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class $SearchResultAsset {
  $Coordinate? get focalPoint;
  String get id;
  String get preview;
}
