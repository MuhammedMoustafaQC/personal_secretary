import 'package:equatable/equatable.dart';

/// Friend request status
enum FriendRequestStatus {
  pending, // Request sent, waiting for response
  accepted, // Request accepted, now friends
  rejected, // Request rejected
  blocked, // User blocked this person
}

/// Friend model
/// Represents a friend connection or friend request between users
class FriendModel extends Equatable {
  final String id; // Document ID (combination of both user IDs)
  final String userId; // Current user ID
  final String friendId; // Friend's user ID (phone number)
  final String friendName; // Friend's display name
  final String? friendProfileImage; // Friend's profile image URL
  final FriendRequestStatus status; // Current status
  final String requestedBy; // Who initiated the friend request
  final DateTime requestedAt; // When the request was sent
  final DateTime? respondedAt; // When the request was responded to
  final DateTime createdAt;
  final DateTime updatedAt;

  const FriendModel({
    required this.id,
    required this.userId,
    required this.friendId,
    required this.friendName,
    this.friendProfileImage,
    required this.status,
    required this.requestedBy,
    required this.requestedAt,
    this.respondedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'friendId': friendId,
      'friendName': friendName,
      'friendProfileImage': friendProfileImage,
      'status': status.name,
      'requestedBy': requestedBy,
      'requestedAt': requestedAt.toIso8601String(),
      'respondedAt': respondedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory FriendModel.fromMap(Map<String, dynamic> map) {
    return FriendModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      friendId: map['friendId'] as String? ?? '',
      friendName: map['friendName'] as String? ?? '',
      friendProfileImage: map['friendProfileImage'] as String?,
      status: _parseStatus(map['status'] as String?),
      requestedBy: map['requestedBy'] as String? ?? '',
      requestedAt: map['requestedAt'] != null
          ? DateTime.parse(map['requestedAt'] as String)
          : DateTime.now(),
      respondedAt: map['respondedAt'] != null
          ? DateTime.parse(map['respondedAt'] as String)
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  static FriendRequestStatus _parseStatus(String? status) {
    switch (status) {
      case 'pending':
        return FriendRequestStatus.pending;
      case 'accepted':
        return FriendRequestStatus.accepted;
      case 'rejected':
        return FriendRequestStatus.rejected;
      case 'blocked':
        return FriendRequestStatus.blocked;
      default:
        return FriendRequestStatus.pending;
    }
  }

  FriendModel copyWith({
    String? id,
    String? userId,
    String? friendId,
    String? friendName,
    String? friendProfileImage,
    FriendRequestStatus? status,
    String? requestedBy,
    DateTime? requestedAt,
    DateTime? respondedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FriendModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      friendId: friendId ?? this.friendId,
      friendName: friendName ?? this.friendName,
      friendProfileImage: friendProfileImage ?? this.friendProfileImage,
      status: status ?? this.status,
      requestedBy: requestedBy ?? this.requestedBy,
      requestedAt: requestedAt ?? this.requestedAt,
      respondedAt: respondedAt ?? this.respondedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if this is a pending incoming request (for current user)
  bool get isPendingIncoming => status == FriendRequestStatus.pending && requestedBy != userId;

  /// Check if this is a pending outgoing request (from current user)
  bool get isPendingOutgoing => status == FriendRequestStatus.pending && requestedBy == userId;

  /// Check if users are friends
  bool get isFriend => status == FriendRequestStatus.accepted;

  /// Check if blocked
  bool get isBlocked => status == FriendRequestStatus.blocked;

  @override
  List<Object?> get props => [
        id,
        userId,
        friendId,
        friendName,
        friendProfileImage,
        status,
        requestedBy,
        requestedAt,
        respondedAt,
        createdAt,
        updatedAt,
      ];
}
