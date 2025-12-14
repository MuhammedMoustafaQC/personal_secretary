import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/task_assignment.dart';
import '../bloc/task_bloc.dart';
import '../../../friends/data/models/friend_model.dart';
import '../../../friends/presentation/bloc/friends_bloc.dart';

/// Dialog for assigning a task to a friend
class TaskAssignmentDialog extends StatefulWidget {
  final String taskId;
  final String taskTitle;
  final String currentUserId;
  final String currentUserName;

  const TaskAssignmentDialog({
    required this.taskId,
    required this.taskTitle,
    required this.currentUserId,
    required this.currentUserName,
    super.key,
  });

  @override
  State<TaskAssignmentDialog> createState() => _TaskAssignmentDialogState();
}

class _TaskAssignmentDialogState extends State<TaskAssignmentDialog> {
  FriendModel? _selectedFriend;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load friends list
    context.read<FriendsBloc>().add(
          LoadFriendsEvent(userId: widget.currentUserId),
        );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.person_add_alt_1, color: Colors.blue.shade600),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assign Task / تعيين مهمة',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.taskTitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 24),

            // Friends List
            Text(
              'Select a friend / اختر صديقًا',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: BlocBuilder<FriendsBloc, FriendsState>(
                builder: (context, state) {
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
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No friends yet / لا يوجد أصدقاء',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                // TODO: Navigate to Friends page
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Add friends from the Friends page',
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Add Friends / إضافة أصدقاء'),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: state.friends.length,
                      itemBuilder: (context, index) {
                        final friend = state.friends[index];
                        final isSelected = _selectedFriend?.id == friend.id;

                        return Card(
                          color: isSelected
                              ? Colors.blue.shade50
                              : null,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              backgroundImage:
                                  friend.friendProfileImage != null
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
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(Icons.check_circle,
                                    color: Colors.blue.shade700)
                                : null,
                            onTap: () {
                              setState(() => _selectedFriend = friend);
                            },
                          ),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),

            const SizedBox(height: 16),

            // Optional Note
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (Optional) / ملاحظة (اختياري)',
                hintText: 'Add a note for the assignee...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note_outlined),
              ),
              maxLines: 2,
            ),

            const SizedBox(height: 16),

            // Info Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Maximum 10 active tasks per user',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel / إلغاء'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _selectedFriend != null ? _assignTask : null,
                  icon: const Icon(Icons.send),
                  label: const Text('Assign / تعيين'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _assignTask() async {
    if (_selectedFriend == null) return;

    // Check active assignment count first
    final taskBloc = context.read<TaskBloc>();

    // TODO: Get active assignment count from repository
    // For now, we'll proceed with the assignment

    final assignment = TaskAssignment(
      assignedBy: widget.currentUserId,
      assignedByName: widget.currentUserName,
      assignedTo: _selectedFriend!.friendId,
      assignedToName: _selectedFriend!.friendName,
      status: TaskAssignmentStatus.pending,
      assignedAt: DateTime.now(),
      responseReason: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      respondedAt: null,
      completedAt: null,
      deletedByAssigner: false,
    );

    taskBloc.add(
      AssignTaskEvent(
        taskId: widget.taskId,
        assignment: assignment,
      ),
    );

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Task assigned to ${_selectedFriend!.friendName}! / تم تعيين المهمة!',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }
}
