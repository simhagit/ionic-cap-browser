import 'package:json_annotation/json_annotation.dart';

/// Biological / legal gender used for profile matching.
@JsonEnum(valueField: 'jsonValue')
enum Gender {
  @JsonValue('male')
  male('male', 'Male'),

  @JsonValue('female')
  female('female', 'Female'),

  @JsonValue('other')
  other('other', 'Other');

  const Gender(this.jsonValue, this.displayName);

  /// The value used for JSON serialization.
  final String jsonValue;

  /// A user-friendly display name.
  final String displayName;

  /// Returns the [Gender] matching the given [jsonValue], or `null` if not found.
  static Gender? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return Gender.values.cast<Gender?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
