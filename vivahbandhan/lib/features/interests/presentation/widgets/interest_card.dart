import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/interests/domain/entities/interest.dart';

/// The visual context in which the [InterestCard] is rendered.
///
/// Different contexts show different action buttons and layout nuances.
enum InterestCardContext {
  /// Card shown in the "Received" tab.
  received,

  /// Card shown in the "Sent" tab.
  sent,

  /// Card shown in the "Accepted / Mutual" tab.
  accepted,

  /// Card shown in the "Declined" tab.
  declined,
}

/// A reusable card widget that displays a single interest / connection request.
///
/// Adapts its action buttons and status indicators based on [context].
/// Designed to be used inside list views across all interest-related screens.
class InterestCard extends StatefulWidget {
  const InterestCard({
    super.key,
    required this.interest,
    required this.context,
    this.onAccept,
    this.onDecline,
    this.onViewProfile,
    this.onWithdraw,
    this.onSendReminder,
    this.onChat,
    this.onViewContact,
    this.isPremiumUser = false,
  });

  /// The interest entity to display.
  final Interest interest;

  /// Determines which set of actions and status chips to show.
  final InterestCardContext context;

  // ── Callbacks ────────────────────────────────────────────────────────────

  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onViewProfile;
  final VoidCallback? onWithdraw;
  final VoidCallback? onSendReminder;
  final VoidCallback? onChat;
  final VoidCallback? onViewContact;
  final bool isPremiumUser;

  @override
  State<InterestCard> createState() => _InterestCardState();
}

class _InterestCardState extends State<InterestCard> {
  bool _isMessageExpanded = false;

  // ── Helpers ─────────────────────────────────────────────────────────────

  /// Returns the display name of the *other* profile depending on context.
  String get _displayName {
    switch (widget.context) {
      case InterestCardContext.received:
        return widget.interest.fromProfileName;
      case InterestCardContext.sent:
      case InterestCardContext.accepted:
      case InterestCardContext.declined:
        // For declined we show minimal info but still need a name reference.
        return widget.interest.toProfileName;
    }
  }

  /// Returns the photo URL of the *other* profile.
  String? get _photoUrl {
    switch (widget.context) {
      case InterestCardContext.received:
        return widget.interest.fromProfilePhotoUrl;
      case InterestCardContext.sent:
      case InterestCardContext.accepted:
      case InterestCardContext.declined:
        return widget.interest.toProfilePhotoUrl;
    }
  }

  /// Whether the interest has a personal message attached.
  bool get _hasMessage =>
      widget.interest.message != null &&
      widget.interest.message!.trim().isNotEmpty;

  /// Whether this is a "new" (unviewed) received interest.
  bool get _isNew =>
      widget.context == InterestCardContext.received &&
      !widget.interest.isViewed &&
      widget.interest.isPending;

  /// Whether the sent interest has been pending for more than 7 days.
  bool get _canSendReminder {
    if (widget.context != InterestCardContext.sent) return false;
    if (!widget.interest.isPending) return false;
    final daysSinceSent =
        DateTime.now().difference(widget.interest.sentAt).inDays;
    return daysSinceSent >= 7;
  }

  // ── Status colours ──────────────────────────────────────────────────────

