import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/friends_bloc.dart';
import '../../data/models/friend_model.dart';
import '../widgets/friend_list_item.dart';
import '../widgets/friend_request_item.dart';
import '../widgets/search_users_dialog.dart';

/// Main page for managing friends and friend requests
class FriendsPage extends StatefulWidget {
  final String userId;

  const FriendsPage({
    required this.userId,
    super.key,
  });

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Load friends and pending requests
    context.read<FriendsBloc>().add(LoadFriendsEvent(userId: widget.userId));
    context.read<FriendsBloc>().add(
          LoadPendingRequestsEvent(userId: widget.userId),
        );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends / الأصدقاء'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.people),
              text: 'Friends / الأصدقاء',
            ),
            Tab(
              icon: Icon(Icons.person_add),
              text: 'Requests / الطلبات',
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh / تحديث',
            onPressed: () {
              context
                  .read<FriendsBloc>()
                  .add(LoadFriendsEvent(userId: widget.userId));
              context.read<FriendsBloc>().add(
                    LoadPendingRequestsEvent(userId: widget.userId),
                  );
            },
          ),
        ],
      ),
      body: BlocConsumer<FriendsBloc, FriendsState>(
        listener: (context, state) {
          if (state is FriendsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is FriendRequestSent) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Friend request sent! / تم إرسال طلب الصداقة!'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is FriendRequestAccepted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Friend request accepted! / تم قبول الطلب!'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is FriendRemoved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Friend removed / تمت إزالة الصديق'),
                backgroundColor: Colors.orange,
              ),
            );
          } else if (state is UserBlocked) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('User blocked / تم حظر المستخدم'),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is UserReported) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('User reported / تم الإبلاغ عن المستخدم'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        },
        builder: (context, state) {
          return TabBarView(
            controller: _tabController,
            children: [
              // Friends Tab
              _buildFriendsTab(state),

              // Requests Tab
              _buildRequestsTab(state),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSearchUsersDialog(context),
        icon: const Icon(Icons.person_search),
        label: const Text('Add Friend / إضافة صديق'),
      ),
    );
  }

  Widget _buildFriendsTab(FriendsState state) {
    if (state is FriendsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is FriendsLoaded) {
      if (state.friends.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No friends yet / لا يوجد أصدقاء بعد',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the button below to add friends',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          context.read<FriendsBloc>().add(
                LoadFriendsEvent(userId: widget.userId),
              );
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: state.friends.length,
          itemBuilder: (context, index) {
            final friend = state.friends[index];
            return FriendListItem(
              friend: friend,
              currentUserId: widget.userId,
              onRemove: () => _confirmRemoveFriend(friend),
              onBlock: () => _confirmBlockUser(friend),
              onReport: () => _showReportDialog(friend),
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildRequestsTab(FriendsState state) {
    if (state is PendingRequestsLoaded) {
      final incomingRequests = state.requests
          .where((r) => r.isPendingIncoming)
          .toList();
      final outgoingRequests = state.requests
          .where((r) => r.isPendingOutgoing)
          .toList();

      if (incomingRequests.isEmpty && outgoingRequests.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No pending requests / لا توجد طلبات معلقة',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.all(8),
        children: [
          if (incomingRequests.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Incoming Requests / الطلبات الواردة (${incomingRequests.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...incomingRequests.map(
              (request) => FriendRequestItem(
                request: request,
                isIncoming: true,
                onAccept: () => _acceptRequest(request),
                onReject: () => _rejectRequest(request),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (outgoingRequests.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Outgoing Requests / الطلبات المرسلة (${outgoingRequests.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...outgoingRequests.map(
              (request) => FriendRequestItem(
                request: request,
                isIncoming: false,
                onCancel: () => _cancelRequest(request),
              ),
            ),
          ],
        ],
      );
    }

    return const SizedBox.shrink();
  }

  void _showSearchUsersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SearchUsersDialog(
        currentUserId: widget.userId,
      ),
    );
  }

  void _confirmRemoveFriend(FriendModel friend) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Friend / إزالة صديق'),
        content: Text(
          'Are you sure you want to remove ${friend.friendName} from your friends? / هل أنت متأكد من إزالة ${friend.friendName}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel / إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<FriendsBloc>().add(
                    RemoveFriendEvent(
                      friendId: friend.id,
                      currentUserId: widget.userId,
                    ),
                  );
              Navigator.pop(context);

              // Reload friends list
              context.read<FriendsBloc>().add(
                    LoadFriendsEvent(userId: widget.userId),
                  );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove / إزالة'),
          ),
        ],
      ),
    );
  }

  void _confirmBlockUser(FriendModel friend) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block User / حظر مستخدم'),
        content: Text(
          'Are you sure you want to block ${friend.friendName}? / هل أنت متأكد من حظر ${friend.friendName}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel / إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<FriendsBloc>().add(
                    BlockUserEvent(
                      friendId: friend.friendId,
                      currentUserId: widget.userId,
                    ),
                  );
              Navigator.pop(context);

              // Reload friends list
              context.read<FriendsBloc>().add(
                    LoadFriendsEvent(userId: widget.userId),
                  );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Block / حظر'),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(FriendModel friend) {
    // TODO: Implement report dialog with reason selection
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report User / الإبلاغ عن مستخدم'),
        content: const Text(
          'Report this user for spam or abuse? / الإبلاغ عن هذا المستخدم؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel / إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Create ReportModel and dispatch ReportUserEvent
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report functionality will be implemented'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Report / إبلاغ'),
          ),
        ],
      ),
    );
  }

  void _acceptRequest(FriendModel request) {
    context.read<FriendsBloc>().add(
          AcceptFriendRequestEvent(
            friendId: request.id,
            currentUserId: widget.userId,
          ),
        );

    // Reload both lists
    context.read<FriendsBloc>().add(
          LoadFriendsEvent(userId: widget.userId),
        );
    context.read<FriendsBloc>().add(
          LoadPendingRequestsEvent(userId: widget.userId),
        );
  }

  void _rejectRequest(FriendModel request) {
    context.read<FriendsBloc>().add(
          RejectFriendRequestEvent(
            friendId: request.id,
            currentUserId: widget.userId,
          ),
        );

    // Reload requests
    context.read<FriendsBloc>().add(
          LoadPendingRequestsEvent(userId: widget.userId),
        );
  }

  void _cancelRequest(FriendModel request) {
    context.read<FriendsBloc>().add(
          RemoveFriendEvent(
            friendId: request.id,
            currentUserId: widget.userId,
          ),
        );

    // Reload requests
    context.read<FriendsBloc>().add(
          LoadPendingRequestsEvent(userId: widget.userId),
        );
  }
}
