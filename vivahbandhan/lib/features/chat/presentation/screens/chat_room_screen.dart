import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/features/chat/domain/entities/chat_message.dart';
import 'package:vivahbandhan/features/chat/presentation/providers/chat_provider.dart';
import 'package:vivahbandhan/features/chat/presentation/widgets/chat_input_bar.dart';
import 'package:vivahbandhan/features/chat/presentation/widgets/message_bubble.dart';
import 'package:vivahbandhan/features/premium/presentation/providers/premium_provider.dart';

// ============================================================================
// ChatRoomScreen -- WhatsApp-style individual conversation view
// ============================================================================

/// Full-screen chat room view for a single conversation.
///
/// Features:
/// - AppBar with profile photo, name, online status, video call icon (Gold+)
/// - Reversed ListView of messages grouped by date
/// - Icebreaker suggestions for new chats
/// - Auto-scroll to bottom on new messages
/// - Chat input bar with text, image, and voice (placeholder) support
class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.roomId,
  });

  /// The Firestore chat room document ID.
  final String roomId;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showIcebreakers = true;

  // Icebreaker conversation starters
  static const _icebreakers = [
    'Hi! I liked your profile. Tell me about yourself.',
    'What are your hobbies and interests?',
    'Your profile caught my attention. Would love to connect!',
    'What kind of music or movies do you enjoy?',
  ];

  @override
  void initState() {
    super.initState();
    // Mark messages as read when entering the room
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatControllerProvider.notifier).markAsRead(widget.roomId);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _sendTextMessage(String text) {
    ref.read(chatControllerProvider.notifier).sendMessage(
          roomId: widget.roomId,
          content: text,
        );
    setState(() => _showIcebreakers = false);
  }

  void _sendImageMessage(String imagePath) {
    // In production, upload to Firebase Storage first, then send URL.
    // For now, send the path as a placeholder.
    ref.read(chatControllerProvider.notifier).sendMessage(
          roomId: widget.roomId,
          content: imagePath,
          type: MessageType.image,
        );
  }

  void _handleVoiceRecord() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Voice messages coming soon!',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showImageFullScreen(String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: PhotoView(
            imageProvider: CachedNetworkImageProvider(imageUrl),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 2.0,
            backgroundDecoration: const BoxDecoration(color: Colors.black),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider(widget.roomId));
    final chatRoomsAsync = ref.watch(chatRoomsProvider);
    final premiumTier = ref.watch(premiumTierProvider);
    final canVideoCall =
        ref.watch(videoCallAvailabilityProvider(premiumTier));
    final currentUserId =
        ref.watch(chatControllerProvider.notifier).currentUserId;

    // Mark as read whenever messages update
    ref.listen(chatMessagesProvider(widget.roomId), (_, __) {
      ref.read(chatControllerProvider.notifier).markAsRead(widget.roomId);
    });

    // Find the current room to get the other participant
    String? otherUserId;
    chatRoomsAsync.whenData((rooms) {
      final room = rooms.where((r) => r.id == widget.roomId).firstOrNull;
      if (room != null && currentUserId != null) {
        otherUserId = room.otherParticipant(currentUserId);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: _buildAppBar(
        context,
        otherUserId: otherUserId,
        canVideoCall: canVideoCall,
      ),
      body: Column(
        children: [
          // Messages area
          Expanded(
            child: messagesAsync.when(
              loading: () => const _MessageListShimmer(),
              error: (error, _) => Center(
                child: Text(
                  'Error loading messages',
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return _buildEmptyChat();
                }

                // Hide icebreakers after first message
                if (_showIcebreakers && messages.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() => _showIcebreakers = false);
                    }
                  });
                }

                return _buildMessageList(messages, currentUserId);
              },
            ),
          ),

          // Icebreaker suggestions
          if (_showIcebreakers) _buildIcebreakers(),

          // Input bar
          ChatInputBar(
            onSendText: _sendTextMessage,
            onSendImage: _sendImageMessage,
            onVoiceRecord: _handleVoiceRecord,
          ),
        ],
      ),
    );
  }

  // -- AppBar ---------------------------------------------------------------

  PreferredSizeWidget _buildAppBar(
    BuildContext context, {
    String? otherUserId,
    required bool canVideoCall,
  }) {
    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 1,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => context.pop(),
      ),
      title: otherUserId != null
          ? _ChatRoomAppBarTitle(otherUserId: otherUserId)
          : Text(
              'Chat',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
      actions: [
        // Video call button (Gold+ only)
        if (canVideoCall)
          IconButton(
            icon: const Icon(Icons.videocam_rounded),
            onPressed: () => context.push('/chat/video/${widget.roomId}'),
            tooltip: 'Video Call',
          ),

        // More options
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) => _handleMenuAction(value),
          itemBuilder: (_) => [
            _buildPopupMenuItem(
              value: 'report',
              icon: Icons.flag_outlined,
              label: 'Report',
            ),
            _buildPopupMenuItem(
              value: 'block',
              icon: Icons.block_rounded,
              label: 'Block User',
              isDestructive: true,
            ),
            _buildPopupMenuItem(
              value: 'delete',
              icon: Icons.delete_outline_rounded,
              label: 'Delete Chat',
              isDestructive: true,
            ),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required String value,
    required IconData icon,
    required String label,
    bool isDestructive = false,
  }) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDestructive ? AppColors.error : AppColors.textPrimaryLight,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDestructive
                  ? AppColors.error
                  : AppColors.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'report':
        _showReportDialog();
        break;
      case 'block':
        _showBlockConfirmation();
        break;
      case 'delete':
        _showDeleteConfirmation();
        break;
    }
  }

  void _showReportDialog() {
    final reasons = [
      'Inappropriate language',
      'Harassment',
      'Spam or scam',
      'Fake profile',
      'Other',
    ];
    String? selectedReason;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Report this conversation',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: reasons.map((reason) {
              return RadioListTile<String>(
                value: reason,
                groupValue: selectedReason,
                activeColor: AppColors.primary,
                title: Text(
                  reason,
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                onChanged: (value) {
                  setDialogState(() => selectedReason = value);
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: selectedReason != null
                  ? () {
                      ref
                          .read(chatControllerProvider.notifier)
                          .reportChat(widget.roomId, selectedReason!);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Report submitted. We will review it shortly.',
                            style: GoogleFonts.poppins(fontSize: 13),
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlockConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Block this user?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'They will no longer be able to contact you or view your profile.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondaryLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(chatControllerProvider.notifier)
                  .deleteChat(widget.roomId);
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Delete this chat?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'All messages in this conversation will be removed.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondaryLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(chatControllerProvider.notifier)
                  .deleteChat(widget.roomId);
              context.pop();
            },
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -- Message List ---------------------------------------------------------

  Widget _buildMessageList(
      List<ChatMessage> messages, String? currentUserId) {
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isSent = message.senderId == currentUserId;

        // Date separator logic
        Widget? dateSeparator;
        if (index == messages.length - 1 ||
            !_isSameDay(
                message.sentAt, messages[index + 1].sentAt)) {
          dateSeparator = _buildDateSeparator(message.sentAt);
        }

        return Column(
          children: [
            if (dateSeparator != null) dateSeparator,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: MessageBubble(
                message: message,
                isSent: isSent,
                onImageTap: message.type == MessageType.image
                    ? () => _showImageFullScreen(message.content)
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    String label;
    if (messageDate == today) {
      label = 'Today';
    } else if (messageDate == yesterday) {
      label = 'Yesterday';
    } else {
      label = DateFormat('MMMM d, yyyy').format(date);
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryLight,
            ),
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // -- Empty Chat & Icebreakers ---------------------------------------------

  Widget _buildEmptyChat() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_rounded,
              size: 64,
              color: AppColors.primary.withAlpha(60),
            ),
            const SizedBox(height: 16),
            Text(
              'Start the conversation!',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Say hello or use an icebreaker below to get started.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcebreakers() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.dividerLight.withAlpha(120),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Icebreakers',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _icebreakers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _sendTextMessage(_icebreakers[index]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(40),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _icebreakers[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// _ChatRoomAppBarTitle -- displays other participant info in the AppBar
// ============================================================================

class _ChatRoomAppBarTitle extends ConsumerWidget {
  const _ChatRoomAppBarTitle({required this.otherUserId});

  final String otherUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userInfoAsync = ref.watch(userBasicInfoProvider(otherUserId));

    return userInfoAsync.when(
      loading: () => Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white24,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 50,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
      error: (_, __) => Text(
        'Chat',
        style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      data: (userInfo) {
        final name = userInfo?['fullName'] as String? ??
            userInfo?['name'] as String? ??
            'Unknown';
        final photoUrl = userInfo?['profilePhotoUrl'] as String? ??
            userInfo?['photoUrl'] as String?;
        final isOnline = userInfo?['isOnline'] as bool? ?? false;
        final chatAvailability =
            userInfo?['chatAvailability'] as String?;

        return GestureDetector(
          onTap: () => context.push('/profile/$otherUserId'),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white24,
                backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                    ? CachedNetworkImageProvider(photoUrl)
                    : null,
                child: photoUrl == null || photoUrl.isEmpty
                    ? const Icon(
                        Icons.person_rounded,
                        color: Colors.white70,
                        size: 20,
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        if (isOnline) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Online',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ] else if (chatAvailability != null) ...[
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: Colors.white.withAlpha(150),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Available $chatAvailability',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ] else
                          Text(
                            'Offline',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white54,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// _MessageListShimmer -- loading placeholder for the message list
// ============================================================================

class _MessageListShimmer extends StatelessWidget {
  const _MessageListShimmer();

  @override
  Widget build(BuildContext context) {
    return LoadingShimmer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Received message placeholder
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 200,
                height: 44,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            // Sent message placeholder
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 240,
                height: 44,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            // Received message placeholder
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 160,
                height: 44,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            // Sent message placeholder
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 180,
                height: 64,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            // Received message placeholder
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 220,
                height: 44,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