  Color _statusColor(InterestStatus status) {
    switch (status) {
      case InterestStatus.pending:
        return AppColors.warning;
      case InterestStatus.accepted:
        return AppColors.success;
      case InterestStatus.declined:
        return AppColors.error;
      case InterestStatus.withdrawn:
        return AppColors.textSecondaryLight;
      case InterestStatus.expired:
        return AppColors.textSecondaryLight;
      case InterestStatus.blocked:
        return AppColors.textSecondaryLight;
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: _isNew ? 3 : 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: _isNew
            ? const BorderSide(color: AppColors.primary, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onViewProfile,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top row: photo + info + badge ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatar(),
                  const SizedBox(width: 12),
                  Expanded(child: _buildInfoColumn()),
                  if (_isNew) _buildNewBadge(),
                ],
              ),

              // ── Personal message ──
              if (_hasMessage) ...[
                const SizedBox(height: 10),
                _buildMessageSection(),
              ],

              // ── Action buttons ──
              const SizedBox(height: 10),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Avatar ──────────────────────────────────────────────────────────────

  Widget _buildAvatar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 64,
        height: 64,
        child: _photoUrl != null && _photoUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: _photoUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppColors.dividerLight,
                  child: const Icon(Icons.person,
                      size: 28, color: AppColors.textSecondaryLight),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.dividerLight,
                  child: const Icon(Icons.broken_image_outlined,
                      size: 28, color: AppColors.textSecondaryLight),
                ),
              )
            : Container(
                color: AppColors.dividerLight,
                child: const Icon(Icons.person,
                    size: 32, color: AppColors.textSecondaryLight),
              ),
      ),
    );
  }

  // ── Info column ─────────────────────────────────────────────────────────

  Widget _buildInfoColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name
        Text(
          _displayName,
          style: AppTextStyles.labelLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),

        // Timestamp
        Text(
          timeago.format(widget.interest.sentAt),
          style: AppTextStyles.caption,
        ),

        // Status chip (for sent / declined tabs)
        if (widget.context == InterestCardContext.sent ||
            widget.context == InterestCardContext.declined) ...[
          const SizedBox(height: 6),
          _buildStatusChip(),
        ],

        // Matched date (for accepted tab)
        if (widget.context == InterestCardContext.accepted &&
            widget.interest.respondedAt != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.handshake_outlined,
                  size: 14, color: AppColors.success),
              const SizedBox(width: 4),
              Text(
                'Matched ${timeago.format(widget.interest.respondedAt!)}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // ── Status chip ─────────────────────────────────────────────────────────

  Widget _buildStatusChip() {
    final status = widget.interest.status;
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(80), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          // "Viewed" indicator for sent interests
          if (widget.context == InterestCardContext.sent &&
              widget.interest.isViewed &&
              status == InterestStatus.pending) ...[
            const SizedBox(width: 6),
            Icon(Icons.visibility, size: 12, color: AppColors.info),
            const SizedBox(width: 2),
            Text(
              'Viewed',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.info,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── "New" badge ─────────────────────────────────────────────────────────

  Widget _buildNewBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'NEW',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ── Personal message section ────────────────────────────────────────────

  Widget _buildMessageSection() {
    final message = widget.interest.message!;
    final isLong = message.length > 100;

    return GestureDetector(
      onTap: isLong ? () => setState(() => _isMessageExpanded = !_isMessageExpanded) : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.dividerLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.message_outlined,
                    size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  'Personal Message',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                if (isLong) ...[
                  const Spacer(),
                  Icon(
                    _isMessageExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    size: 18,
                    color: AppColors.textSecondaryLight,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimaryLight,
                height: 1.4,
              ),
              maxLines: _isMessageExpanded ? null : 2,
              overflow:
                  _isMessageExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ── Actions ─────────────────────────────────────────────────────────────

  Widget _buildActions() {
    switch (widget.context) {
      case InterestCardContext.received:
        return _buildReceivedActions();
      case InterestCardContext.sent:
        return _buildSentActions();
      case InterestCardContext.accepted:
        return _buildAcceptedActions();
      case InterestCardContext.declined:
        return _buildDeclinedActions();
    }
  }

  Widget _buildReceivedActions() {
    if (!widget.interest.isPending) {
      // Already responded -- show status only.
      return Row(
        children: [
          _buildStatusChip(),
          const Spacer(),
          _buildOutlinedButton(
            label: 'View Profile',
            icon: Icons.person_outline,
            onTap: widget.onViewProfile,
          ),
        ],
      );
    }

    return Row(
      children: [
        // Accept
        Expanded(
          child: _buildFilledButton(
            label: 'Accept',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
            onTap: widget.onAccept,
          ),
        ),
        const SizedBox(width: 8),
        // Decline
        Expanded(
          child: _buildFilledButton(
            label: 'Decline',
            icon: Icons.cancel_outlined,
            color: AppColors.error,
            onTap: widget.onDecline,
          ),
        ),
        const SizedBox(width: 8),
        // View Profile
        _buildOutlinedButton(
          label: 'View Profile',
          icon: Icons.person_outline,
          onTap: widget.onViewProfile,
        ),
      ],
    );
  }

  Widget _buildSentActions() {
    return Row(
      children: [
        if (widget.interest.isPending) ...[
          _buildOutlinedButton(
            label: 'Withdraw',
            icon: Icons.undo,
            onTap: widget.onWithdraw,
            color: AppColors.textSecondaryLight,
          ),
          const SizedBox(width: 8),
        ],
        if (_canSendReminder && widget.isPremiumUser) ...[
          _buildOutlinedButton(
            label: 'Remind',
            icon: Icons.notifications_active_outlined,
            onTap: widget.onSendReminder,
            color: AppColors.saffron,
          ),
          const SizedBox(width: 8),
        ],
        if (_canSendReminder && !widget.isPremiumUser) ...[
          _buildPremiumButton(
            label: 'Remind',
            icon: Icons.notifications_active_outlined,
          ),
          const SizedBox(width: 8),
        ],
        const Spacer(),
        _buildOutlinedButton(
          label: 'View Profile',
          icon: Icons.person_outline,
          onTap: widget.onViewProfile,
        ),
      ],
    );
  }

  Widget _buildAcceptedActions() {
    return Row(
      children: [
        Expanded(
          child: _buildFilledButton(
            label: 'Chat',
            icon: Icons.chat_bubble_outline,
            color: AppColors.primary,
            onTap: widget.onChat,
          ),
        ),
        const SizedBox(width: 8),
        _buildOutlinedButton(
          label: 'View Profile',
          icon: Icons.person_outline,
          onTap: widget.onViewProfile,
        ),
        if (widget.isPremiumUser) ...[
          const SizedBox(width: 8),
          _buildOutlinedButton(
            label: 'Contact',
            icon: Icons.phone_outlined,
            onTap: widget.onViewContact,
            color: AppColors.success,
          ),
        ],
      ],
    );
  }

  Widget _buildDeclinedActions() {
    return Row(
      children: [
        _buildStatusChip(),
        const Spacer(),
        _buildOutlinedButton(
          label: 'View Profile',
          icon: Icons.person_outline,
          onTap: widget.onViewProfile,
        ),
      ],
    );
  }

  // ── Button builders ─────────────────────────────────────────────────────

  Widget _buildFilledButton({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return SizedBox(
      height: 34,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildOutlinedButton({
    required String label,
    required IconData icon,
    VoidCallback? onTap,
    Color? color,
  }) {
    final effectiveColor = color ?? AppColors.primary;
    return SizedBox(
      height: 34,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 14),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: effectiveColor,
          side: BorderSide(color: effectiveColor.withAlpha(120)),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumButton({
    required String label,
    required IconData icon,
  }) {
    return SizedBox(
      height: 34,
      child: OutlinedButton.icon(
        onPressed: null,
        icon: Icon(icon, size: 14, color: AppColors.gold),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            const SizedBox(width: 4),
            Icon(Icons.workspace_premium_rounded,
                size: 14, color: AppColors.gold),
          ],
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: BorderSide(color: AppColors.gold.withAlpha(120)),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
