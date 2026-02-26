import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/features/interests/presentation/providers/interest_provider.dart';

/// A dialog that allows a user to send an interest (connection request) to
/// another profile, with an optional personalised message.
///
/// The dialog enforces a daily limit for free users and shows a premium
/// upsell when the limit is reached.
///
/// Usage:
/// ```dart
/// final result = await showDialog<bool>(
///   context: context,
///   builder: (_) => SendInterestDialog(
///     toProfileId: 'abc123',
///     toProfileName: 'Priya S.',
///     toProfilePhotoUrl: 'https://...',
///     fromProfileName: 'Rahul M.',
///     fromProfilePhotoUrl: 'https://...',
///     isPremiumUser: false,
///   ),
/// );
/// ```
class SendInterestDialog extends ConsumerStatefulWidget {
  const SendInterestDialog({
    super.key,
    required this.toProfileId,
    required this.toProfileName,
    this.toProfilePhotoUrl,
    required this.fromProfileName,
    this.fromProfilePhotoUrl,
    this.isPremiumUser = false,
  });

  /// Target profile's unique ID.
  final String toProfileId;

  /// Target profile's display name.
  final String toProfileName;

  /// Target profile's photo URL.
  final String? toProfilePhotoUrl;

  /// Current user's display name.
  final String fromProfileName;

  /// Current user's photo URL.
  final String? fromProfilePhotoUrl;

  /// Whether the current user has a premium subscription.
  final bool isPremiumUser;

  @override
  ConsumerState<SendInterestDialog> createState() =>
      _SendInterestDialogState();
}

class _SendInterestDialogState extends ConsumerState<SendInterestDialog> {
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSending = false;

  static const int _maxMessageLength = 200;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (_isSending) return;

    setState(() => _isSending = true);

    final message = _messageController.text.trim().isNotEmpty
        ? _messageController.text.trim()
        : null;

    final controller = ref.read(interestControllerProvider.notifier);

    final success = await controller.sendInterest(
      toProfileId: widget.toProfileId,
      fromProfileName: widget.fromProfileName,
      toProfileName: widget.toProfileName,
      fromProfilePhotoUrl: widget.fromProfilePhotoUrl,
      toProfilePhotoUrl: widget.toProfilePhotoUrl,
      message: message,
      isPremiumUser: widget.isPremiumUser,
    );

    if (!mounted) return;

    setState(() => _isSending = false);

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interest sent successfully!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final state = ref.read(interestControllerProvider);
      if (state.isError && state.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──
              _buildHeader(),
              const SizedBox(height: 20),

              // ── Target profile info ──
              _buildTargetProfile(),
              const SizedBox(height: 20),

              // ── Message input ──
              _buildMessageInput(),
              const SizedBox(height: 8),

              // ── Character count ──
              Align(
                alignment: Alignment.centerRight,
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _messageController,
                  builder: (_, value, __) {
                    final count = value.text.length;
                    final isOver = count > _maxMessageLength;
                    return Text(
                      '$count / $_maxMessageLength',
                      style: AppTextStyles.caption.copyWith(
                        color: isOver ? AppColors.error : AppColors.textSecondaryLight,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),

              // ── Daily limit info ──
              if (!widget.isPremiumUser) _buildDailyLimitInfo(),
              const SizedBox(height: 16),

              // ── Actions ──
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.favorite, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Send Interest', style: AppTextStyles.heading4),
              Text(
                'Express your interest in connecting',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(false),
          icon: const Icon(Icons.close, color: AppColors.textSecondaryLight),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildTargetProfile() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.dividerLight),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.dividerLight,
            backgroundImage: widget.toProfilePhotoUrl != null &&
                    widget.toProfilePhotoUrl!.isNotEmpty
                ? NetworkImage(widget.toProfilePhotoUrl!)
                : null,
            child: widget.toProfilePhotoUrl == null ||
                    widget.toProfilePhotoUrl!.isEmpty
                ? const Icon(Icons.person,
                    size: 22, color: AppColors.textSecondaryLight)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.toProfileName,
                  style: AppTextStyles.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Will receive your interest',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return TextFormField(
      controller: _messageController,
      maxLines: 3,
      minLines: 2,
      maxLength: _maxMessageLength,
      buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
          const SizedBox.shrink(),
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: 'Add a personal message (optional)...',
        hintStyle: AppTextStyles.bodySmall,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dividerLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.dividerLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 12, top: 14, right: 0),
          child: Icon(Icons.edit_note, size: 20, color: AppColors.textSecondaryLight),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 40),
      ),
      style: AppTextStyles.bodyMedium,
    );
  }

  Widget _buildDailyLimitInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.info.withAlpha(15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.info.withAlpha(40)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppColors.info),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Free users can send up to ${AppConstants.maxFreeInterestsPerDay} interests per day. '
              'Upgrade to Premium for unlimited interests.',
              style: AppTextStyles.caption.copyWith(color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSending ? null : () => Navigator.of(context).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondaryLight,
              side: const BorderSide(color: AppColors.dividerLight),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: AppTextStyles.buttonSmall,
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _isSending ? null : _handleSend,
            icon: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.send, size: 18),
            label: Text(_isSending ? 'Sending...' : 'Send Interest'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: AppTextStyles.buttonSmall,
            ),
          ),
        ),
      ],
    );
  }
}
