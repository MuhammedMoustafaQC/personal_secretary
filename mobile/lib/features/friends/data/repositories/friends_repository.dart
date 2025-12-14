import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/friend_model.dart';
import '../models/report_model.dart';

/// Repository for managing friends and friend requests
abstract class FriendsRepository {
  // Friend operations
  Future<void> sendFriendRequest(FriendModel friend);
  Future<void> acceptFriendRequest(String friendId, String currentUserId);
  Future<void> rejectFriendRequest(String friendId, String currentUserId);
  Future<void> removeFriend(String friendId, String currentUserId);
  Future<void> blockUser(String friendId, String currentUserId);
  Future<void> unblockUser(String friendId, String currentUserId);

  // Query operations
  Future<List<FriendModel>> getFriends(String userId);
  Future<List<FriendModel>> getPendingRequests(String userId);
  Future<List<FriendModel>> getSentRequests(String userId);
  Future<FriendModel?> getFriend(String userId, String friendId);
  Future<bool> areFriends(String userId, String friendId);
  Future<bool> isBlocked(String userId, String friendId);

  // Report and ban operations
  Future<void> reportUser(ReportModel report);
  Future<int> getReportCount(String userId, {Duration? timeWindow});
  Future<List<String>> getUniqueReporters(String userId, {Duration? timeWindow});
  Future<void> createBan(UserBanModel ban);
  Future<UserBanModel?> getActiveBan(String userId);
  Future<bool> isUserBanned(String userId);

  // Search operations
  Future<List<FriendModel>> searchFriends(String userId, String query);
}

/// Firebase implementation of FriendsRepository
class FirebaseFriendsRepository implements FriendsRepository {
  final FirebaseFirestore _firestore;

  FirebaseFriendsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Generate friend document ID from two user IDs (consistent ordering)
  String _generateFriendId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  @override
  Future<void> sendFriendRequest(FriendModel friend) async {
    try {
      // Check if sender is banned
      final isBanned = await isUserBanned(friend.requestedBy);
      if (isBanned) {
        throw Exception('User is banned from sending friend requests');
      }

      // Check if already exists
      final existing = await getFriend(friend.userId, friend.friendId);
      if (existing != null) {
        throw Exception('Friend request already exists');
      }

      // Create friend request document
      await _firestore
          .collection('friends')
          .doc(friend.id)
          .set(friend.toMap());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> acceptFriendRequest(String friendId, String currentUserId) async {
    try {
      final docId = _generateFriendId(currentUserId, friendId);
      final doc = await _firestore.collection('friends').doc(docId).get();

      if (!doc.exists) {
        throw Exception('Friend request not found');
      }

      await _firestore.collection('friends').doc(docId).update({
        'status': FriendRequestStatus.accepted.name,
        'respondedAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> rejectFriendRequest(String friendId, String currentUserId) async {
    try {
      final docId = _generateFriendId(currentUserId, friendId);
      final doc = await _firestore.collection('friends').doc(docId).get();

      if (!doc.exists) {
        throw Exception('Friend request not found');
      }

      // Delete the request instead of marking as rejected
      await _firestore.collection('friends').doc(docId).delete();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> removeFriend(String friendId, String currentUserId) async {
    try {
      final docId = _generateFriendId(currentUserId, friendId);
      await _firestore.collection('friends').doc(docId).delete();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> blockUser(String friendId, String currentUserId) async {
    try {
      final docId = _generateFriendId(currentUserId, friendId);
      final doc = await _firestore.collection('friends').doc(docId).get();

      if (doc.exists) {
        // Update existing document
        await _firestore.collection('friends').doc(docId).update({
          'status': FriendRequestStatus.blocked.name,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      } else {
        // Create new block entry
        final blockEntry = FriendModel(
          id: docId,
          userId: currentUserId,
          friendId: friendId,
          friendName: '', // Will be updated with actual name later
          status: FriendRequestStatus.blocked,
          requestedBy: currentUserId,
          requestedAt: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _firestore.collection('friends').doc(docId).set(blockEntry.toMap());
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> unblockUser(String friendId, String currentUserId) async {
    try {
      final docId = _generateFriendId(currentUserId, friendId);
      await _firestore.collection('friends').doc(docId).delete();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<FriendModel>> getFriends(String userId) async {
    try {
      // Query where user is either userId or friendId and status is accepted
      final snapshot1 = await _firestore
          .collection('friends')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: FriendRequestStatus.accepted.name)
          .get();

      final snapshot2 = await _firestore
          .collection('friends')
          .where('friendId', isEqualTo: userId)
          .where('status', isEqualTo: FriendRequestStatus.accepted.name)
          .get();

      final friends = <FriendModel>[];
      for (final doc in [...snapshot1.docs, ...snapshot2.docs]) {
        friends.add(FriendModel.fromMap(doc.data()));
      }

      return friends;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<FriendModel>> getPendingRequests(String userId) async {
    try {
      // Get requests where current user is friendId (received requests)
      final snapshot = await _firestore
          .collection('friends')
          .where('friendId', isEqualTo: userId)
          .where('status', isEqualTo: FriendRequestStatus.pending.name)
          .get();

      return snapshot.docs
          .map((doc) => FriendModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<FriendModel>> getSentRequests(String userId) async {
    try {
      // Get requests where current user sent the request
      final snapshot = await _firestore
          .collection('friends')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: FriendRequestStatus.pending.name)
          .where('requestedBy', isEqualTo: userId)
          .get();

      return snapshot.docs
          .map((doc) => FriendModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<FriendModel?> getFriend(String userId, String friendId) async {
    try {
      final docId = _generateFriendId(userId, friendId);
      final doc = await _firestore.collection('friends').doc(docId).get();

      if (doc.exists) {
        return FriendModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> areFriends(String userId, String friendId) async {
    try {
      final friend = await getFriend(userId, friendId);
      return friend?.status == FriendRequestStatus.accepted;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> isBlocked(String userId, String friendId) async {
    try {
      final friend = await getFriend(userId, friendId);
      return friend?.status == FriendRequestStatus.blocked;
    } catch (e) {
      return false;
    }
  }

  // ============ Report and Ban Operations ============

  @override
  Future<void> reportUser(ReportModel report) async {
    try {
      await _firestore.collection('reports').doc(report.id).set(report.toMap());

      // Check if user should be banned (5 reports from 5 different users)
      final uniqueReporters = await getUniqueReporters(
        report.reportedUser,
        timeWindow: const Duration(days: 30),
      );

      if (uniqueReporters.length >= 5) {
        // Create 7-day ban
        final ban = UserBanModel(
          id: '${report.reportedUser}_${DateTime.now().millisecondsSinceEpoch}',
          userId: report.reportedUser,
          bannedAt: DateTime.now(),
          bannedUntil: DateTime.now().add(const Duration(days: 7)),
          reason: 'Received 5 reports from different users',
          reportCount: uniqueReporters.length,
        );
        await createBan(ban);
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<int> getReportCount(String userId, {Duration? timeWindow}) async {
    try {
      Query query = _firestore
          .collection('reports')
          .where('reportedUser', isEqualTo: userId);

      if (timeWindow != null) {
        final cutoffDate = DateTime.now().subtract(timeWindow);
        query = query.where('reportedAt',
            isGreaterThanOrEqualTo: cutoffDate.toIso8601String());
      }

      final snapshot = await query.get();
      return snapshot.docs.length;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<String>> getUniqueReporters(
    String userId, {
    Duration? timeWindow,
  }) async {
    try {
      Query query = _firestore
          .collection('reports')
          .where('reportedUser', isEqualTo: userId);

      if (timeWindow != null) {
        final cutoffDate = DateTime.now().subtract(timeWindow);
        query = query.where('reportedAt',
            isGreaterThanOrEqualTo: cutoffDate.toIso8601String());
      }

      final snapshot = await query.get();
      final reporters = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['reportedBy'] as String)
          .toSet()
          .toList();

      return reporters;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> createBan(UserBanModel ban) async {
    try {
      await _firestore.collection('bans').doc(ban.id).set(ban.toMap());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserBanModel?> getActiveBan(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('bans')
          .where('userId', isEqualTo: userId)
          .where('active', isEqualTo: true)
          .orderBy('bannedAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      final ban = UserBanModel.fromMap(snapshot.docs.first.data());

      // Check if ban is still active (not expired)
      if (ban.isActive) {
        return ban;
      }

      // Ban expired, mark as inactive
      await _firestore.collection('bans').doc(ban.id).update({'active': false});
      return null;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> isUserBanned(String userId) async {
    try {
      final ban = await getActiveBan(userId);
      return ban != null;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<FriendModel>> searchFriends(String userId, String query) async {
    try {
      final friends = await getFriends(userId);

      if (query.isEmpty) return friends;

      // Simple client-side search by name
      final lowerQuery = query.toLowerCase();
      return friends.where((friend) {
        return friend.friendName.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }
}
