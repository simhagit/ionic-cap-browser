import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/constants/indian_states.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/search/domain/entities/search_filters.dart';
import 'package:vivahbandhan/features/search/presentation/providers/search_provider.dart';

/// The main search screen where users can search by profile ID, use quick
/// filter chips, or open the advanced filter bottom sheet to refine results.
///
/// After applying filters the user is navigated to the search results screen.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _profileIdController = TextEditingController();

  @override
  void dispose() {
    _profileIdController.dispose();
    super.dispose();
  }

  // ────────────────────────────────────────────────────────────────────────
  // Actions
  // ────────────────────────────────────────────────────────────────────────

  void _searchByProfileId() {
    final id = _profileIdController.text.trim();
    if (id.isEmpty) return;

    final filters = const SearchFilters().copyWith(profileId: id);
    ref.read(searchFiltersProvider.notifier).state = filters;
    ref.read(searchResultsProvider.notifier).performSearch(filters);
    context.push('/search/results');
  }

  void _applyQuickFilter(SearchFilters filters) {
    ref.read(searchFiltersProvider.notifier).state = filters;
    ref.read(searchResultsProvider.notifier).performSearch(filters);
    context.push('/search/results');
  }

  void _openAdvancedFilters() {
    final currentFilters = ref.read(searchFiltersProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdvancedFiltersSheet(
        initialFilters: currentFilters,
        onApply: (filters) {
          ref.read(searchFiltersProvider.notifier).state = filters;
          ref.read(searchResultsProvider.notifier).performSearch(filters);
          context.push('/search/results');
        },
      ),
    );
  }

  void _navigateToSavedSearches() {
    context.push('/search/saved');
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(searchFiltersProvider);
    final activeCount = filters.activeFilterCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'Saved Searches',
            onPressed: _navigateToSavedSearches,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Search by Profile ID ──────────────────────────────────────
            _buildProfileIdSearch(),
            const SizedBox(height: 20),

            // ── Quick Filter Chips ────────────────────────────────────────
            Text(
              'Quick Filters',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 10),
            _buildQuickFilterChips(),
            const SizedBox(height: 20),

            // ── Advanced Filters Button ───────────────────────────────────
            _buildAdvancedFiltersButton(activeCount),
            const SizedBox(height: 24),

            // ── Recent Searches ───────────────────────────────────────────
            _buildRecentSearchesSection(),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Profile ID Search
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildProfileIdSearch() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _profileIdController,
        decoration: InputDecoration(
          hintText: 'Search by Profile ID (e.g. VB1234567)',
          prefixIcon: const Icon(Icons.person_search, color: AppColors.primary),
          suffixIcon: IconButton(
            icon: const Icon(Icons.search, color: AppColors.primary),
            onPressed: _searchByProfileId,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppColors.surfaceLight,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _searchByProfileId(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Quick Filter Chips
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildQuickFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _QuickFilterChip(
            label: 'Hindu',
            icon: Icons.temple_hindu_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(religions: ['hindu']),
            ),
          ),
          _QuickFilterChip(
            label: 'Age 25-30',
            icon: Icons.cake_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(ageMin: 25, ageMax: 30),
            ),
          ),
          _QuickFilterChip(
            label: 'Mumbai',
            icon: Icons.location_on_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(cities: ['Mumbai']),
            ),
          ),
          _QuickFilterChip(
            label: 'Engineers',
            icon: Icons.school_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(educationLevels: ['bTech']),
            ),
          ),
          _QuickFilterChip(
            label: 'Doctors',
            icon: Icons.local_hospital_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(educationLevels: ['mbbs']),
            ),
          ),
          _QuickFilterChip(
            label: 'Verified',
            icon: Icons.verified_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(verifiedOnly: true),
            ),
          ),
          _QuickFilterChip(
            label: 'With Photo',
            icon: Icons.photo_camera_outlined,
            onTap: () => _applyQuickFilter(
              const SearchFilters(photoOnly: true),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Advanced Filters Button
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildAdvancedFiltersButton(int activeCount) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _openAdvancedFilters,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.tune, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Advanced Filters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (activeCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$activeCount',
                  style: const TextStyle(
                    color: AppColors.textPrimaryLight,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Recent Searches
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildRecentSearchesSection() {
    final savedSearches = ref.watch(savedSearchesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Searches',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            TextButton(
              onPressed: _navigateToSavedSearches,
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        savedSearches.when(
          data: (searches) {
            if (searches.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 48,
                      color: AppColors.textSecondaryLight.withAlpha(120),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'No recent searches',
                      style: TextStyle(
                        color: AppColors.textSecondaryLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }

            // Show up to 3 recent searches.
            final recentSearches = searches.take(3).toList();
            return Column(
              children: recentSearches.map((savedSearch) {
                return _RecentSearchTile(
                  name: savedSearch.name,
                  filterSummary: savedSearch.filters.filterSummary,
                  resultCount: savedSearch.resultCount,
                  onTap: () {
                    ref.read(searchFiltersProvider.notifier).state =
                        savedSearch.filters;
                    ref
                        .read(searchResultsProvider.notifier)
                        .performSearch(savedSearch.filters);
                    context.push('/search/results');
                  },
                );
              }).toList(),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
            ),
          ),
          error: (_, __) => const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Could not load recent searches.',
              style: TextStyle(color: AppColors.textSecondaryLight),
            ),
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Quick Filter Chip
// ══════════════════════════════════════════════════════════════════════════════

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 18, color: AppColors.primary),
        label: Text(label),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimaryLight,
        ),
        backgroundColor: AppColors.primary.withAlpha(15),
        side: BorderSide(color: AppColors.primary.withAlpha(40)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        onPressed: onTap,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Recent Search Tile
// ══════════════════════════════════════════════════════════════════════════════

class _RecentSearchTile extends StatelessWidget {
  const _RecentSearchTile({
    required this.name,
    required this.filterSummary,
    this.resultCount,
    required this.onTap,
  });

  final String name;
  final String filterSummary;
  final int? resultCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.history, color: AppColors.primary, size: 20),
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          filterSummary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: resultCount != null
            ? Text(
                '$resultCount results',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondaryLight,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Advanced Filters Bottom Sheet
// ══════════════════════════════════════════════════════════════════════════════

class _AdvancedFiltersSheet extends StatefulWidget {
  const _AdvancedFiltersSheet({
    required this.initialFilters,
    required this.onApply,
  });

  final SearchFilters initialFilters;
  final ValueChanged<SearchFilters> onApply;

  @override
  State<_AdvancedFiltersSheet> createState() => _AdvancedFiltersSheetState();
}

class _AdvancedFiltersSheetState extends State<_AdvancedFiltersSheet> {
  late SearchFilters _filters;

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters;
  }

  void _updateFilters(SearchFilters Function(SearchFilters) updater) {
    setState(() {
      _filters = updater(_filters);
    });
  }

  void _resetFilters() {
    setState(() {
      _filters = const SearchFilters();
    });
  }

  void _applyFilters() {
    Navigator.of(context).pop();
    widget.onApply(_filters);
  }

  /// Converts centimetres to a human-readable height string (e.g. "5'4\"").
  String _formatHeight(int cm) {
    final totalInches = (cm / 2.54).round();
    final feet = totalInches ~/ 12;
    final inches = totalInches % 12;
    return "$feet'$inches\" ($cm cm)";
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Handle ──────────────────────────────────────────────────────
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),

          // ── Header ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Advanced Filters',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text(
                    'Reset',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),

          // ── Scrollable Filters ──────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: bottomInset + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAgeRangeSection(),
                  const _SectionDivider(),
                  _buildHeightRangeSection(),
                  const _SectionDivider(),
                  _buildReligionSection(),
                  const _SectionDivider(),
                  _buildCasteSection(),
                  const _SectionDivider(),
                  _buildMotherTongueSection(),
                  const _SectionDivider(),
                  _buildEducationSection(),
                  const _SectionDivider(),
                  _buildOccupationSection(),
                  const _SectionDivider(),
                  _buildAnnualIncomeSection(),
                  const _SectionDivider(),
                  _buildLocationSection(),
                  const _SectionDivider(),
                  _buildMaritalStatusSection(),
                  const _SectionDivider(),
                  _buildManglikDoshamSection(),
                  const _SectionDivider(),
                  _buildDietPreferenceSection(),
                  const _SectionDivider(),
                  _buildTogglesSection(),
                  const _SectionDivider(),
                  _buildCreatedBySection(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ── Apply Button ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resetFilters,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Reset',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Apply Filters',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_filters.activeFilterCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_filters.activeFilterCount}',
                              style: const TextStyle(
                                color: AppColors.textPrimaryLight,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Age Range
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildAgeRangeSection() {
    return _FilterSection(
      title: 'Age Range',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_filters.ageMin} yrs',
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              Text('${_filters.ageMax} yrs',
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          RangeSlider(
            values: RangeValues(
              _filters.ageMin.toDouble(),
              _filters.ageMax.toDouble(),
            ),
            min: 18,
            max: 70,
            divisions: 52,
            activeColor: AppColors.primary,
            labels: RangeLabels(
              '${_filters.ageMin}',
              '${_filters.ageMax}',
            ),
            onChanged: (values) {
              _updateFilters((f) => f.copyWith(
                    ageMin: values.start.round(),
                    ageMax: values.end.round(),
                  ));
            },
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Height Range
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildHeightRangeSection() {
    return _FilterSection(
      title: 'Height Range',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatHeight(_filters.heightMin),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                _formatHeight(_filters.heightMax),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          RangeSlider(
            values: RangeValues(
              _filters.heightMin.toDouble(),
              _filters.heightMax.toDouble(),
            ),
            min: 120,
            max: 220,
            divisions: 100,
            activeColor: AppColors.primary,
            labels: RangeLabels(
              _formatHeight(_filters.heightMin),
              _formatHeight(_filters.heightMax),
            ),
            onChanged: (values) {
              _updateFilters((f) => f.copyWith(
                    heightMin: values.start.round(),
                    heightMax: values.end.round(),
                  ));
            },
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Religion
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildReligionSection() {
    return _FilterSection(
      title: 'Religion',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: Religion.values.map((religion) {
          final isSelected =
              _filters.religions.contains(religion.jsonValue);
          return FilterChip(
            label: Text(religion.displayName),
            selected: isSelected,
            onSelected: (selected) {
              final updated = List<String>.from(_filters.religions);
              if (selected) {
                updated.add(religion.jsonValue);
              } else {
                updated.remove(religion.jsonValue);
              }
              _updateFilters((f) => f.copyWith(religions: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 13,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Caste (filtered by selected religions)
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildCasteSection() {
    // Collect castes from selected religions, or show all if none selected.
    final availableCastes = <String>{};
    if (_filters.religions.isNotEmpty) {
      for (final religionKey in _filters.religions) {
        final religion = Religion.fromJsonValue(religionKey);
        if (religion != null) {
          final castes = AppConstants.castesByReligion[religion];
          if (castes != null) availableCastes.addAll(castes);
        }
      }
    } else {
      for (final castes in AppConstants.castesByReligion.values) {
        availableCastes.addAll(castes);
      }
    }

    final sortedCastes = availableCastes.toList()..sort();

    return _FilterSection(
      title: 'Caste',
      subtitle: _filters.religions.isNotEmpty
          ? 'Filtered by selected religions'
          : null,
      child: sortedCastes.isEmpty
          ? const Text(
              'Select a religion first to see castes.',
              style: TextStyle(
                color: AppColors.textSecondaryLight,
                fontSize: 13,
              ),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sortedCastes.map((caste) {
                final isSelected = _filters.castes.contains(caste);
                return FilterChip(
                  label: Text(caste),
                  selected: isSelected,
                  onSelected: (selected) {
                    final updated = List<String>.from(_filters.castes);
                    if (selected) {
                      updated.add(caste);
                    } else {
                      updated.remove(caste);
                    }
                    _updateFilters((f) => f.copyWith(castes: updated));
                  },
                  selectedColor: AppColors.primary.withAlpha(30),
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimaryLight,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Mother Tongue
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildMotherTongueSection() {
    return _FilterSection(
      title: 'Mother Tongue',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: AppConstants.motherTongues.map((tongue) {
          final isSelected = _filters.motherTongues.contains(tongue);
          return FilterChip(
            label: Text(tongue),
            selected: isSelected,
            onSelected: (selected) {
              final updated = List<String>.from(_filters.motherTongues);
              if (selected) {
                updated.add(tongue);
              } else {
                updated.remove(tongue);
              }
              _updateFilters((f) => f.copyWith(motherTongues: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 13,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Education
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildEducationSection() {
    return _FilterSection(
      title: 'Education',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: Education.values.map((edu) {
          final isSelected =
              _filters.educationLevels.contains(edu.jsonValue);
          return FilterChip(
            label: Text(edu.displayName),
            selected: isSelected,
            onSelected: (selected) {
              final updated = List<String>.from(_filters.educationLevels);
              if (selected) {
                updated.add(edu.jsonValue);
              } else {
                updated.remove(edu.jsonValue);
              }
              _updateFilters(
                  (f) => f.copyWith(educationLevels: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 12,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Occupation
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildOccupationSection() {
    return _FilterSection(
      title: 'Occupation',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: AppConstants.occupations.map((occ) {
          final isSelected = _filters.occupations.contains(occ);
          return FilterChip(
            label: Text(occ),
            selected: isSelected,
            onSelected: (selected) {
              final updated = List<String>.from(_filters.occupations);
              if (selected) {
                updated.add(occ);
              } else {
                updated.remove(occ);
              }
              _updateFilters((f) => f.copyWith(occupations: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 12,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Annual Income
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildAnnualIncomeSection() {
    final incomeOptions = AnnualIncome.values
        .where((i) => i != AnnualIncome.notSpecified)
        .toList();

    return _FilterSection(
      title: 'Annual Income Range',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<int>(
            value: _filters.annualIncomeMin,
            decoration: InputDecoration(
              labelText: 'Minimum Income',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Any')),
              ...incomeOptions.map((income) {
                return DropdownMenuItem(
                  value: income.index,
                  child: Text(income.displayName),
                );
              }),
            ],
            onChanged: (value) {
              _updateFilters((f) => f.copyWith(annualIncomeMin: value));
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _filters.annualIncomeMax,
            decoration: InputDecoration(
              labelText: 'Maximum Income',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Any')),
              ...incomeOptions.map((income) {
                return DropdownMenuItem(
                  value: income.index,
                  child: Text(income.displayName),
                );
              }),
            ],
            onChanged: (value) {
              _updateFilters((f) => f.copyWith(annualIncomeMax: value));
            },
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Location (Cascading: Country > State > City)
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildLocationSection() {
    // For now we support India as the primary country.
    final selectedCountry =
        _filters.countries.isNotEmpty ? _filters.countries.first : null;
    final isIndia =
        selectedCountry == null || selectedCountry == 'India';

    // Get states based on country selection.
    final availableStates = isIndia ? IndianStates.indianStates : <String>[];

    // Get cities based on selected states.
    final availableCities = <String>[];
    if (_filters.states.isNotEmpty) {
      for (final state in _filters.states) {
        final cities = IndianStates.citiesByState[state];
        if (cities != null) availableCities.addAll(cities);
      }
    }

    return _FilterSection(
      title: 'Location',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Country dropdown
          DropdownButtonFormField<String>(
            value: selectedCountry,
            decoration: InputDecoration(
              labelText: 'Country',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Any Country')),
              DropdownMenuItem(value: 'India', child: Text('India')),
              DropdownMenuItem(value: 'USA', child: Text('USA')),
              DropdownMenuItem(value: 'UK', child: Text('UK')),
              DropdownMenuItem(value: 'Canada', child: Text('Canada')),
              DropdownMenuItem(value: 'Australia', child: Text('Australia')),
              DropdownMenuItem(value: 'UAE', child: Text('UAE')),
              DropdownMenuItem(
                  value: 'Singapore', child: Text('Singapore')),
              DropdownMenuItem(value: 'Germany', child: Text('Germany')),
              DropdownMenuItem(
                  value: 'New Zealand', child: Text('New Zealand')),
            ],
            onChanged: (value) {
              _updateFilters((f) => f.copyWith(
                    countries: value != null ? [value] : [],
                    states: [],
                    cities: [],
                  ));
            },
          ),
          const SizedBox(height: 12),

          // State multi-select (for India)
          if (isIndia && availableStates.isNotEmpty) ...[
            const Text(
              'State',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableStates.map((state) {
                final isSelected = _filters.states.contains(state);
                return FilterChip(
                  label: Text(state),
                  selected: isSelected,
                  onSelected: (selected) {
                    final updatedStates =
                        List<String>.from(_filters.states);
                    if (selected) {
                      updatedStates.add(state);
                    } else {
                      updatedStates.remove(state);
                    }
                    // Also clear cities if state changes.
                    _updateFilters((f) => f.copyWith(
                          states: updatedStates,
                          cities: [],
                        ));
                  },
                  selectedColor: AppColors.primary.withAlpha(30),
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimaryLight,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],

          // City multi-select (filtered by selected states)
          if (availableCities.isNotEmpty) ...[
            const Text(
              'City',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableCities.map((city) {
                final isSelected = _filters.cities.contains(city);
                return FilterChip(
                  label: Text(city),
                  selected: isSelected,
                  onSelected: (selected) {
                    final updatedCities =
                        List<String>.from(_filters.cities);
                    if (selected) {
                      updatedCities.add(city);
                    } else {
                      updatedCities.remove(city);
                    }
                    _updateFilters(
                        (f) => f.copyWith(cities: updatedCities));
                  },
                  selectedColor: AppColors.primary.withAlpha(30),
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimaryLight,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Marital Status
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildMaritalStatusSection() {
    return _FilterSection(
      title: 'Marital Status',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: MaritalStatus.values.map((status) {
          final isSelected =
              _filters.maritalStatuses.contains(status.jsonValue);
          return FilterChip(
            label: Text(status.displayName),
            selected: isSelected,
            onSelected: (selected) {
              final updated =
                  List<String>.from(_filters.maritalStatuses);
              if (selected) {
                updated.add(status.jsonValue);
              } else {
                updated.remove(status.jsonValue);
              }
              _updateFilters(
                  (f) => f.copyWith(maritalStatuses: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 13,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Manglik / Dosham
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildManglikDoshamSection() {
    return _FilterSection(
      title: 'Manglik / Dosham',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Manglik Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [null, ...AppConstants.manglikOptions].map((option) {
              final isSelected = _filters.manglikStatus == option;
              return ChoiceChip(
                label: Text(option ?? 'Any'),
                selected: isSelected,
                onSelected: (_) {
                  _updateFilters(
                      (f) => f.copyWith(manglikStatus: option));
                },
                selectedColor: AppColors.primary.withAlpha(30),
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textPrimaryLight,
                  fontSize: 13,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Dosham Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [null, 'Yes', 'No', "Don't Know"].map((option) {
              final isSelected = _filters.doshamStatus == option;
              return ChoiceChip(
                label: Text(option ?? 'Any'),
                selected: isSelected,
                onSelected: (_) {
                  _updateFilters(
                      (f) => f.copyWith(doshamStatus: option));
                },
                selectedColor: AppColors.primary.withAlpha(30),
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textPrimaryLight,
                  fontSize: 13,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Diet Preference
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildDietPreferenceSection() {
    return _FilterSection(
      title: 'Diet Preference',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: DietPreference.values
            .where((d) => d != DietPreference.doesNotMatter)
            .map((diet) {
          final isSelected =
              _filters.dietPreferences.contains(diet.jsonValue);
          return FilterChip(
            label: Text(diet.displayName),
            selected: isSelected,
            onSelected: (selected) {
              final updated =
                  List<String>.from(_filters.dietPreferences);
              if (selected) {
                updated.add(diet.jsonValue);
              } else {
                updated.remove(diet.jsonValue);
              }
              _updateFilters(
                  (f) => f.copyWith(dietPreferences: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 13,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Toggles: Photo Only, Verified Only, Online Now
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildTogglesSection() {
    return _FilterSection(
      title: 'Quick Filters',
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('With Photo Only'),
            subtitle: const Text('Show profiles that have a photo'),
            value: _filters.photoOnly,
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (value) {
              _updateFilters((f) => f.copyWith(photoOnly: value));
            },
          ),
          SwitchListTile(
            title: const Text('Verified Profiles Only'),
            subtitle: const Text('Show ID-verified profiles'),
            value: _filters.verifiedOnly,
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (value) {
              _updateFilters((f) => f.copyWith(verifiedOnly: value));
            },
          ),
          SwitchListTile(
            title: const Text('Online Now'),
            subtitle: const Text('Show profiles active in last 15 minutes'),
            value: _filters.onlineNow,
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (value) {
              _updateFilters((f) => f.copyWith(onlineNow: value));
            },
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Created By
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildCreatedBySection() {
    return _FilterSection(
      title: 'Profile Created By',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: CreatedBy.values.map((creator) {
          final isSelected =
              _filters.createdBy.contains(creator.jsonValue);
          return FilterChip(
            label: Text(creator.displayName),
            selected: isSelected,
            onSelected: (selected) {
              final updated = List<String>.from(_filters.createdBy);
              if (selected) {
                updated.add(creator.jsonValue);
              } else {
                updated.remove(creator.jsonValue);
              }
              _updateFilters((f) => f.copyWith(createdBy: updated));
            },
            selectedColor: AppColors.primary.withAlpha(30),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color:
                  isSelected ? AppColors.primary : AppColors.textPrimaryLight,
              fontSize: 13,
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Shared Filter Section Widget
// ══════════════════════════════════════════════════════════════════════════════

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryLight,
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Section Divider
// ══════════════════════════════════════════════════════════════════════════════

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Divider(height: 1, color: AppColors.dividerLight),
    );
  }
}
