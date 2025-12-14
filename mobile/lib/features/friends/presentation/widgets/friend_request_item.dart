import 'package:flutter/material.dart';
import '../../data/models/friend_model.dart';

/// Widget for displaying a friend request (incoming or outgoing)
class FriendRequestItem extends StatelessWidget {
  final FriendModel request;
  final bool isIncoming;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  const FriendRequestItem({
    required this.request,
    required this.isIncoming,
    this.onAccept,
    this.onReject,
    this.onCancel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isIncoming
              ? Colors.green.shade100
              : Colors.blue.shade100,
          backgroundImage: request.friendProfileImage != null
              ? NetworkImage(request.friendProfileImage!)
              : null,
          child: request.friendProfileImage == null
              ? Icon(
                  isIncoming ? Icons.person_add : Icons.person_outline,
                  color: isIncoming
                      ? Colors.green.shade700
                      : Colors.blue.shade700,
                )
              : null,
        ),
        title: Text(
          request.friendName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          isIncoming
              ? 'Sent you a friend request / أرسل طلب صداقة'
              : 'Waiting for response / في انتظار الرد',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: isIncoming
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    tooltip: 'Accept / قبول',
                    onPressed: onAccept,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    tooltip: 'Reject / رفض',
                    onPressed: onReject,
                  ),
                ],
              )
            : IconButton(
                icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                tooltip: 'Cancel / إلغاء',
                onPressed: onCancel,
              ),
      ),
    );
  }
}
