import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';
import 'package:intl/intl.dart';

/// Enhanced task card widget with improved styling for overdue tasks
class TaskCardWidget extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const TaskCardWidget({
    required this.task,
    this.onTap,
    this.onComplete,
    this.onDelete,
    this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue && task.status != 'completed';
    final isCompleted = task.status == 'completed';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: isOverdue ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isOverdue
              ? Colors.red.shade300
              : isCompleted
                  ? Colors.green.shade200
                  : Colors.grey.shade200,
          width: isOverdue ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: isOverdue
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.shade50,
                      Colors.red.shade50.withValues(alpha: 0.3),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                )
              : isCompleted
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.green.shade50.withValues(alpha: 0.3),
                    )
                  : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Priority Indicator
                    _buildPriorityIndicator(),
                    const SizedBox(width: 12),

                    // Title
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: isOverdue
                              ? Colors.red.shade900
                              : isCompleted
                                  ? Colors.grey.shade600
                                  : Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Status Icon
                    if (isCompleted)
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade600,
                        size: 24,
                      )
                    else if (isOverdue)
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red.shade600,
                        size: 24,
                      ),
                  ],
                ),

                // Description
                if (task.description != null && task.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    task.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: isCompleted
                          ? Colors.grey.shade500
                          : Colors.grey.shade700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 12),

                // Metadata Row
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    // Due Date
                    _buildMetadataChip(
                      icon: Icons.calendar_today,
                      label: _formatDate(task.dueDate),
                      color: isOverdue
                          ? Colors.red
                          : isCompleted
                              ? Colors.grey
                              : Colors.blue,
                      isOverdue: isOverdue,
                    ),

                    // Due Time
                    if (task.dueTime != null)
                      _buildMetadataChip(
                        icon: Icons.access_time,
                        label: task.dueTime!,
                        color: isOverdue
                            ? Colors.red
                            : isCompleted
                                ? Colors.grey
                                : Colors.blue,
                      ),

                    // Category
                    if (task.categoryId != null)
                      _buildMetadataChip(
                        icon: Icons.category,
                        label: task.categoryId!,
                        color: Colors.purple,
                      ),

                    // Sub-tasks count
                    if (task.subTasks.isNotEmpty)
                      _buildMetadataChip(
                        icon: Icons.checklist,
                        label:
                            '${task.subTasks.where((st) => st.isDone).length}/${task.subTasks.length}',
                        color: Colors.teal,
                      ),

                    // Recurring indicator
                    if (task.recurrence.type != 'once')
                      _buildMetadataChip(
                        icon: Icons.repeat,
                        label: task.recurrence.type,
                        color: Colors.indigo,
                      ),

                    // Assignment indicator
                    if (task.assignment != null)
                      _buildMetadataChip(
                        icon: Icons.person,
                        label: task.assignment!.assignedToName,
                        color: Colors.orange,
                      ),
                  ],
                ),

                // Overdue Warning Banner
                if (isOverdue) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 18,
                          color: Colors.red.shade800,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Overdue by ${_getOverdueDuration()} / متأخر',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Action Buttons
                if (onComplete != null ||
                    onEdit != null ||
                    onDelete != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onEdit != null)
                        TextButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Edit'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      if (onComplete != null && !isCompleted)
                        TextButton.icon(
                          onPressed: onComplete,
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Complete'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      if (onDelete != null)
                        TextButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete, size: 16),
                          label: const Text('Delete'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityIndicator() {
    Color color;
    IconData icon;

    switch (task.priority) {
      case 'high':
        color = Colors.red;
        icon = Icons.flag;
        break;
      case 'medium':
        color = Colors.orange;
        icon = Icons.flag;
        break;
      case 'low':
        color = Colors.green;
        icon = Icons.flag_outlined;
        break;
      default:
        color = Colors.blue;
        icon = Icons.flag_outlined;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color,
        size: 20,
      ),
    );
  }

  Widget _buildMetadataChip({
    required IconData icon,
    required String label,
    required Color color,
    bool isOverdue = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isOverdue ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: isOverdue ? 0.5 : 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isOverdue ? FontWeight.bold : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);
    final difference = taskDate.difference(today).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference > 1 && difference < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  String _getOverdueDuration() {
    final now = DateTime.now();
    final dueDate = task.dueDate;
    final difference = now.difference(dueDate);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''}';
    } else {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    }
  }
}
