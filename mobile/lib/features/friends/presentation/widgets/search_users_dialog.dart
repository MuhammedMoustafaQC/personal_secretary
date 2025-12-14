import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/friend_model.dart';
import '../bloc/friends_bloc.dart';
import 'package:uuid/uuid.dart';

/// Dialog for searching and adding friends
class SearchUsersDialog extends StatefulWidget {
  final String currentUserId;

  const SearchUsersDialog({
    required this.currentUserId,
    super.key,
  });

  @override
  State<SearchUsersDialog> createState() => _SearchUsersDialogState();
}

class _SearchUsersDialogState extends State<SearchUsersDialog> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.person_search, color: Colors.blue),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Search Users / البحث عن مستخدمين',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // Search Field
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Enter email or username / أدخل البريد أو اسم المستخدم',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _performSearch,
                      ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _performSearch(),
            ),
            const SizedBox(height: 16),

            // Search Results (Placeholder - will be implemented later)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Search functionality coming soon',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'User search will be implemented with Firebase user collection',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a search term / يرجى إدخال كلمة بحث'),
        ),
      );
      return;
    }

    setState(() => _isSearching = true);

    // TODO: Implement user search with Firebase users collection
    // context.read<FriendsBloc>().add(
    //   SearchFriendsEvent(userId: widget.currentUserId, query: query),
    // );

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Search functionality will be implemented'),
      ),
    );
  }

  void _sendFriendRequest(Map<String, dynamic> user) {
    final friendRequest = FriendModel(
      id: const Uuid().v4(),
      userId: widget.currentUserId,
      friendId: user['id'],
      friendName: user['name'] ?? 'Unknown',
      friendProfileImage: user['profileImage'],
      status: FriendRequestStatus.pending,
      requestedBy: widget.currentUserId,
      requestedAt: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.read<FriendsBloc>().add(
          SendFriendRequestEvent(friend: friendRequest),
        );

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Friend request sent to ${user['name']}!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
