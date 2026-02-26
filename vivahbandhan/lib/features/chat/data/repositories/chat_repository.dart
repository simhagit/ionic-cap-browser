import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/features/chat/domain/entities/chat_message.dart';

// ============================================================================
// ChatRepository -- Firestore-backed chat data access
// ============================================================================

/// Repository responsible for all chat-related Firestore operations.
///
/// Uses the following Firestore structure:
/// ```
/// chats/{roomId}                -> ChatRoom document
/// chats/{roomId}/messages/{id}  -> ChatMessage documents
/// ```
class ChatRepository {
  ChatRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  static const _uuid = Uuid();

  // -- Collection references ------------------------------------------------

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _firestore.collection(AppConstants.chatsCollection);

  CollectionReference<Map<String, dynamic>> _messagesRef(String roomId) =>
      _chatsRef.doc(roomId).collection(AppConstants.messagesCollection);

  // ========================================================================
  // Chat Rooms
  // ========================================================================

  /// Returns a real-time stream of chat rooms where [userId] is a participant.
  ///
  /// Rooms are sorted by [lastMessageAt] descending so the most recent
  /// conversation appears first.
  Stream<List<ChatRoom>> getChatRooms(String userId) {
    return _chatsRef
        .where('participants', arrayContains: userId)
        .where('isActive', isEqualTo: true)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ChatRoom(
          id: doc.id,
          participants: List<String>.from(data['participants'] ?? []),
          lastMessage: data['lastMessage'] as String?,
          lastMessageAt: _timestampToDateTime(data['lastMessageAt']),
          createdAt:
              _timestampToDateTime(data['createdAt']) ?? DateTime.now(),
          isActive: data['isActive'] as bool? ?? true,
        );
      }).toList();
    });
  }

  /// Creates a new chat room between two users.
  ///
  /// Returns the newly created [ChatRoom]. If a room already exists between
  /// the two participants it returns the existing room instead of creating a
  /// duplicate.
  Future<ChatRoom> createRoom({
    required String currentUserId,
    required String otherUserId,
  }) async {
    // Check for an existing room between these two participants.
    final existingQuery = await _chatsRef
        .where('participants', arrayContains: currentUserId)
        .get();

    for (final doc in existingQuery.docs) {
      final participants =
          List<String>.from(doc.data()['participants'] ?? []);
      if (participants.contains(otherUserId)) {
        final data = doc.data();
        return ChatRoom(
          id: doc.id,
          participants: participants,
          lastMessage: data['lastMessage'] as String?,
          lastMessageAt: _timestampToDateTime(data['lastMessageAt']),
          createdAt:
              _timestampToDateTime(data['createdAt']) ?? DateTime.now(),
          isActive: data['isActive'] as bool? ?? true,
        );
      }
    }

    // Create a new room.
    final roomId = _uuid.v4();
    final now = FieldValue.serverTimestamp();
    final roomData = <String, dynamic>{
      'participants': [currentUserId, otherUserId],
      'lastMessage': null,
      'lastMessageAt': now,
      'createdAt': now,
      'isActive': true,
      'unreadCount_$currentUserId': 0,
      'unreadCount_$otherUserId': 0,
    };

    await _chatsRef.doc(roomId).set(roomData);

    return ChatRoom(
      id: roomId,
      participants: [currentUserId, otherUserId],
      createdAt: DateTime.now(),
      isActive: true,
    );
  }

  /// Soft-deletes (deactivates) a chat room.
  Future<void> deleteRoom(String roomId) async {
    await _chatsRef.doc(roomId).update({'isActive': false});
  }

  // ========================================================================
  // Messages
  // ========================================================================

  /// Returns a real-time stream of messages in the given [roomId].
  ///
  /// Messages are sorted by [sentAt] descending for use with a reversed
  /// [ListView]. An optional [limit] controls how many messages are fetched
  /// per page (defaults to 50).
  Stream<List<ChatMessage>> getMessages(String roomId, {int limit = 50}) {
    return _messagesRef(roomId)
        .orderBy('sentAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ChatMessage(
          id: doc.id,
          roomId: roomId,
          senderId: data['senderId'] as String,
          content: data['content'] as String,
          type: _parseMessageType(data['type'] as String?),
          sentAt: _timestampToDateTime(data['sentAt']) ?? DateTime.now(),
          isRead: data['isRead'] as bool? ?? false,
          readAt: _timestampToDateTime(data['readAt']),
        );
      }).toList();
    });
  }

  /// Sends a message in the specified chat room.
  ///
  /// This performs a batched write that:
  /// 1. Adds the message document to the `messages` subcollection.
  /// 2. Updates the room's `lastMessage`, `lastMessageAt`, and increments the
  ///    unread counter for the other participant.
  Future<ChatMessage> sendMessage({
    required String roomId,
    required String senderId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final messageId = _uuid.v4();
    final now = FieldValue.serverTimestamp();
    final messageData = <String, dynamic>{
      'senderId': senderId,
      'content': content,
      'type': type.value,
      'sentAt': now,
      'isRead': false,
      'readAt': null,
    };

    // Determine the other participant to increment their unread count.
    final roomDoc = await _chatsRef.doc(roomId).get();
    final participants =
        List<String>.from(roomDoc.data()?['participants'] ?? []);
    final otherUserId = participants.firstWhere(
      (id) => id != senderId,
      orElse: () => '',
    );

    final batch = _firestore.batch();

    // 1. Write the message.
    batch.set(_messagesRef(roomId).doc(messageId), messageData);

    // 2. Update the room metadata.
    final roomUpdate = <String, dynamic>{
      'lastMessage': type == MessageType.text
          ? content
          : type == MessageType.image
              ? 'Photo'
              : 'Voice message',
      'lastMessageAt': now,
    };
    if (otherUserId.isNotEmpty) {
      roomUpdate['unreadCount_$otherUserId'] = FieldValue.increment(1);
    }
    batch.update(_chatsRef.doc(roomId), roomUpdate);

    await batch.commit();

    return ChatMessage(
      id: messageId,
      roomId: roomId,
      senderId: senderId,
      content: content,
      type: type,
      sentAt: DateTime.now(),
    );
  }

  /// Marks all unread messages in [roomId] as read for [userId].
  ///
  /// This also resets the room-level unread counter for [userId] to zero.
  Future<void> markAsRead({
    required String roomId,
    required String userId,
  }) async {
    // Reset the room-level counter.
    await _chatsRef.doc(roomId).update({
      'unreadCount_$userId': 0,
    });

    // Mark individual messages as read.
    final unreadMessages = await _messagesRef(roomId)
        .where('isRead', isEqualTo: false)
        .where('senderId', isNotEqualTo: userId)
        .get();

    if (unreadMessages.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in unreadMessages.docs) {
      batch.update(doc.reference, {
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Returns the total unread message count across all rooms for [userId].
  Stream<int> getTotalUnreadCount(String userId) {
    return _chatsRef
        .where('participants', arrayContains: userId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (final doc in snapshot.docs) {
        final count = doc.data()['unreadCount_$userId'] as int? ?? 0;
        total += count;
      }
      return total;
    });
  }

  /// Returns the unread count for a specific room for [userId].
  Stream<int> getRoomUnreadCount(String roomId, String userId) {
    return _chatsRef.doc(roomId).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return 0;
      return data['unreadCount_$userId'] as int? ?? 0;
    });
  }

  /// Reports a chat room for moderation review.
  Future<void> reportChat({
    required String roomId,
    required String reporterId,
    required String reason,
  }) async {
    await _firestore.collection(AppConstants.reportsCollection).add({
      'type': 'chat',
      'roomId': roomId,
      'reporterId': reporterId,
      'reason': reason,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  /// Fetches a single chat room document by its [roomId].
  Future<ChatRoom?> getChatRoom(String roomId) async {
    final doc = await _chatsRef.doc(roomId).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return ChatRoom(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'] as String?,
      lastMessageAt: _timestampToDateTime(data['lastMessageAt']),
      createdAt:
          _timestampToDateTime(data['createdAt']) ?? DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  /// Fetches the other participant's basic profile info from the users
  /// collection for display in chat list tiles.
  Future<Map<String, dynamic>?> getUserBasicInfo(String userId) async {
    final doc = await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(userId)
        .get();
    if (!doc.exists) return null;
    return doc.data();
  }

  // -- Helpers --------------------------------------------------------------

  /// Safely converts a Firestore [Timestamp] (or null) to a [DateTime].
  DateTime? _timestampToDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  /// Parses a [MessageType] from its stored string value.
  MessageType _parseMessageType(String? value) {
    switch (value) {
      case 'image':
        return MessageType.image;
      case 'voice':
        return MessageType.voice;
      default:
        return MessageType.text;
    }
  }
}
