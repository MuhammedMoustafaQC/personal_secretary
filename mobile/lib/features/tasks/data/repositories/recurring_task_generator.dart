import '../models/task_model.dart';
import 'package:uuid/uuid.dart';

/// Helper class for generating recurring task instances
class RecurringTaskGenerator {
  static const uuid = Uuid();
  static const int maxDaysToGenerate = 3650; // 10 years

  /// Generate recurring task instances up to endDate or maxDaysToGenerate
  static List<TaskModel> generateRecurringInstances(
    TaskModel template, {
    DateTime? endDate,
    int? maxInstances,
  }) {
    final instances = <TaskModel>[];
    final recurrence = template.recurrence;

    // Non-recurring tasks don't need generation
    if (recurrence.type == 'once') {
      return [template];
    }

    // Calculate the actual end date
    final DateTime actualEndDate;
    if (endDate != null && template.recurrenceEndDate != null) {
      // Use the earlier of the two
      actualEndDate = endDate.isBefore(template.recurrenceEndDate!)
          ? endDate
          : template.recurrenceEndDate!;
    } else if (endDate != null) {
      actualEndDate = endDate;
    } else if (template.recurrenceEndDate != null) {
      actualEndDate = template.recurrenceEndDate!;
    } else {
      // No end date specified, use max days
      actualEndDate = template.dueDate.add(const Duration(days: maxDaysToGenerate));
    }

    // Generate recurrence group ID if not exists
    final groupId = template.recurrenceGroupId ?? uuid.v4();

    DateTime currentDate = template.dueDate;
    int instanceCount = 0;
    final maxCount = maxInstances ?? 1000; // Safety limit

    while (currentDate.isBefore(actualEndDate) ||
           currentDate.isAtSameMomentAs(actualEndDate)) {
      if (instanceCount >= maxCount) break;

      // Create instance for this date
      instances.add(template.copyWith(
        id: uuid.v4(),
        dueDate: currentDate,
        recurrenceGroupId: groupId,
        status: 'open',
        isOverdue: false,
        completionDetails: null, // Clear completion details for new instances
      ));

      instanceCount++;

      // Calculate next occurrence
      final nextDate = _calculateNextOccurrence(currentDate, recurrence);
      if (nextDate == null || nextDate.isAtSameMomentAs(currentDate)) {
        break; // Prevent infinite loop
      }
      currentDate = nextDate;
    }

    return instances;
  }

  /// Calculate the next occurrence date based on recurrence rule
  static DateTime? _calculateNextOccurrence(
    DateTime currentDate,
    RecurrenceRule recurrence,
  ) {
    switch (recurrence.type) {
      case 'daily':
        return currentDate.add(const Duration(days: 1));

      case 'weekly':
        if (recurrence.daysOfWeek != null && recurrence.daysOfWeek!.isNotEmpty) {
          // Custom weekly with specific days
          return _getNextWeeklyOccurrence(currentDate, recurrence.daysOfWeek!);
        }
        // Default: same day next week
        return currentDate.add(const Duration(days: 7));

      case 'monthly':
        // Same day of month, next month
        final nextMonth = DateTime(
          currentDate.year,
          currentDate.month + 1,
          currentDate.day,
        );
        return nextMonth;

      case 'yearly':
        // Same day and month, next year
        return DateTime(
          currentDate.year + 1,
          currentDate.month,
          currentDate.day,
        );

      case 'custom':
        if (recurrence.intervalDays != null && recurrence.intervalDays! > 0) {
          return currentDate.add(Duration(days: recurrence.intervalDays!));
        }
        return null;

      default:
        return null;
    }
  }

  /// Get next occurrence for custom weekly recurrence
  static DateTime _getNextWeeklyOccurrence(
    DateTime currentDate,
    List<int> daysOfWeek,
  ) {
    // Sort days of week
    final sortedDays = [...daysOfWeek]..sort();
    final currentWeekday = currentDate.weekday; // 1=Mon, 7=Sun

    // Find next day in current week
    for (final day in sortedDays) {
      if (day > currentWeekday) {
        final daysToAdd = day - currentWeekday;
        return currentDate.add(Duration(days: daysToAdd));
      }
    }

    // No more days this week, go to first day of next week
    final firstDay = sortedDays.first;
    final daysToAdd = (7 - currentWeekday) + firstDay;
    return currentDate.add(Duration(days: daysToAdd));
  }

  /// Update all future instances of a recurring task
  static List<TaskModel> updateFutureInstances(
    List<TaskModel> allInstances,
    TaskModel updatedTemplate,
    DateTime fromDate,
  ) {
    final groupId = updatedTemplate.recurrenceGroupId;
    if (groupId == null) return allInstances;

    return allInstances.map((instance) {
      // Only update instances from the same group that are on or after fromDate
      if (instance.recurrenceGroupId == groupId &&
          (instance.dueDate.isAfter(fromDate) ||
              instance.dueDate.isAtSameMomentAs(fromDate))) {
        return instance.copyWith(
          title: updatedTemplate.title,
          description: updatedTemplate.description,
          dueTime: updatedTemplate.dueTime,
          priority: updatedTemplate.priority,
          categoryId: updatedTemplate.categoryId,
          // Don't update: dueDate, status, completionDetails, assignment
        );
      }
      return instance;
    }).toList();
  }

  /// Delete all future instances of a recurring task
  static List<String> getFutureInstanceIds(
    List<TaskModel> allInstances,
    String recurrenceGroupId,
    DateTime fromDate,
  ) {
    return allInstances
        .where((instance) =>
            instance.recurrenceGroupId == recurrenceGroupId &&
            (instance.dueDate.isAfter(fromDate) ||
                instance.dueDate.isAtSameMomentAs(fromDate)))
        .map((instance) => instance.id)
        .toList();
  }

  /// Check if we need to regenerate instances (when approaching the end)
  static bool shouldRegenerateInstances(
    List<TaskModel> existingInstances,
    DateTime currentDate,
  ) {
    if (existingInstances.isEmpty) return false;

    // Find the latest instance
    final latestInstance = existingInstances.reduce((a, b) =>
        a.dueDate.isAfter(b.dueDate) ? a : b);

    // Regenerate if we're within 30 days of the last instance
    final daysDifference = latestInstance.dueDate.difference(currentDate).inDays;
    return daysDifference <= 30;
  }
}
