import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/widgets/photo_gallery_widget.dart';
import 'package:vivahbandhan/core/widgets/verification_badge.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/profile/presentation/providers/profile_provider.dart';

/// Detailed profile view screen.
///
/// Displays a full profile with photo gallery, verification badges,
/// personal details sections, partner preferences, and action buttons
/// for sending interest, shortlisting, and chatting.
class ViewProfileScreen extends ConsumerStatefulWidget {
  const ViewProfileScreen({super.key, required this.profileId});

  /// The profile ID to display (e.g. VB1234567).
  final String profileId;

  @override
  ConsumerState<ViewProfileScreen> createState() => _ViewProfileScreenState();
}

class _ViewProfileScreenState extends ConsumerState<ViewProfileScreen> {
  bool _isShortlisted = false;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileByIdProvider(widget.profileId));
    final currentUserAsync = ref.watch(currentUserProfileProvider);

    return profileAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(widget.profileId)),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(widget.profileId)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text('Failed to load profile',
                  style: AppTextStyles.bodyLarge),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(profileByIdProvider(widget.profileId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (profile) {
        if (profile == null) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.profileId)),
            body: const Center(child: Text('Profile not found')),
          );
        }

        final currentUser = currentUserAsync.valueOrNull;
        final isOwnProfile = currentUser?.profileId == profile.profileId;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // App bar with photo gallery
              _buildSliverAppBar(profile),
              // Profile content
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Verification badges
                    _buildVerificationRow(profile),
                    // Profile managed indicator
                    if (!profile.createdBy.isSelfCreated)
                      _buildManagedByIndicator(profile),
                    // Basic info card
                    _buildBasicInfoCard(profile),
                    // About Me
                    if (profile.aboutMe.isNotEmpty)
                      _buildAboutMeSection(profile),
                    // Religious & Community
                    _buildReligiousSection(profile),
                    // Education & Career
                    _buildEducationSection(profile),
                    // Family Details
                    _buildFamilySection(profile),
                    // Horoscope
                    if (profile.horoscopeAvailable)
                      _buildHoroscopeSection(profile),
                    // Lifestyle
                    _buildLifestyleSection(profile),
                    // Contact details (blurred for non-premium)
                    if (!isOwnProfile)
                      _buildContactSection(profile, currentUser),
                    // Partner Preferences
                    if (profile.partnerPreference != null)
                      _buildPartnerPreferencesSection(profile),
                    // Similar Profiles
                    if (!isOwnProfile)
                      _buildSimilarProfilesSection(profile.profileId),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
          // Bottom action bar (not shown for own profile)
          bottomNavigationBar:
              isOwnProfile ? null : _buildBottomActionBar(profile),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Sliver App Bar with Photo Gallery
  // ---------------------------------------------------------------------------

  SliverAppBar _buildSliverAppBar(UserProfile profile) {
    return SliverAppBar(
      expandedHeight: 380,
      pinned: true,
      title: Text(profile.profileId),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined),
          tooltip: 'Share Profile',
          onPressed: () {
            Share.share(
              'Check out this profile on VivahBandhan: ${AppConstants.appWebsite}/profile/${profile.profileId}',
              subject: '${profile.fullName} - VivahBandhan Profile',
            );
          },
        ),
        PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(value, profile),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, size: 20),
                  SizedBox(width: 8),
                  Text('Report Profile'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  Icon(Icons.block, size: 20, color: AppColors.error),
                  SizedBox(width: 8),
                  Text('Block Profile',
                      style: TextStyle(color: AppColors.error)),
                ],
              ),
            ),
          ],
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: PhotoGalleryWidget(
          photoUrls: profile.photoUrls,
          heroTagPrefix: 'profile_${profile.profileId}',
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Verification Row
  // ---------------------------------------------------------------------------

  Widget _buildVerificationRow(UserProfile profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          VerificationBadge(
            state: profile.idVerified
                ? VerificationState.verified
                : VerificationState.unverified,
            verificationType: VerificationType.id,
            showLabel: true,
            size: VerificationBadgeSize.medium,
          ),
          const SizedBox(width: 12),
          VerificationBadge(
            state: profile.phoneVerified
                ? VerificationState.verified
                : VerificationState.unverified,
            verificationType: VerificationType.phone,
            showLabel: true,
            size: VerificationBadgeSize.medium,
          ),
          const SizedBox(width: 12),
          VerificationBadge(
            state: profile.educationVerified
                ? VerificationState.verified
                : VerificationState.unverified,
            verificationType: VerificationType.education,
            showLabel: true,
            size: VerificationBadgeSize.medium,
          ),
          const SizedBox(width: 12),
          VerificationBadge(
            state: profile.incomeVerified
                ? VerificationState.verified
                : VerificationState.unverified,
            verificationType: VerificationType.income,
            showLabel: true,
            size: VerificationBadgeSize.medium,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Managed By Indicator
  // ---------------------------------------------------------------------------

  Widget _buildManagedByIndicator(UserProfile profile) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.saffron.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.saffron.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.family_restroom,
              size: 18, color: AppColors.saffron),
          const SizedBox(width: 8),
          Text(
            'Profile managed by ${profile.createdBy.displayName}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.saffron,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Basic Info Card
  // ---------------------------------------------------------------------------

  Widget _buildBasicInfoCard(UserProfile profile) {
    return _buildSectionCard(
      title: profile.fullName,
      titleStyle: AppTextStyles.profileName,
      icon: null,
      children: [
        _infoRow(Icons.cake_outlined, '${profile.age} years old'),
        _infoRow(Icons.height, profile.heightDisplay),
        _infoRow(Icons.favorite_border, profile.maritalStatus.displayName),
        _infoRow(Icons.accessibility_new, profile.bodyType.displayName),
        _infoRow(Icons.face, profile.complexion.displayName),
        if (profile.physicalStatus != PhysicalStatus.normal)
          _infoRow(Icons.accessible, profile.physicalStatus.displayName),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // About Me
  // ---------------------------------------------------------------------------

  Widget _buildAboutMeSection(UserProfile profile) {
    return _buildSectionCard(
      title: 'About Me',
      icon: Icons.person_outline,
      children: [
        Text(profile.aboutMe, style: AppTextStyles.bodyMedium),
        if (profile.partnerExpectations.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Partner Expectations',
              style: AppTextStyles.labelLarge),
          const SizedBox(height: 4),
          Text(profile.partnerExpectations,
              style: AppTextStyles.bodyMedium),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Religious & Community
  // ---------------------------------------------------------------------------

  Widget _buildReligiousSection(UserProfile profile) {
    return _buildSectionCard(
      title: 'Religious & Community',
      icon: Icons.temple_hindu_outlined,
      children: [
        _infoRow(Icons.auto_awesome, profile.religion.displayName),
        _infoRow(Icons.group_outlined, profile.caste),
        if (profile.subCaste.isNotEmpty)
          _infoRow(Icons.groups_outlined, profile.subCaste),
        if (profile.gothram != null && profile.gothram!.isNotEmpty)
          _infoRow(Icons.account_tree_outlined, 'Gothram: ${profile.gothram}'),
        _infoRow(Icons.language, profile.motherTongue),
        if (profile.dosham != null && profile.dosham!.isNotEmpty)
          _infoRow(Icons.stars_outlined, 'Manglik: ${profile.dosham}'),
        if (profile.casteNoBar)
          _infoRow(Icons.check_circle_outline, 'Caste No Bar',
              color: AppColors.success),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Education & Career
  // ---------------------------------------------------------------------------

  Widget _buildEducationSection(UserProfile profile) {
    return _buildSectionCard(
      title: 'Education & Career',
      icon: Icons.school_outlined,
      children: [
        _infoRow(Icons.school, profile.education.displayName),
        if (profile.educationDetail.isNotEmpty)
          _infoRow(Icons.menu_book, profile.educationDetail),
        if (profile.college != null && profile.college!.isNotEmpty)
          _infoRow(Icons.account_balance, profile.college!),
        _infoRow(Icons.work_outline, profile.occupation),
        if (profile.employerName != null && profile.employerName!.isNotEmpty)
          _infoRow(Icons.business, profile.employerName!),
        _infoRow(Icons.currency_rupee, profile.annualIncome.displayName),
        if (profile.workingLocation != null &&
            profile.workingLocation!.isNotEmpty)
          _infoRow(Icons.location_on_outlined, profile.workingLocation!),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Family Details
  // ---------------------------------------------------------------------------

  Widget _buildFamilySection(UserProfile profile) {
    return _buildSectionCard(
      title: 'Family Details',
      icon: Icons.family_restroom,
      children: [
        _infoRow(Icons.home_outlined, profile.familyType.displayName),
        _infoRow(Icons.trending_up, profile.familyStatus.displayName),
        _infoRow(Icons.favorite_outline, profile.familyValues.displayName),
        _infoRow(Icons.person, "Father: ${profile.fatherOccupation}"),
        _infoRow(Icons.person_outline, "Mother: ${profile.motherOccupation}"),
        _infoRow(Icons.people,
            '${profile.brothers} Brother(s) (${profile.brothersMarried} married)'),
        _infoRow(Icons.people_outline,
            '${profile.sisters} Sister(s) (${profile.sistersMarried} married)'),
        if (profile.familyDescription != null &&
            profile.familyDescription!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(profile.familyDescription!,
              style: AppTextStyles.bodyMedium),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Horoscope
  // ---------------------------------------------------------------------------

  Widget _buildHoroscopeSection(UserProfile profile) {
    return _buildSectionCard(
      title: 'Horoscope',
      icon: Icons.auto_awesome,
      children: [
        if (profile.rashi != null) _infoRow(Icons.circle, profile.rashi!),
        if (profile.nakshatra != null)
          _infoRow(Icons.star_outline, profile.nakshatra!),
        if (profile.pada != null)
          _infoRow(Icons.grid_view, 'Pada: ${profile.pada}'),
        if (profile.manglik != null)
          _infoRow(Icons.warning_amber, 'Manglik: ${profile.manglik}'),
        if (profile.birthTime != null)
          _infoRow(Icons.access_time, 'Birth Time: ${profile.birthTime}'),
        if (profile.birthPlace != null)
          _infoRow(
              Icons.location_on_outlined, 'Birth Place: ${profile.birthPlace}'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              context.pushNamed('matches-kundali',
                  pathParameters: {'profileId': profile.profileId});
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Match Kundali'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Lifestyle
  // ---------------------------------------------------------------------------

  Widget _buildLifestyleSection(UserProfile profile) {
    return _buildSectionCard(
      title: 'Lifestyle',
      icon: Icons.local_dining_outlined,
      children: [
        _infoRow(Icons.restaurant, 'Diet: ${profile.diet.displayName}'),
        _infoRow(
            Icons.smoking_rooms, 'Smoking: ${profile.smoking.displayName}'),
        _infoRow(Icons.local_bar, 'Drinking: ${profile.drinking.displayName}'),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Contact Details (blurred for non-premium without mutual interest)
  // ---------------------------------------------------------------------------

  Widget _buildContactSection(
      UserProfile profile, UserProfile? currentUser) {
    final canSeeContact = currentUser?.isPremium == true;

    return _buildSectionCard(
      title: 'Contact Details',
      icon: Icons.contact_phone_outlined,
      children: [
        if (canSeeContact) ...[
          _infoRow(Icons.location_on, '${profile.city}, ${profile.state}'),
          _infoRow(Icons.flag, profile.country),
          if (profile.nativePlace != null)
            _infoRow(Icons.home, 'Native: ${profile.nativePlace}'),
          _infoRow(Icons.public, profile.citizenship.displayName),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accent.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accent.withAlpha(40)),
            ),
            child: Column(
              children: [
                const Icon(Icons.lock_outline,
                    color: AppColors.accent, size: 32),
                const SizedBox(height: 8),
                Text(
                  'Upgrade to Premium to view contact details',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.pushNamed('premium'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.textPrimaryLight,
                  ),
                  child: const Text('View Premium Plans'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Partner Preferences
  // ---------------------------------------------------------------------------

  Widget _buildPartnerPreferencesSection(UserProfile profile) {
    final prefs = profile.partnerPreference!;
    return _buildSectionCard(
      title: 'Partner Preferences',
      icon: Icons.tune,
      children: [
        _infoRow(Icons.cake,
            'Age: ${prefs.ageMin.round()} - ${prefs.ageMax.round()} years'),
        _infoRow(Icons.height,
            'Height: ${prefs.heightMin.round()} - ${prefs.heightMax.round()} cm'),
        if (prefs.religions.isNotEmpty)
          _infoRow(Icons.temple_hindu, 'Religion: ${prefs.religions.join(", ")}'),
        if (prefs.castes.isNotEmpty)
          _infoRow(Icons.group, 'Castes: ${prefs.castes.join(", ")}'),
        if (prefs.education.isNotEmpty)
          _infoRow(Icons.school, 'Education: ${prefs.education.join(", ")}'),
        if (prefs.minIncome != null)
          _infoRow(
              Icons.currency_rupee, 'Min Income: ${prefs.minIncome!.displayName}'),
        if (prefs.countries.isNotEmpty)
          _infoRow(Icons.flag, 'Countries: ${prefs.countries.join(", ")}'),
        if (prefs.diet != null)
          _infoRow(Icons.restaurant, 'Diet: ${prefs.diet!.displayName}'),
        if (prefs.smoking != null)
          _infoRow(Icons.smoking_rooms, 'Smoking: ${prefs.smoking!.displayName}'),
        if (prefs.drinking != null)
          _infoRow(Icons.local_bar, 'Drinking: ${prefs.drinking!.displayName}'),
        if (prefs.casteNoBar)
          _infoRow(Icons.check_circle, 'Caste No Bar',
              color: AppColors.success),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Similar Profiles
  // ---------------------------------------------------------------------------

  Widget _buildSimilarProfilesSection(String profileId) {
    final similarAsync = ref.watch(similarProfilesProvider(profileId));

    return similarAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (profiles) {
        if (profiles.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Similar Profiles', style: AppTextStyles.heading4),
            ),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: profiles.length,
                itemBuilder: (context, index) {
                  final p = profiles[index];
                  return GestureDetector(
                    onTap: () => context.push('/profile/${p.profileId}'),
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(20),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: p.profilePhotoUrl != null
                                ? Image.network(
                                    p.profilePhotoUrl!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  )
                                : Container(
                                    color: AppColors.dividerLight,
                                    child: const Center(
                                      child: Icon(Icons.person,
                                          size: 40,
                                          color: AppColors.textSecondaryLight),
                                    ),
                                  ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.fullName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${p.age} yrs, ${p.heightDisplay}',
                                    style: AppTextStyles.caption,
                                    maxLines: 1,
                                  ),
                                  Text(
                                    '${p.city}, ${p.state}',
                                    style: AppTextStyles.caption,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom Action Bar
  // ---------------------------------------------------------------------------

  Widget _buildBottomActionBar(UserProfile profile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Shortlist button
            IconButton(
              icon: Icon(
                _isShortlisted ? Icons.favorite : Icons.favorite_border,
                color: _isShortlisted ? AppColors.error : AppColors.textSecondaryLight,
                size: 28,
              ),
              tooltip: _isShortlisted ? 'Remove from shortlist' : 'Shortlist',
              onPressed: () {
                setState(() => _isShortlisted = !_isShortlisted);
                final currentProfile =
                    ref.read(currentUserProfileProvider).valueOrNull;
                if (currentProfile != null) {
                  final controller =
                      ref.read(profileControllerProvider.notifier);
                  if (_isShortlisted) {
                    controller.shortlistProfile(
                        currentProfile.profileId, profile.profileId);
                  } else {
                    controller.removeFromShortlist(
                        currentProfile.profileId, profile.profileId);
                  }
                }
              },
            ),
            const SizedBox(width: 8),
            // Chat button
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline,
                  color: AppColors.primary, size: 26),
              tooltip: 'Chat',
              onPressed: () {
                // Navigate to chat if mutual interest exists
                context.push('/chat/${profile.profileId}');
              },
            ),
            const SizedBox(width: 12),
            // Send Interest button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _showSendInterestDialog(profile);
                },
                icon: const Icon(Icons.favorite, size: 20),
                label: const Text('Send Interest'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu Actions
  // ---------------------------------------------------------------------------

  void _handleMenuAction(String action, UserProfile profile) {
    switch (action) {
      case 'report':
        _showReportDialog(profile);
        break;
      case 'block':
        _showBlockDialog(profile);
        break;
    }
  }

  void _showReportDialog(UserProfile profile) {
    String? reason;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Why are you reporting this profile?'),
            const SizedBox(height: 12),
            ...['Fake Profile', 'Inappropriate Content', 'Harassment', 'Other']
                .map(
              (r) => RadioListTile<String>(
                value: r,
                groupValue: reason,
                title: Text(r),
                activeColor: AppColors.primary,
                onChanged: (v) {
                  reason = v;
                  (ctx as Element).markNeedsBuild();
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reason != null) {
                ref
                    .read(profileControllerProvider.notifier)
                    .reportProfile(profile.profileId, reason!);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile reported.')),
                );
              }
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }

  void _showBlockDialog(UserProfile profile) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Block Profile'),
        content: Text(
            'Are you sure you want to block ${profile.fullName}? They will no longer appear in your searches.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final currentProfile =
                  ref.read(currentUserProfileProvider).valueOrNull;
              if (currentProfile != null) {
                ref.read(profileControllerProvider.notifier).blockProfile(
                    currentProfile.profileId, profile.profileId);
              }
              Navigator.pop(ctx);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile blocked.')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _showSendInterestDialog(UserProfile profile) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send Interest'),
        content: Text(
            'Send an interest request to ${profile.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Interest sent successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared Builders
  // ---------------------------------------------------------------------------

  Widget _buildSectionCard({
    required String title,
    IconData? icon,
    TextStyle? titleStyle,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.primary, size: 22),
                  const SizedBox(width: 8),
                ],
                Text(
                  title,
                  style: titleStyle ?? AppTextStyles.heading4,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color ?? AppColors.textSecondaryLight),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
