import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/widgets/empty_state_widget.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/features/chat/domain/entities/chat_message.dart';
import 'package:vivahbandhan/features/chat/presentation/providers/chat_provider.dart';
import 'package:vivahbandhan/features/premium/presentation/providers/premium_provider.dart';

// ============================================================================
// ChatListScreen -- displays all active chat rooms for the current user
// ============================================================================

/// Lists all active conversations sorted by the most recent message.
///
/// Features:
/// - Expandable search bar to filter chats by name
/// - Swipe to delete / archive
/// - Unread count badge and online status indicator
/// - Upgrade banner for free-tier users
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  bool _isSearchExpanded = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchExpanded = !_isSearchExpanded;
      if (!_isSearchExpanded) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatRoomsAsync = ref.watch(chatRoomsProvider);
    final isPremium = ref.watch(isPremiumProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: _isSearchExpanded
            ? _buildSearchField()
            : Text(
                'Messages',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isSearchExpanded ? Icons.close : Icons.search_rounded,
            ),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: Column(
        children: [
          // Upgrade banner for free users
          if (!isPremium) _buildUpgradeBanner(context),

          // Chat rooms list
          Expanded(
            child: chatRoomsAsync.when(
              loading: () => LoadingShimmer.listItem(count: 6),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: AppColors.error.withAlpha(150),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Unable to load messages',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              data: (rooms) {
                if (rooms.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'No conversations yet',
                    subtitle:
                        'Accept an interest to start chatting!',
                  );
                }

                // Filter rooms based on search query (by cached name)
                // Filtering by name requires fetching user info which is done
                // inside the tile. For the search, we pass the query down.
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: rooms.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    indent: 80,
                    endIndent: 16,
                    color: AppColors.dividerLight,
                  ),
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    return _ChatRoomTile(
                      room: room,
                      searchQuery: _searchQuery,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      style: GoogleFonts.poppins(
        fontSize: 15,
        color: Colors.white,
      ),
      cursorColor: AppColors.accent,
      decoration: InputDecoration(
        hintText: 'Search conversations...',
        hintStyle: GoogleFonts.poppins(
          fontSize: 15,
          color: Colors.white.withAlpha(150),
        ),
        border: InputBorder.none,
      ),
      onChanged: (value) {
        setState(() => _searchQuery = value.trim().toLowerCase());
      },
    );
  }

  Widget _buildUpgradeBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        gradient: AppColors.goldGradient,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.primaryDark,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Upgrade to Premium to chat with matches',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => context.push('/premium'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Upgrade',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// _ChatRoomTile -- individual chat list row
// ============================================================================

class _ChatRoomTile extends ConsumerWidget {
  const _ChatRoomTile({
    required this.room,
    this.searchQuery = '',
  });

  final ChatRoom room;
  final String searchQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId =
        ref.watch(chatControllerProvider.notifier).currentUserId;
    if (currentUserId == null) return const SizedBox.shrink();

    final otherUserId = room.otherParticipant(currentUserId);
    final userInfoAsync = ref.watch(userBasicInfoProvider(otherUserId));
    final unreadAsync = ref.watch(roomUnreadCountProvider(room.id));

    return userInfoAsync.when(
      loading: () => _buildShimmerTile(),
      error: (_, __) => const SizedBox.shrink(),
      data: (userInfo) {
        final name = userInfo?['fullName'] as String? ??
            userInfo?['name'] as String? ??
            'Unknown';
        final photoUrl = userInfo?['profilePhotoUrl'] as String? ??
            userInfo?['photoUrl'] as String?;
        final isOnline = userInfo?['isOnline'] as bool? ?? false;

        // Filter by search query
        if (searchQuery.isNotEmpty &&
            !name.toLowerCase().contains(searchQuery)) {
          return const SizedBox.shrink();
        }

        final unreadCount = unreadAsync.when(
          data: (count) => count,
          loading: () => 0,
          error: (_, __) => 0,
        );

        return Dismissible(
          key: ValueKey(room.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            color: AppColors.error,
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          confirmDismiss: (_) => _confirmDelete(context),
          onDismissed: (_) {
            ref
                .read(chatControllerProvider.notifier)
                .deleteChat(room.id);
          },
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: _buildAvatar(photoUrl, isOnline),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
                // Timestamp
                if (room.lastMessageAt != null)
                  Text(
                    _formatTimestamp(room.lastMessageAt!),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: unreadCount > 0
                          ? AppColors.primary
                          : AppColors.textSecondaryLight,
                      fontWeight: unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
              ],
            ),
            subtitle: Row(
              children: [
                Expanded(
                  child: Text(
                    room.lastMessage ?? 'No messages yet',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: unreadCount > 0
                          ? AppColors.textPrimaryLight
                          : AppColors.textSecondaryLight,
                      fontWeight: unreadCount > 0
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
                // Unread badge
                if (unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            onTap: () => context.push('/chat/${room.id}'),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(String? photoUrl, bool isOnline) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primary.withAlpha(30),
          backgroundImage: photoUrl != null && photoUrl.isNotEmpty
              ? CachedNetworkImageProvider(photoUrl)
              : null,
          child: photoUrl == null || photoUrl.isEmpty
              ? const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 28,
                )
              : null,
        ),
        // Online indicator
        if (isOnline)
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildShimmerTile() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(radius: 28, backgroundColor: Color(0xFFEEEEEE)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  height: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Color(0xFFEEEEEE)),
                  ),
                ),
                SizedBox(height: 6),
                SizedBox(
                  width: 200,
                  height: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Color(0xFFEEEEEE)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Now';
    if (diff.inHours < 24 && now.day == dateTime.day) {
      // Same day -- show time
      final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      final minute = dateTime.minute.toString().padLeft(2, '0');
      return '${hour == 0 ? 12 : hour}:$minute $period';
    }
    return timeago.format(dateTime, allowFromNow: false);
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Delete conversation?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'This conversation will be removed from your chat list.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondaryLight,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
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
}
