import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vivahbandhan/core/enums/enums.dart';

part 'partner_preference.freezed.dart';
part 'partner_preference.g.dart';

/// Partner preference criteria used for matchmaking and search filtering.
///
/// All range fields use [double] (not Flutter's `RangeValues`) to ensure
/// serialisability with freezed / json_serializable.
@freezed
class PartnerPreference with _$PartnerPreference {
  const PartnerPreference._();

  const factory PartnerPreference({
    // ── Age range ──────────────────────────────────────────────────────
    @Default(18) double ageMin,
    @Default(40) double ageMax,

    // ── Height range (in cm) ───────────────────────────────────────────
    @Default(140) double heightMin,
    @Default(200) double heightMax,

    // ── Marital status ─────────────────────────────────────────────────
    MaritalStatus? preferredMaritalStatus,

    // ── Religion & community ───────────────────────────────────────────
    @Default([]) List<String> religions,
    @Default([]) List<String> castes,
    @Default(false) bool casteNoBar,
    @Default([]) List<String> motherTongues,

    // ── Education & career ─────────────────────────────────────────────
    @Default([]) List<String> education,
    @Default([]) List<String> occupations,
    AnnualIncome? minIncome,

    // ── Location ───────────────────────────────────────────────────────
    @Default([]) List<String> countries,
    @Default([]) List<String> states,
    @Default([]) List<String> cities,

    // ── Lifestyle ──────────────────────────────────────────────────────
    DietPreference? diet,
    SmokingHabit? smoking,
    DrinkingHabit? drinking,

    // ── Horoscope / Astrology ──────────────────────────────────────────
    String? manglikPreference,

    // ── Appearance ─────────────────────────────────────────────────────
    Complexion? preferredComplexion,

    // ── Family ─────────────────────────────────────────────────────────
    FamilyValues? familyValues,

    // ── Free-form expectations ─────────────────────────────────────────
    String? additionalExpectations,
  }) = _PartnerPreference;

  factory PartnerPreference.fromJson(Map<String, dynamic> json) =>
      _$PartnerPreferenceFromJson(json);
}
