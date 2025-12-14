import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';

/// Search delegate for filtering tasks by title, date, or category
class TaskSearchDelegate extends SearchDelegate<TaskModel?> {
  final List<TaskModel> tasks;
  final Function(TaskModel) onTaskTap;

  TaskSearchDelegate({
    required this.tasks,
    required this.onTaskTap,
  });

  @override
  String get searchFieldLabel => 'Search tasks / ابحث عن المهام';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = _filterTasks(query);

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks found / لم يتم العثور على مهام',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final task = results[index];
        return _TaskSearchTile(
          task: task,
          query: query,
          onTap: () {
            close(context, task);
            onTaskTap(task);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return _buildEmptyState();
    }

    final suggestions = _filterTasks(query);

    if (suggestions.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      itemCount: suggestions.length > 10 ? 10 : suggestions.length,
      itemBuilder: (context, index) {
        final task = suggestions[index];
        return _TaskSearchTile(
          task: task,
          query: query,
          onTap: () {
            close(context, task);
            onTaskTap(task);
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Search by title, date, or category',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SearchHint(
                  icon: Icons.title,
                  text: 'Search by title: "Buy groceries"',
                ),
                const SizedBox(height: 8),
                _SearchHint(
                  icon: Icons.calendar_today,
                  text: 'Search by date: "2024" or "December"',
                ),
                const SizedBox(height: 8),
                _SearchHint(
                  icon: Icons.category,
                  text: 'Search by category: "Work" or "Personal"',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<TaskModel> _filterTasks(String searchQuery) {
    if (searchQuery.isEmpty) return [];

    final lowerQuery = searchQuery.toLowerCase();

    return tasks.where((task) {
      // Search by title
      final titleMatch = task.title.toLowerCase().contains(lowerQuery);

      // Search by description
      final descriptionMatch =
          task.description?.toLowerCase().contains(lowerQuery) ?? false;

      // Search by category
      final categoryMatch =
          (task.categoryId?.toLowerCase() ?? '').contains(lowerQuery);

      // Search by date (year, month name, or full date)
      final dateMatch = _matchesDate(task.dueDate, lowerQuery);

      // Search by status
      final statusMatch = task.status.toLowerCase().contains(lowerQuery);

      // Search by priority
      final priorityMatch = task.priority.toLowerCase().contains(lowerQuery);

      return titleMatch ||
          descriptionMatch ||
          categoryMatch ||
          dateMatch ||
          statusMatch ||
          priorityMatch;
    }).toList();
  }

  bool _matchesDate(DateTime date, String query) {
    // Year match
    if (date.year.toString().contains(query)) return true;

    // Month number match
    if (date.month.toString().contains(query)) return true;

    // Month name match (English)
    const monthNames = [
      'january',
      'february',
      'march',
      'april',
      'may',
      'june',
      'july',
      'august',
      'september',
      'october',
      'november',
      'december'
    ];
    if (monthNames[date.month - 1].contains(query)) return true;

    // Day match
    if (date.day.toString().contains(query)) return true;

    // Full date string match
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    if (dateStr.contains(query)) return true;

    return false;
  }
}

/// Individual task tile in search results
class _TaskSearchTile extends StatelessWidget {
  final TaskModel task;
  final String query;
  final VoidCallback onTap;

  const _TaskSearchTile({
    required this.task,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getPriorityColor().withValues(alpha: 0.2),
          child: Icon(
            task.status == 'completed'
                ? Icons.check_circle
                : task.isOverdue
                    ? Icons.warning
                    : Icons.task_alt,
            color: _getPriorityColor(),
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration:
                task.status == 'completed' ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description != null && task.description!.isNotEmpty)
              Text(
                task.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 12, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  _formatDate(task.dueDate),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (task.categoryId != null) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.category, size: 12, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    task.categoryId!,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: _buildStatusChip(),
        onTap: onTap,
      ),
    );
  }

  Widget _buildStatusChip() {
    String label;
    Color color;

    if (task.status == 'completed') {
      label = 'Done';
      color = Colors.green;
    } else if (task.isOverdue) {
      label = 'Overdue';
      color = Colors.red;
    } else {
      label = 'Open';
      color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _getPriorityColor() {
    switch (task.priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) {
      return 'Today';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (taskDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

/// Search hint widget
class _SearchHint extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SearchHint({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }
}
