import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';
part 'chat_message.g.dart';

// ============================================================================
// MessageType
// ============================================================================

/// The type of content carried by a [ChatMessage].
@JsonEnum(valueField: 'value')
enum MessageType {
  @JsonValue('text')
  text('text'),

  @JsonValue('image')
  image('image'),

  @JsonValue('voice')
  voice('voice');

  const MessageType(this.value);

  final String value;
}

// ============================================================================
// ChatRoom
// ============================================================================

/// A chat room between two matched profiles.
///
/// Created automatically when an interest is accepted. The [participants]
/// list always contains exactly two profile IDs.
@freezed
class ChatRoom with _$ChatRoom {
  const ChatRoom._();

  const factory ChatRoom({
    /// Unique identifier (Firestore document ID).
    required String id,

    /// Profile IDs of the two participants.
    required List<String> participants,

    /// Text preview of the most recent message.
    String? lastMessage,

    /// Timestamp of the most recent message.
    DateTime? lastMessageAt,

    /// Timestamp when the chat room was created.
    required DateTime createdAt,

    /// Whether the chat room is still active (not archived / closed).
    @Default(true) bool isActive,
  }) = _ChatRoom;

  factory ChatRoom.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomFromJson(json);

  /// Returns the other participant's profile ID given the current user's ID.
  String otherParticipant(String currentUserId) =>
      participants.firstWhere((id) => id != currentUserId);
}

// ============================================================================
// ChatMessage
// ============================================================================

/// A single message within a [ChatRoom].
@freezed
class ChatMessage with _$ChatMessage {
  const ChatMessage._();

  const factory ChatMessage({
    /// Unique identifier (Firestore document ID).
    required String id,

    /// The [ChatRoom.id] this message belongs to.
    required String roomId,

    /// Profile ID of the sender.
    required String senderId,

    /// The actual content (text body, image URL, or voice note URL).
    required String content,

    /// The type of message content.
    @Default(MessageType.text) MessageType type,

    /// Timestamp when the message was sent.
    required DateTime sentAt,

    /// Whether the message has been read by the receiver.
    @Default(false) bool isRead,

    /// Timestamp when the message was read.
    DateTime? readAt,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);
}
