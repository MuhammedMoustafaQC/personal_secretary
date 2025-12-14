import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';

/// Widget displaying today's task statistics (completed, overdue, total)
class TodayStatisticsWidget extends StatelessWidget {
  final List<TaskModel> todayTasks;

  const TodayStatisticsWidget({
    required this.todayTasks,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final stats = _calculateStatistics();

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Colors.blue.shade600,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Today\'s Tasks / مهام اليوم',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Statistics Cards
            Row(
              children: [
                // Total Tasks
                Expanded(
                  child: _StatCard(
                    icon: Icons.task_alt,
                    label: 'Total / الإجمالي',
                    value: stats['total'].toString(),
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),

                // Completed Tasks
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle,
                    label: 'Done / مكتمل',
                    value: stats['completed'].toString(),
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),

                // Overdue Tasks
                Expanded(
                  child: _StatCard(
                    icon: Icons.warning,
                    label: 'Overdue / متأخر',
                    value: stats['overdue'].toString(),
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress / التقدم',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '${stats['progress'] ?? 0}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (stats['total'] ?? 0) > 0
                        ? (stats['completed'] ?? 0) / (stats['total'] ?? 1)
                        : 0,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      (stats['progress'] ?? 0) == 100
                          ? Colors.green
                          : Colors.blue.shade600,
                    ),
                  ),
                ),
              ],
            ),

            // Pending Count
            if ((stats['pending'] ?? 0) > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.pending_actions,
                      size: 18,
                      color: Colors.orange.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${stats['pending'] ?? 0} pending task${(stats['pending'] ?? 0) > 1 ? 's' : ''} / ${stats['pending'] ?? 0} مهمة معلقة',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Map<String, int> _calculateStatistics() {
    int total = todayTasks.length;
    int completed = todayTasks.where((t) => t.status == 'completed').length;
    int overdue = todayTasks.where((t) => t.isOverdue).length;
    int pending = todayTasks.where((t) => t.status == 'open').length;
    int progress = total > 0 ? ((completed / total) * 100).round() : 0;

    return {
      'total': total,
      'completed': completed,
      'overdue': overdue,
      'pending': pending,
      'progress': progress,
    };
  }
}

/// Individual statistic card
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
