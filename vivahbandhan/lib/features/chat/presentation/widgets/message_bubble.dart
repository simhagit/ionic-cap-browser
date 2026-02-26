import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/features/chat/domain/entities/chat_message.dart';

// ============================================================================
// MessageBubble -- styled chat bubble supporting text, image, and voice types
// ============================================================================

/// A single message bubble widget with different visual styles for sent and
/// received messages. Supports [MessageType.text], [MessageType.image], and
/// [MessageType.voice] content types.
///
/// Long press opens a context menu with copy and delete options.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isSent,
    this.onDelete,
    this.onImageTap,
    this.showReadReceipt = true,
  });

  /// The chat message data to display.
  final ChatMessage message;

  /// Whether this message was sent by the current user.
  final bool isSent;

  /// Callback invoked when the user selects "Delete" from the long-press menu.
  final VoidCallback? onDelete;

  /// Callback invoked when an image thumbnail is tapped (full-screen preview).
  final VoidCallback? onImageTap;

  /// Whether to display read receipts (double tick) for sent messages.
  final bool showReadReceipt;

  // -- Constants ------------------------------------------------------------

  static const _sentBubbleColor = AppColors.primary;
  static const _receivedBubbleColor = Color(0xFFF0F0F0);
  static const _sentTextColor = Colors.white;
  static const _receivedTextColor = AppColors.textPrimaryLight;
  static const _sentTimestampColor = Color(0xB3FFFFFF); // white 70%
  static const _receivedTimestampColor = AppColors.textSecondaryLight;
  static const double _maxBubbleWidthFraction = 0.75;
  static const double _bubbleRadius = 16.0;
  static const double _imageBubbleWidth = 220.0;
  static const double _imageBubbleHeight = 180.0;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final maxWidth = screenWidth * _maxBubbleWidthFraction;

    return Align(
      alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _showContextMenu(context),
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: EdgeInsets.only(
            left: isSent ? 48 : 8,
            right: isSent ? 8 : 48,
            top: 2,
            bottom: 2,
          ),
          padding: message.type == MessageType.image
              ? const EdgeInsets.all(4)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSent ? _sentBubbleColor : _receivedBubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(_bubbleRadius),
              topRight: const Radius.circular(_bubbleRadius),
              bottomLeft: Radius.circular(isSent ? _bubbleRadius : 4),
              bottomRight: Radius.circular(isSent ? 4 : _bubbleRadius),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildContent(context),
        ),
      ),
    );
  }

  // -- Content Builders -----------------------------------------------------

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.image:
        return _buildImageContent(context);
      case MessageType.voice:
        return _buildVoiceContent(context);
      case MessageType.text:
      default:
        return _buildTextContent(context);
    }
  }

  Widget _buildTextContent(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message.content,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isSent ? _sentTextColor : _receivedTextColor,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        _buildTimestampRow(),
      ],
    );
  }

  Widget _buildImageContent(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onImageTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_bubbleRadius - 2),
            child: CachedNetworkImage(
              imageUrl: message.content,
              width: _imageBubbleWidth,
              height: _imageBubbleHeight,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: _imageBubbleWidth,
                height: _imageBubbleHeight,
                color: Colors.grey.shade200,
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ),
              errorWidget: (_, __, ___) => Container(
                width: _imageBubbleWidth,
                height: _imageBubbleHeight,
                color: Colors.grey.shade200,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.textSecondaryLight,
                  size: 40,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: _buildTimestampRow(),
        ),
      ],
    );
  }

  Widget _buildVoiceContent(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Play button
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSent
                    ? Colors.white.withAlpha(50)
                    : AppColors.primary.withAlpha(25),
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: isSent ? Colors.white : AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),

            // Waveform placeholder
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Simulated waveform bars
                  SizedBox(
                    height: 24,
                    width: 120,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(16, (index) {
                        final heights = [
                          8.0, 14.0, 10.0, 20.0, 16.0, 24.0, 12.0, 18.0,
                          22.0, 14.0, 20.0, 10.0, 16.0, 22.0, 12.0, 8.0,
                        ];
                        return Container(
                          width: 3,
                          height: heights[index],
                          decoration: BoxDecoration(
                            color: isSent
                                ? Colors.white.withAlpha(180)
                                : AppColors.primary.withAlpha(120),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '0:00',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isSent
                          ? _sentTimestampColor
                          : _receivedTimestampColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _buildTimestampRow(),
      ],
    );
  }

  // -- Timestamp & Read Receipt ---------------------------------------------

  Widget _buildTimestampRow() {
    final timeText = DateFormat('h:mm a').format(message.sentAt);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeText,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: isSent ? _sentTimestampColor : _receivedTimestampColor,
          ),
        ),
        if (isSent && showReadReceipt) ...[
          const SizedBox(width: 4),
          Icon(
            message.isRead ? Icons.done_all : Icons.done,
            size: 14,
            color: message.isRead
                ? const Color(0xFF4FC3F7) // light blue for read
                : _sentTimestampColor,
          ),
        ],
      ],
    );
  }

  // -- Context Menu (long press) --------------------------------------------

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),

              // Copy (only for text messages)
              if (message.type == MessageType.text)
                ListTile(
                  leading: const Icon(
                    Icons.copy_rounded,
                    color: AppColors.textPrimaryLight,
                  ),
                  title: Text(
                    'Copy',
                    style: GoogleFonts.poppins(fontSize: 15),
                  ),
                  onTap: () {
                    Clipboard.setData(
                        ClipboardData(text: message.content));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Message copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),

              // Delete (only for sent messages)
              if (isSent && onDelete != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  title: Text(
                    'Delete',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: AppColors.error,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    onDelete?.call();
                  },
                ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
