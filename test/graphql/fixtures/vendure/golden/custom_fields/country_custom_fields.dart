import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../types/country.dart';

part 'country_custom_fields.zorphy.dart';

@ZorphyValue()
abstract class $CountryCustomFields {
  String? get flagEmoji;
}

extension $CountryCustomFieldsX on $Country {
  CountryCustomFields? get typedCustomFields {
    final raw = customFields;
    if (raw is! Map<String, Object?>) return null;
    return CountryCustomFields.fromWire(raw).valueOrNull;
  }
}

const String countryCustomFieldsFragment =
    'fragment CountryCustomFields on Country { customFields }';
