import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_filters.freezed.dart';
part 'search_filters.g.dart';

/// Sort order options for search results.
enum SearchSortBy {
  relevance('relevance', 'Relevance'),
  newest('newest', 'Newest First'),
  lastActive('lastActive', 'Last Active'),
  ageAsc('ageAsc', 'Age: Low to High'),
  ageDesc('ageDesc', 'Age: High to Low');

  const SearchSortBy(this.jsonValue, this.displayName);
  final String jsonValue;
  final String displayName;
}

/// Represents the complete set of filters a user can apply when searching
/// for profiles on VivahBandhan.
///
/// All list fields default to empty (meaning "any" / no filter).
/// Numeric range fields use `null` to indicate "no limit".
@freezed
class SearchFilters with _$SearchFilters {
  const SearchFilters._();

  const factory SearchFilters({
    // ── Age Range ─────────────────────────────────────────────────────────
    @Default(18) int ageMin,
    @Default(70) int ageMax,

    // ── Height Range (in cm) ──────────────────────────────────────────────
    @Default(120) int heightMin,
    @Default(220) int heightMax,

    // ── Religion & Community ──────────────────────────────────────────────
    @Default([]) List<String> religions,
    @Default([]) List<String> castes,
    @Default([]) List<String> motherTongues,

    // ── Education & Career ────────────────────────────────────────────────
    @Default([]) List<String> educationLevels,
    @Default([]) List<String> occupations,

    // ── Annual Income Range ───────────────────────────────────────────────
    /// Income bracket index from AppConstants.annualIncomeRanges.
    int? annualIncomeMin,
    int? annualIncomeMax,

    // ── Location ──────────────────────────────────────────────────────────
    @Default([]) List<String> countries,
    @Default([]) List<String> states,
    @Default([]) List<String> cities,

    // ── Marital Status ────────────────────────────────────────────────────
    @Default([]) List<String> maritalStatuses,

    // ── Horoscope / Astrology ─────────────────────────────────────────────
    String? manglikStatus,
    String? doshamStatus,

    // ── Diet & Lifestyle ──────────────────────────────────────────────────
    @Default([]) List<String> dietPreferences,

    // ── Flags ─────────────────────────────────────────────────────────────
    @Default(false) bool photoOnly,
    @Default(false) bool verifiedOnly,
    @Default(false) bool onlineNow,

    // ── Created By ────────────────────────────────────────────────────────
    @Default([]) List<String> createdBy,

    // ── Activity ──────────────────────────────────────────────────────────
    int? activeWithinDays,

    // ── Profile ID Search ─────────────────────────────────────────────────
    String? profileId,

    // ── Sort ──────────────────────────────────────────────────────────────
    @Default(SearchSortBy.relevance) SearchSortBy sortBy,
  }) = _SearchFilters;

  factory SearchFilters.fromJson(Map<String, dynamic> json) =>
      _$SearchFiltersFromJson(json);

  // ── Convenience getters ──────────────────────────────────────────────────

  /// Returns `true` when no filters have been applied (all defaults).
  bool get isEmpty =>
      ageMin == 18 &&
      ageMax == 70 &&
      heightMin == 120 &&
      heightMax == 220 &&
      religions.isEmpty &&
      castes.isEmpty &&
      motherTongues.isEmpty &&
      educationLevels.isEmpty &&
      occupations.isEmpty &&
      annualIncomeMin == null &&
      annualIncomeMax == null &&
      countries.isEmpty &&
      states.isEmpty &&
      cities.isEmpty &&
      maritalStatuses.isEmpty &&
      manglikStatus == null &&
      doshamStatus == null &&
      dietPreferences.isEmpty &&
      !photoOnly &&
      !verifiedOnly &&
      !onlineNow &&
      createdBy.isEmpty &&
      activeWithinDays == null &&
      profileId == null &&
      sortBy == SearchSortBy.relevance;

  /// Counts the number of active (non-default) filter categories.
  int get activeFilterCount {
    int count = 0;
    if (ageMin != 18 || ageMax != 70) count++;
    if (heightMin != 120 || heightMax != 220) count++;
    if (religions.isNotEmpty) count++;
    if (castes.isNotEmpty) count++;
    if (motherTongues.isNotEmpty) count++;
    if (educationLevels.isNotEmpty) count++;
    if (occupations.isNotEmpty) count++;
    if (annualIncomeMin != null || annualIncomeMax != null) count++;
    if (countries.isNotEmpty) count++;
    if (states.isNotEmpty) count++;
    if (cities.isNotEmpty) count++;
    if (maritalStatuses.isNotEmpty) count++;
    if (manglikStatus != null) count++;
    if (doshamStatus != null) count++;
    if (dietPreferences.isNotEmpty) count++;
    if (photoOnly) count++;
    if (verifiedOnly) count++;
    if (onlineNow) count++;
    if (createdBy.isNotEmpty) count++;
    if (activeWithinDays != null) count++;
    return count;
  }

  /// Returns a human-readable summary of applied filters.
  String get filterSummary {
    final parts = <String>[];
    if (ageMin != 18 || ageMax != 70) parts.add('Age: $ageMin-$ageMax');
    if (religions.isNotEmpty) parts.add('Religion: ${religions.join(", ")}');
    if (castes.isNotEmpty) parts.add('Caste: ${castes.length} selected');
    if (motherTongues.isNotEmpty) {
      parts.add('Language: ${motherTongues.join(", ")}');
    }
    if (educationLevels.isNotEmpty) {
      parts.add('Education: ${educationLevels.length} selected');
    }
    if (occupations.isNotEmpty) {
      parts.add('Occupation: ${occupations.length} selected');
    }
    if (countries.isNotEmpty || states.isNotEmpty || cities.isNotEmpty) {
      parts.add('Location: ${[...countries, ...states, ...cities].join(", ")}');
    }
    if (maritalStatuses.isNotEmpty) {
      parts.add('Status: ${maritalStatuses.join(", ")}');
    }
    if (photoOnly) parts.add('With Photo');
    if (verifiedOnly) parts.add('Verified');
    if (onlineNow) parts.add('Online Now');
    if (parts.isEmpty) return 'No filters applied';
    return parts.join(' | ');
  }
}
