import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/friend_model.dart';
import '../../data/models/report_model.dart';
import '../../data/repositories/friends_repository.dart';

// ============ Events ============
abstract class FriendsEvent extends Equatable {
  const FriendsEvent();

  @override
  List<Object?> get props => [];
}

class LoadFriendsEvent extends FriendsEvent {
  final String userId;

  const LoadFriendsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadPendingRequestsEvent extends FriendsEvent {
  final String userId;

  const LoadPendingRequestsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadSentRequestsEvent extends FriendsEvent {
  final String userId;

  const LoadSentRequestsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class SendFriendRequestEvent extends FriendsEvent {
  final FriendModel friend;

  const SendFriendRequestEvent({required this.friend});

  @override
  List<Object?> get props => [friend];
}

class AcceptFriendRequestEvent extends FriendsEvent {
  final String friendId;
  final String currentUserId;

  const AcceptFriendRequestEvent({
    required this.friendId,
    required this.currentUserId,
  });

  @override
  List<Object?> get props => [friendId, currentUserId];
}

class RejectFriendRequestEvent extends FriendsEvent {
  final String friendId;
  final String currentUserId;

  const RejectFriendRequestEvent({
    required this.friendId,
    required this.currentUserId,
  });

  @override
  List<Object?> get props => [friendId, currentUserId];
}

class RemoveFriendEvent extends FriendsEvent {
  final String friendId;
  final String currentUserId;

  const RemoveFriendEvent({
    required this.friendId,
    required this.currentUserId,
  });

  @override
  List<Object?> get props => [friendId, currentUserId];
}

class BlockUserEvent extends FriendsEvent {
  final String friendId;
  final String currentUserId;

  const BlockUserEvent({
    required this.friendId,
    required this.currentUserId,
  });

  @override
  List<Object?> get props => [friendId, currentUserId];
}

class UnblockUserEvent extends FriendsEvent {
  final String friendId;
  final String currentUserId;

  const UnblockUserEvent({
    required this.friendId,
    required this.currentUserId,
  });

  @override
  List<Object?> get props => [friendId, currentUserId];
}

class ReportUserEvent extends FriendsEvent {
  final ReportModel report;

  const ReportUserEvent({required this.report});

  @override
  List<Object?> get props => [report];
}

class CheckBanStatusEvent extends FriendsEvent {
  final String userId;

  const CheckBanStatusEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class SearchFriendsEvent extends FriendsEvent {
  final String userId;
  final String query;

  const SearchFriendsEvent({
    required this.userId,
    required this.query,
  });

  @override
  List<Object?> get props => [userId, query];
}

// ============ States ============
abstract class FriendsState extends Equatable {
  const FriendsState();

  @override
  List<Object?> get props => [];
}

class FriendsInitial extends FriendsState {
  const FriendsInitial();
}

class FriendsLoading extends FriendsState {
  const FriendsLoading();
}

class FriendsLoaded extends FriendsState {
  final List<FriendModel> friends;

  const FriendsLoaded({required this.friends});

  @override
  List<Object?> get props => [friends];
}

class PendingRequestsLoaded extends FriendsState {
  final List<FriendModel> requests;

  const PendingRequestsLoaded({required this.requests});

  @override
  List<Object?> get props => [requests];
}

class SentRequestsLoaded extends FriendsState {
  final List<FriendModel> requests;

  const SentRequestsLoaded({required this.requests});

  @override
  List<Object?> get props => [requests];
}

class FriendsError extends FriendsState {
  final String message;

  const FriendsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class FriendRequestSent extends FriendsState {
  final String message;

  const FriendRequestSent({required this.message});

  @override
  List<Object?> get props => [message];
}

class FriendRequestAccepted extends FriendsState {
  final String message;

  const FriendRequestAccepted({required this.message});

  @override
  List<Object?> get props => [message];
}

class FriendRequestRejected extends FriendsState {
  final String message;

  const FriendRequestRejected({required this.message});

  @override
  List<Object?> get props => [message];
}

class FriendRemoved extends FriendsState {
  final String message;

  const FriendRemoved({required this.message});

  @override
  List<Object?> get props => [message];
}

class UserBlocked extends FriendsState {
  final String message;

  const UserBlocked({required this.message});

  @override
  List<Object?> get props => [message];
}

class UserUnblocked extends FriendsState {
  final String message;

  const UserUnblocked({required this.message});

  @override
  List<Object?> get props => [message];
}

class UserReported extends FriendsState {
  final String message;

  const UserReported({required this.message});

  @override
  List<Object?> get props => [message];
}

class BanStatusChecked extends FriendsState {
  final bool isBanned;
  final UserBanModel? ban;

  const BanStatusChecked({
    required this.isBanned,
    this.ban,
  });

  @override
  List<Object?> get props => [isBanned, ban];
}

// ============ Bloc ============
class FriendsBloc extends Bloc<FriendsEvent, FriendsState> {
  final FriendsRepository _friendsRepository;

  FriendsBloc({required FriendsRepository friendsRepository})
      : _friendsRepository = friendsRepository,
        super(const FriendsInitial()) {
    on<LoadFriendsEvent>(_onLoadFriends);
    on<LoadPendingRequestsEvent>(_onLoadPendingRequests);
    on<LoadSentRequestsEvent>(_onLoadSentRequests);
    on<SendFriendRequestEvent>(_onSendFriendRequest);
    on<AcceptFriendRequestEvent>(_onAcceptFriendRequest);
    on<RejectFriendRequestEvent>(_onRejectFriendRequest);
    on<RemoveFriendEvent>(_onRemoveFriend);
    on<BlockUserEvent>(_onBlockUser);
    on<UnblockUserEvent>(_onUnblockUser);
    on<ReportUserEvent>(_onReportUser);
    on<CheckBanStatusEvent>(_onCheckBanStatus);
    on<SearchFriendsEvent>(_onSearchFriends);
  }

  Future<void> _onLoadFriends(
    LoadFriendsEvent event,
    Emitter<FriendsState> emit,
  ) async {
    emit(const FriendsLoading());
    try {
      final friends = await _friendsRepository.getFriends(event.userId);
      friends.sort((a, b) => a.friendName.compareTo(b.friendName));
      emit(FriendsLoaded(friends: friends));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to load friends'));
    }
  }

  Future<void> _onLoadPendingRequests(
    LoadPendingRequestsEvent event,
    Emitter<FriendsState> emit,
  ) async {
    emit(const FriendsLoading());
    try {
      final requests = await _friendsRepository.getPendingRequests(event.userId);
      requests.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
      emit(PendingRequestsLoaded(requests: requests));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to load pending requests'));
    }
  }

  Future<void> _onLoadSentRequests(
    LoadSentRequestsEvent event,
    Emitter<FriendsState> emit,
  ) async {
    emit(const FriendsLoading());
    try {
      final requests = await _friendsRepository.getSentRequests(event.userId);
      requests.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
      emit(SentRequestsLoaded(requests: requests));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to load sent requests'));
    }
  }

  Future<void> _onSendFriendRequest(
    SendFriendRequestEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.sendFriendRequest(event.friend);
      emit(const FriendRequestSent(message: 'Friend request sent'));
    } catch (e) {
      if (e.toString().contains('banned')) {
        emit(const FriendsError(
          message: 'You are temporarily banned from sending friend requests',
        ));
      } else {
        emit(const FriendsError(message: 'Failed to send friend request'));
      }
    }
  }

  Future<void> _onAcceptFriendRequest(
    AcceptFriendRequestEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.acceptFriendRequest(
        event.friendId,
        event.currentUserId,
      );
      emit(const FriendRequestAccepted(message: 'Friend request accepted'));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to accept friend request'));
    }
  }

  Future<void> _onRejectFriendRequest(
    RejectFriendRequestEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.rejectFriendRequest(
        event.friendId,
        event.currentUserId,
      );
      emit(const FriendRequestRejected(message: 'Friend request rejected'));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to reject friend request'));
    }
  }

  Future<void> _onRemoveFriend(
    RemoveFriendEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.removeFriend(
        event.friendId,
        event.currentUserId,
      );
      emit(const FriendRemoved(message: 'Friend removed'));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to remove friend'));
    }
  }

  Future<void> _onBlockUser(
    BlockUserEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.blockUser(
        event.friendId,
        event.currentUserId,
      );
      emit(const UserBlocked(message: 'User blocked'));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to block user'));
    }
  }

  Future<void> _onUnblockUser(
    UnblockUserEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.unblockUser(
        event.friendId,
        event.currentUserId,
      );
      emit(const UserUnblocked(message: 'User unblocked'));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to unblock user'));
    }
  }

  Future<void> _onReportUser(
    ReportUserEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      await _friendsRepository.reportUser(event.report);
      emit(const UserReported(message: 'User reported successfully'));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to report user'));
    }
  }

  Future<void> _onCheckBanStatus(
    CheckBanStatusEvent event,
    Emitter<FriendsState> emit,
  ) async {
    try {
      final ban = await _friendsRepository.getActiveBan(event.userId);
      emit(BanStatusChecked(
        isBanned: ban != null,
        ban: ban,
      ));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to check ban status'));
    }
  }

  Future<void> _onSearchFriends(
    SearchFriendsEvent event,
    Emitter<FriendsState> emit,
  ) async {
    emit(const FriendsLoading());
    try {
      final friends = await _friendsRepository.searchFriends(
        event.userId,
        event.query,
      );
      emit(FriendsLoaded(friends: friends));
    } catch (e) {
      emit(const FriendsError(message: 'Failed to search friends'));
    }
  }
}
