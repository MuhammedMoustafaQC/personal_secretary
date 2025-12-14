import 'package:flutter/material.dart';
import '../../data/models/friend_model.dart';

/// Widget for displaying a single friend in the friends list
class FriendListItem extends StatelessWidget {
  final FriendModel friend;
  final String currentUserId;
  final VoidCallback onRemove;
  final VoidCallback onBlock;
  final VoidCallback onReport;

  const FriendListItem({
    required this.friend,
    required this.currentUserId,
    required this.onRemove,
    required this.onBlock,
    required this.onReport,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          backgroundImage: friend.friendProfileImage != null
              ? NetworkImage(friend.friendProfileImage!)
              : null,
          child: friend.friendProfileImage == null
              ? Text(
                  friend.friendName.isNotEmpty
                      ? friend.friendName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                )
              : null,
        ),
        title: Text(
          friend.friendName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Friends since ${_formatDate(friend.requestedAt)}',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'remove':
                onRemove();
                break;
              case 'block':
                onBlock();
                break;
              case 'report':
                onReport();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'remove',
              child: Row(
                children: [
                  Icon(Icons.person_remove, color: Colors.orange),
                  SizedBox(width: 8),
                  Text('Remove Friend / إزالة'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  Icon(Icons.block, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Block / حظر'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Report / إبلاغ'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays < 1) {
      return 'Today';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else if (diff.inDays < 30) {
      return '${(diff.inDays / 7).floor()} weeks ago';
    } else if (diff.inDays < 365) {
      return '${(diff.inDays / 30).floor()} months ago';
    } else {
      return '${(diff.inDays / 365).floor()} years ago';
    }
  }
}
