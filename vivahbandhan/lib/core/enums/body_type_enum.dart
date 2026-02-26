import 'package:json_annotation/json_annotation.dart';

/// Enum representing body type options for a matrimony profile.
@JsonEnum(valueField: 'jsonValue')
enum BodyType {
  @JsonValue('slim')
  slim('slim', 'Slim'),

  @JsonValue('average')
  average('average', 'Average'),

  @JsonValue('athletic')
  athletic('athletic', 'Athletic'),

  @JsonValue('heavy')
  heavy('heavy', 'Heavy'),

  @JsonValue('plump')
  plump('plump', 'Plump');

  const BodyType(this.jsonValue, this.displayName);

  /// The value used for JSON serialization.
  final String jsonValue;

  /// A user-friendly display name for this body type.
  final String displayName;

  /// Returns the [BodyType] matching the given [jsonValue], or `null` if not found.
  static BodyType? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return BodyType.values.cast<BodyType?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
