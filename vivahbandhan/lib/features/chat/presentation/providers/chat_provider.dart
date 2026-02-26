import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/chat/data/repositories/chat_repository.dart';
import 'package:vivahbandhan/features/chat/domain/entities/chat_message.dart';

// ============================================================================
// Repository Provider
// ============================================================================

/// Provides a singleton instance of [ChatRepository].
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

// ============================================================================
// Current User ID Provider
// ============================================================================

/// Convenience provider that exposes the current Firebase Auth UID.
///
/// Returns `null` when the user is not signed in.
final _currentUserIdProvider = Provider<String?>((ref) {
  return FirebaseAuth.instance.currentUser?.uid;
});

// ============================================================================
// Chat Rooms Provider
// ============================================================================

/// Streams all active chat rooms for the currently signed-in user, sorted by
/// the most recent message timestamp.
final chatRoomsProvider = StreamProvider<List<ChatRoom>>((ref) {
  final userId = ref.watch(_currentUserIdProvider);
  if (userId == null) return Stream.value([]);

  final repository = ref.watch(chatRepositoryProvider);
  return repository.getChatRooms(userId);
});

// ============================================================================
// Chat Messages Provider (family)
// ============================================================================

/// Streams real-time messages for a specific chat room identified by [roomId].
///
/// Usage:
/// ```dart
/// ref.watch(chatMessagesProvider('some-room-id'));
/// ```
final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, roomId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getMessages(roomId);
});

// ============================================================================
// Unread Count Provider
// ============================================================================

/// Streams the total unread message count across all chat rooms for the
/// current user. Useful for displaying a badge on the chat tab.
final unreadCountProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(_currentUserIdProvider);
  if (userId == null) return Stream.value(0);

  final repository = ref.watch(chatRepositoryProvider);
  return repository.getTotalUnreadCount(userId);
});

// ============================================================================
// Room Unread Count Provider (family)
// ============================================================================

/// Streams the unread count for a specific chat room for the current user.
final roomUnreadCountProvider =
    StreamProvider.family<int, String>((ref, roomId) {
  final userId = ref.watch(_currentUserIdProvider);
  if (userId == null) return Stream.value(0);

  final repository = ref.watch(chatRepositoryProvider);
  return repository.getRoomUnreadCount(roomId, userId);
});

// ============================================================================
// Chat Availability Provider
// ============================================================================

/// Determines whether chat is unlocked for the current user.
///
/// Chat is available when:
/// - The user has a mutual (accepted) interest with the other party, **and**
/// - The user holds at least a **Silver** premium subscription tier.
///
/// Free-tier users must upgrade before they can send messages.
final chatAvailabilityProvider =
    Provider.family<bool, PremiumTier?>((ref, tier) {
  if (tier == null) return false;
  return tier.isAtLeast(PremiumTier.silver);
});

// ============================================================================
// Video Call Availability Provider
// ============================================================================

/// Determines whether video calling is unlocked for the current user.
///
/// Video calls require at least a **Gold** premium subscription tier.
final videoCallAvailabilityProvider =
    Provider.family<bool, PremiumTier?>((ref, tier) {
  if (tier == null) return false;
  return tier.isAtLeast(PremiumTier.gold);
});

// ============================================================================
// User Basic Info Provider (family)
// ============================================================================

/// Fetches the basic profile info (name, photo, online status) for a given
/// user ID. Useful for populating chat list tiles and room headers.
final userBasicInfoProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, userId) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getUserBasicInfo(userId);
});

// ============================================================================
// Chat Controller Provider
// ============================================================================

/// Provides a [ChatController] backed by [StateNotifier] for imperative chat
/// actions such as sending messages, creating rooms, and moderation actions.
final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatControllerState>((ref) {
  return ChatController(
    repository: ref.watch(chatRepositoryProvider),
    currentUserId: ref.watch(_currentUserIdProvider),
  );
});

// ============================================================================
// ChatControllerState
// ============================================================================

/// Represents the current state of the chat controller.
enum ChatStatus { idle, loading, success, error }

class ChatControllerState {
  const ChatControllerState({
    this.status = ChatStatus.idle,
    this.errorMessage,
  });

  final ChatStatus status;
  final String? errorMessage;

  const ChatControllerState.idle() : this();

  const ChatControllerState.loading()
      : this(status: ChatStatus.loading);

  ChatControllerState.error(String message)
      : this(status: ChatStatus.error, errorMessage: message);

  const ChatControllerState.success()
      : this(status: ChatStatus.success);

  bool get isLoading => status == ChatStatus.loading;
  bool get isError => status == ChatStatus.error;

  ChatControllerState copyWith({
    ChatStatus? status,
    String? errorMessage,
  }) {
    return ChatControllerState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// ============================================================================
// ChatController
// ============================================================================

/// Controller that wraps [ChatRepository] methods with loading / error state
/// management so UI can react to async outcomes.
class ChatController extends StateNotifier<ChatControllerState> {
  ChatController({
    required ChatRepository repository,
    required String? currentUserId,
  })  : _repository = repository,
        _currentUserId = currentUserId,
        super(const ChatControllerState.idle());

  final ChatRepository _repository;
  final String? _currentUserId;

  /// The current user's Firebase UID exposed for screens.
  String? get currentUserId => _currentUserId;

  // -- Public actions -------------------------------------------------------

  /// Sends a message of the given [type] to the specified [roomId].
  Future<void> sendMessage({
    required String roomId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    if (_currentUserId == null) {
      state = ChatControllerState.error('Not authenticated');
      return;
    }

    state = const ChatControllerState.loading();
    try {
      await _repository.sendMessage(
        roomId: roomId,
        senderId: _currentUserId!,
        content: content,
        type: type,
      );
      state = const ChatControllerState.success();
    } catch (e) {
      state = ChatControllerState.error(e.toString());
    } finally {
      // Reset to idle after a short delay so transient states are visible.
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) state = const ChatControllerState.idle();
    }
  }

  /// Marks all unread messages in [roomId] as read for the current user.
  Future<void> markAsRead(String roomId) async {
    if (_currentUserId == null) return;
    try {
      await _repository.markAsRead(
        roomId: roomId,
        userId: _currentUserId!,
      );
    } catch (_) {
      // Silently fail -- read receipts are non-critical.
    }
  }

  /// Creates a chat room with the given [otherUserId] and returns the room.
  Future<ChatRoom?> createChatRoom(String otherUserId) async {
    if (_currentUserId == null) {
      state = ChatControllerState.error('Not authenticated');
      return null;
    }

    state = const ChatControllerState.loading();
    try {
      final room = await _repository.createRoom(
        currentUserId: _currentUserId!,
        otherUserId: otherUserId,
      );
      state = const ChatControllerState.success();
      return room;
    } catch (e) {
      state = ChatControllerState.error(e.toString());
      return null;
    }
  }

  /// Soft-deletes a chat room.
  Future<void> deleteChat(String roomId) async {
    state = const ChatControllerState.loading();
    try {
      await _repository.deleteRoom(roomId);
      state = const ChatControllerState.success();
    } catch (e) {
      state = ChatControllerState.error(e.toString());
    }
  }

  /// Reports a chat room for moderation review.
  Future<void> reportChat(String roomId, String reason) async {
    if (_currentUserId == null) {
      state = ChatControllerState.error('Not authenticated');
      return;
    }

    state = const ChatControllerState.loading();
    try {
      await _repository.reportChat(
        roomId: roomId,
        reporterId: _currentUserId!,
        reason: reason,
      );
      state = const ChatControllerState.success();
    } catch (e) {
      state = ChatControllerState.error(e.toString());
    }
  }
}
