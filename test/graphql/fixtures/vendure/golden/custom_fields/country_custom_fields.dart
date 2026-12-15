part 'country_custom_fields.zorphy.dart';import 'package:zorphy_annotation/zorphy_annotation.dart';import '../types/country.dart';@ZorphyValue() abstract class $CountryCustomFields {String? get flagEmoji;
}
extension $CountryCustomFieldsX on $Country {$CountryCustomFields? get typedCustomFields {final raw = customFields;
if (raw is! Map<String, Object?>) return null;
return $CountryCustomFields.fromWire(raw).valueOrNull;}
}
The `customFields` selection for CountryCustomFields.
const String countryCustomFieldsFragment = 'fragment CountryCustomFields on Country { customFields }';
