import 'package:json_annotation/json_annotation.dart';

/// Enum representing possible marital statuses for a matrimony profile.
@JsonEnum(valueField: 'jsonValue')
enum MaritalStatus {
  @JsonValue('neverMarried')
  neverMarried('neverMarried', 'Never Married'),

  @JsonValue('awaitingDivorce')
  awaitingDivorce('awaitingDivorce', 'Awaiting Divorce'),

  @JsonValue('divorced')
  divorced('divorced', 'Divorced'),

  @JsonValue('widowed')
  widowed('widowed', 'Widowed'),

  @JsonValue('annulled')
  annulled('annulled', 'Annulled'),

  @JsonValue('separatedLegally')
  separatedLegally('separatedLegally', 'Legally Separated');

  const MaritalStatus(this.jsonValue, this.displayName);

  /// The value used for JSON serialization.
  final String jsonValue;

  /// A user-friendly display name for this marital status.
  final String displayName;

  /// Returns the [MaritalStatus] matching the given [jsonValue], or `null` if not found.
  static MaritalStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return MaritalStatus.values.cast<MaritalStatus?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
