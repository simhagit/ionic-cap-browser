import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/features/premium/presentation/providers/premium_provider.dart';
import 'package:vivahbandhan/features/privacy/presentation/providers/privacy_provider.dart';

/// Privacy settings screen with toggles and radio options for controlling
/// profile visibility, photo privacy, contact sharing, and more.
class PrivacySettingsScreen extends ConsumerStatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  ConsumerState<PrivacySettingsScreen> createState() =>
      _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState
    extends ConsumerState<PrivacySettingsScreen> {
  late PrivacySettings _settings;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _settings = const PrivacySettings();
  }

  void _initFromProvider(PrivacySettings settings) {
    if (!_initialized) {
      _settings = settings;
      _initialized = true;
    }
  }

  void _updateSettings(PrivacySettings newSettings) {
    setState(() => _settings = newSettings);
    ref.read(privacyControllerProvider.notifier).updateSettings(newSettings);
  }

  Future<void> _save() async {
    ref.read(privacyControllerProvider.notifier).updateSettings(_settings);
    await ref.read(privacyControllerProvider.notifier).save();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Privacy settings saved',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(privacySettingsProvider);
    final isPremium = ref.watch(isPremiumProvider);
    final controllerState = ref.watch(privacyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Privacy Settings',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0,
      ),
      body: settingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (loadedSettings) {
          _initFromProvider(loadedSettings);

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // -- Photo Privacy
                    _buildSectionTitle('Photo Privacy'),
                    _buildRadioGroup<PhotoPrivacyOption>(
                      value: _settings.photoPrivacy,
                      options: PhotoPrivacyOption.values,
                      labelBuilder: (opt) => opt.displayName,
                      onChanged: (val) => _updateSettings(
                        _settings.copyWith(photoPrivacy: val),
                      ),
                    ),

                    const Divider(height: 32),

                    // -- Profile Visibility
                    _buildSectionTitle('Profile Visibility'),
                    _buildRadioGroup<ProfileVisibilityOption>(
                      value: _settings.profileVisibility,
                      options: ProfileVisibilityOption.values,
                      labelBuilder: (opt) => opt.displayName,
                      onChanged: (val) => _updateSettings(
                        _settings.copyWith(profileVisibility: val),
                      ),
                    ),

                    const Divider(height: 32),

                    // -- Contact Details
                    _buildSectionTitle('Contact Details'),
                    _buildSwitchTile(
                      title: 'Show Only After Mutual Match',
                      subtitle:
                          'Contact details visible only when both sides express interest',
                      value: _settings.contactAfterMutualMatch,
                      onChanged: (val) => _updateSettings(
                        _settings.copyWith(contactAfterMutualMatch: val),
                      ),
                    ),

                    const Divider(height: 32),

                    // -- Incognito Browsing (Premium)
                    _buildSectionTitle('Incognito Browsing'),
                    _buildSwitchTile(
                      title: 'Incognito Mode',
                      subtitle:
                          'Browse profiles without appearing in their visitors list',
                      value: _settings.incognitoBrowsing,
                      onChanged: isPremium
                          ? (val) => _updateSettings(
                                _settings.copyWith(incognitoBrowsing: val),
                              )
                          : null,
                      premiumOnly: !isPremium,
                    ),

                    const Divider(height: 32),

                    // -- Activity Status
                    _buildSectionTitle('Activity Status'),
                    _buildSwitchTile(
                      title: 'Show Online Status',
                      subtitle:
                          'Let other members see when you are online',
                      value: _settings.showActivityStatus,
                      onChanged: (val) => _updateSettings(
                        _settings.copyWith(showActivityStatus: val),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSwitchTile(
                      title: 'Show Last Active Time',
                      subtitle:
                          'Display when you were last active on the app',
                      value: _settings.showLastActive,
                      onChanged: (val) => _updateSettings(
                        _settings.copyWith(showLastActive: val),
                      ),
                    ),

                    const Divider(height: 32),

                    // -- Two-Factor Authentication
                    _buildSectionTitle('Security'),
                    _buildSwitchTile(
                      title: 'Two-Factor Authentication',
                      subtitle:
                          'Add an extra layer of security to your account',
                      value: _settings.twoFactorEnabled,
                      onChanged: (val) {
                        if (val) {
                          _showTwoFactorSetupDialog();
                        } else {
                          _updateSettings(
                            _settings.copyWith(twoFactorEnabled: false),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),

              // -- Save button (fixed at bottom)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: controllerState.isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: controllerState.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Save Settings'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section title
  // ---------------------------------------------------------------------------

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimaryLight,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Radio group builder
  // ---------------------------------------------------------------------------

  Widget _buildRadioGroup<T>({
    required T value,
    required List<T> options,
    required String Function(T) labelBuilder,
    required ValueChanged<T> onChanged,
  }) {
    return Column(
      children: options.map((option) {
        return RadioListTile<T>(
          value: option,
          groupValue: value,
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
          title: Text(
            labelBuilder(option),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textPrimaryLight,
            ),
          ),
          activeColor: AppColors.primary,
          dense: true,
          contentPadding: EdgeInsets.zero,
        );
      }).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Switch tile builder
  // ---------------------------------------------------------------------------

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    ValueChanged<bool>? onChanged,
    bool premiumOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: premiumOnly
            ? AppColors.accent.withAlpha(8)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: premiumOnly
            ? Border.all(color: AppColors.accent.withAlpha(40))
            : null,
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
            if (premiumOnly)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Premium',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textSecondaryLight,
          ),
        ),
        activeColor: AppColors.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Two-factor setup dialog
  // ---------------------------------------------------------------------------

  void _showTwoFactorSetupDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Enable Two-Factor Authentication',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        content: Text(
          'A verification code will be sent to your registered phone number '
          'each time you log in. This adds an extra layer of security to '
          'your account.\n\nDo you want to proceed?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondaryLight,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.textSecondaryLight),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _updateSettings(
                _settings.copyWith(twoFactorEnabled: true),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Two-Factor Authentication enabled',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Enable',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
