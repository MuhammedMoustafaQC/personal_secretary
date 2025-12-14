import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../models/task_completion_details.dart';
import '../models/task_assignment.dart';
import '../models/sub_task.dart';
import 'recurring_task_generator.dart';

/// Repository for managing tasks.
abstract class TaskRepository {
  Future<void> createTask(TaskModel task);
  Future<TaskModel?> getTask(String taskId);
  Future<List<TaskModel>> getUserTasks(String userId, {DateTime? date});
  Future<List<TaskModel>> getTodayTasks(String userId);
  Future<void> updateTask(TaskModel task);
  Future<void> completeTask(String userId, String taskId);
  Future<void> deleteTask(String taskId);
  Future<void> handleOverdueTasks(String userId);
  Future<List<TaskModel>> getTasksWithRecurrence(String userId, DateTime date);

  // New methods for completion with details
  Future<void> completeTaskWithDetails(String taskId, TaskCompletionDetails completionDetails);
  Future<void> uncompleteTask(String taskId);

  // New methods for assignment
  Future<void> assignTask(String taskId, TaskAssignment assignment);
  Future<void> updateAssignment(String taskId, TaskAssignment assignment);
  Future<List<TaskModel>> getAssignedTasks(String userId);
  Future<List<TaskModel>> getTasksAssignedByUser(String userId);
  Future<int> getActiveAssignmentCount(String assigneeId);

  // New methods for sub-tasks
  Future<void> addSubTask(String taskId, SubTask subTask);
  Future<void> updateSubTask(String taskId, SubTask subTask);
  Future<void> deleteSubTask(String taskId, String subTaskId);
  Future<void> toggleSubTask(String taskId, String subTaskId);

  // New methods for recurring tasks
  Future<void> createRecurringTask(TaskModel template);
  Future<void> updateRecurringTask(String taskId, TaskModel updatedTask, bool updateFutureOnly);
  Future<void> deleteRecurringTask(String taskId, bool deleteFutureOnly);
  Future<List<TaskModel>> getRecurringInstances(String recurrenceGroupId);
}

/// Firebase implementation of TaskRepository.
class FirebaseTaskRepository implements TaskRepository {
  final FirebaseFirestore _firestore;

  FirebaseTaskRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> createTask(TaskModel task) async {
    try {
      await _firestore.collection('tasks').doc(task.id).set(task.toMap());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<TaskModel?> getTask(String taskId) async {
    try {
      final doc = await _firestore.collection('tasks').doc(taskId).get();
      if (doc.exists) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>> getUserTasks(String userId, {DateTime? date}) async {
    try {
      Query query = _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId);

      if (date != null) {
        final dateOnly = DateTime(date.year, date.month, date.day);
        final nextDay =
            dateOnly.add(const Duration(days: 1));
        query = query
            .where('dueDate', isGreaterThanOrEqualTo: dateOnly.toIso8601String())
            .where('dueDate', isLessThan: nextDay.toIso8601String());
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>> getTodayTasks(String userId) async {
    try {
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);

      // Optimized: Single query to get all open/overdue tasks up to end of today
      // This includes both overdue tasks and today's tasks in one query
      final snapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('dueDate',
              isLessThan:
                  todayOnly.add(const Duration(days: 1)).toIso8601String())
          .where('status', whereIn: ['open', 'overdue'])
          .orderBy('dueDate')
          .get();

      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    try {
      await _firestore.collection('tasks').doc(task.id).update({
        'title': task.title,
        'description': task.description,
        'dueDate': task.dueDate.toIso8601String(),
        'dueTime': task.dueTime,
        'status': task.status,
        'priority': task.priority,
        'categoryId': task.categoryId,
        'recurrence': task.recurrence.toMap(),
        'isOverdue': task.isOverdue,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> completeTask(String userId, String taskId) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        await updateTask(task.copyWith(status: 'done'));
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> handleOverdueTasks(String userId) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      // Fetch all open/overdue tasks
      final snapshotOverdue = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: ['open', 'overdue'])
          .get();

      for (final doc in snapshotOverdue.docs) {
        final task = TaskModel.fromMap(doc.data());
        final taskDateOnly = DateTime(
          task.dueDate.year,
          task.dueDate.month,
          task.dueDate.day,
        );

        if (taskDateOnly.isBefore(today)) {
          // Task is overdue; update status
          await updateTask(task.copyWith(status: 'overdue'));
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>> getTasksWithRecurrence(
    String userId,
    DateTime date,
  ) async {
    try {
      // Get all tasks for this user that should appear on this date
      // This includes regular tasks + recurring tasks
      final dateOnly = DateTime(date.year, date.month, date.day);
      final dayOfWeek = dateOnly.weekday; // 1=Monday, 7=Sunday

      final snapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .get();

      final applicableTasks = <TaskModel>[];

      for (final doc in snapshot.docs) {
        final task = TaskModel.fromMap(doc.data());

        // Check if task applies to this date
        if (_shouldShowTaskOnDate(task, dateOnly, dayOfWeek)) {
          applicableTasks.add(task);
        }
      }

      return applicableTasks;
    } catch (e) {
      rethrow;
    }
  }

  /// Helper: Check if task should appear on a specific date.
  bool _shouldShowTaskOnDate(TaskModel task, DateTime dateOnly, int dayOfWeek) {
    final recurrence = task.recurrence;

    switch (recurrence.type) {
      case 'once':
        return dateOnly.isAtSameMomentAs(DateTime(
          task.dueDate.year,
          task.dueDate.month,
          task.dueDate.day,
        ));
      case 'daily':
        return true; // Always show daily tasks
      case 'weekly':
        if (recurrence.daysOfWeek != null &&
            recurrence.daysOfWeek!.isNotEmpty) {
          return recurrence.daysOfWeek!.contains(dayOfWeek);
        }
        // Default: same day of week as original due date
        return dateOnly.weekday == task.dueDate.weekday;
      case 'monthly':
        return dateOnly.day == task.dueDate.day;
      case 'yearly':
        return dateOnly.month == task.dueDate.month &&
            dateOnly.day == task.dueDate.day;
      case 'custom':
        if (recurrence.intervalDays != null && recurrence.intervalDays! > 0) {
          final diff = dateOnly.difference(DateTime(
            task.dueDate.year,
            task.dueDate.month,
            task.dueDate.day,
          ));
          return diff.inDays % recurrence.intervalDays! == 0 &&
              diff.isNegative == false;
        }
        return false;
      default:
        return false;
    }
  }

  // ============ Completion with Details ============

  @override
  Future<void> completeTaskWithDetails(
    String taskId,
    TaskCompletionDetails completionDetails,
  ) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'status': 'done',
        'completionDetails': completionDetails.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> uncompleteTask(String taskId) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        await _firestore.collection('tasks').doc(taskId).update({
          'status': task.isOverdueNow ? 'overdue' : 'open',
          'completionDetails': null,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // ============ Assignment ============

  @override
  Future<void> assignTask(String taskId, TaskAssignment assignment) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'assignment': assignment.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateAssignment(
    String taskId,
    TaskAssignment assignment,
  ) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'assignment': assignment.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>> getAssignedTasks(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('tasks')
          .where('assignment.assignedTo', isEqualTo: userId)
          .where('assignment.deletedByAssigner', isEqualTo: false)
          .get();

      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>> getTasksAssignedByUser(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('tasks')
          .where('assignment.assignedBy', isEqualTo: userId)
          .get();

      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<int> getActiveAssignmentCount(String assigneeId) async {
    try {
      final snapshot = await _firestore
          .collection('tasks')
          .where('assignment.assignedTo', isEqualTo: assigneeId)
          .where('assignment.status', whereIn: ['pending', 'accepted'])
          .get();

      return snapshot.docs.length;
    } catch (e) {
      rethrow;
    }
  }

  // ============ Sub-tasks ============

  @override
  Future<void> addSubTask(String taskId, SubTask subTask) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        final updatedSubTasks = [...task.subTasks, subTask];
        await _firestore.collection('tasks').doc(taskId).update({
          'subTasks': updatedSubTasks.map((st) => st.toMap()).toList(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateSubTask(String taskId, SubTask subTask) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        final updatedSubTasks = task.subTasks
            .map((st) => st.id == subTask.id ? subTask : st)
            .toList();
        await _firestore.collection('tasks').doc(taskId).update({
          'subTasks': updatedSubTasks.map((st) => st.toMap()).toList(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteSubTask(String taskId, String subTaskId) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        final updatedSubTasks =
            task.subTasks.where((st) => st.id != subTaskId).toList();
        await _firestore.collection('tasks').doc(taskId).update({
          'subTasks': updatedSubTasks.map((st) => st.toMap()).toList(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> toggleSubTask(String taskId, String subTaskId) async {
    try {
      final task = await getTask(taskId);
      if (task != null) {
        final updatedSubTasks = task.subTasks.map((st) {
          if (st.id == subTaskId) {
            return st.toggle();
          }
          return st;
        }).toList();
        await _firestore.collection('tasks').doc(taskId).update({
          'subTasks': updatedSubTasks.map((st) => st.toMap()).toList(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // ============ Recurring Tasks ============

  @override
  Future<void> createRecurringTask(TaskModel template) async {
    try {
      // Generate all instances
      final instances = RecurringTaskGenerator.generateRecurringInstances(
        template,
        endDate: template.recurrenceEndDate,
      );

      // Create all instances in a batch
      final batch = _firestore.batch();
      for (final instance in instances) {
        final docRef = _firestore.collection('tasks').doc(instance.id);
        batch.set(docRef, instance.toMap());
      }
      await batch.commit();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateRecurringTask(
    String taskId,
    TaskModel updatedTask,
    bool updateFutureOnly,
  ) async {
    try {
      if (!updateFutureOnly) {
        // Update only this instance
        await updateTask(updatedTask);
        return;
      }

      // Update all future instances
      final task = await getTask(taskId);
      if (task == null || task.recurrenceGroupId == null) {
        await updateTask(updatedTask);
        return;
      }

      // Get all instances in this group
      final instances = await getRecurringInstances(task.recurrenceGroupId!);

      // Update future instances
      final batch = _firestore.batch();
      for (final instance in instances) {
        if (instance.dueDate.isAfter(task.dueDate) ||
            instance.dueDate.isAtSameMomentAs(task.dueDate)) {
          final docRef = _firestore.collection('tasks').doc(instance.id);
          batch.update(docRef, {
            'title': updatedTask.title,
            'description': updatedTask.description,
            'dueTime': updatedTask.dueTime,
            'priority': updatedTask.priority,
            'categoryId': updatedTask.categoryId,
            'updatedAt': DateTime.now().toIso8601String(),
          });
        }
      }
      await batch.commit();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteRecurringTask(String taskId, bool deleteFutureOnly) async {
    try {
      if (!deleteFutureOnly) {
        // Delete only this instance
        await deleteTask(taskId);
        return;
      }

      // Delete all future instances
      final task = await getTask(taskId);
      if (task == null || task.recurrenceGroupId == null) {
        await deleteTask(taskId);
        return;
      }

      // Get all instances in this group
      final instances = await getRecurringInstances(task.recurrenceGroupId!);

      // Delete future instances
      final batch = _firestore.batch();
      for (final instance in instances) {
        if (instance.dueDate.isAfter(task.dueDate) ||
            instance.dueDate.isAtSameMomentAs(task.dueDate)) {
          final docRef = _firestore.collection('tasks').doc(instance.id);
          batch.delete(docRef);
        }
      }
      await batch.commit();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<TaskModel>> getRecurringInstances(String recurrenceGroupId) async {
    try {
      final snapshot = await _firestore
          .collection('tasks')
          .where('recurrenceGroupId', isEqualTo: recurrenceGroupId)
          .orderBy('dueDate')
          .get();

      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}
