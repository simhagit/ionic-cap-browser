import 'package:json_annotation/json_annotation.dart';

/// Enum representing all major religions practiced in India.
@JsonEnum(valueField: 'jsonValue')
enum Religion {
  @JsonValue('hindu')
  hindu('hindu', 'Hindu'),

  @JsonValue('muslim')
  muslim('muslim', 'Muslim'),

  @JsonValue('christian')
  christian('christian', 'Christian'),

  @JsonValue('sikh')
  sikh('sikh', 'Sikh'),

  @JsonValue('buddhist')
  buddhist('buddhist', 'Buddhist'),

  @JsonValue('jain')
  jain('jain', 'Jain'),

  @JsonValue('parsi')
  parsi('parsi', 'Parsi / Zoroastrian'),

  @JsonValue('jewish')
  jewish('jewish', 'Jewish'),

  @JsonValue('bahai')
  bahai('bahai', "Baha'i"),

  @JsonValue('spiritual')
  spiritual('spiritual', 'Spiritual - Not Religious'),

  @JsonValue('interfaith')
  interfaith('interfaith', 'Inter-Faith'),

  @JsonValue('noReligion')
  noReligion('noReligion', 'No Religion'),

  @JsonValue('other')
  other('other', 'Other');

  const Religion(this.jsonValue, this.displayName);

  /// The value used for JSON serialization.
  final String jsonValue;

  /// A user-friendly display name for this religion.
  final String displayName;

  /// Returns the [Religion] matching the given [jsonValue], or `null` if not found.
  static Religion? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return Religion.values.cast<Religion?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
