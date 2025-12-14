import 'package:dio/dio.dart';
import '../models/task_model.dart';
import '../models/task_completion_details.dart';
import '../models/task_assignment.dart';
import '../models/sub_task.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_config.dart';

/// API-based implementation of TaskRepository
class ApiTaskRepository {
  final Dio _dio;

  ApiTaskRepository({Dio? dio}) : _dio = dio ?? ApiClient().instance;

  /// Create a new task
  Future<TaskModel?> createTask(TaskModel task) async {
    try {
      final response = await _dio.post(
        ApiConfig.createTask,
        data: _taskToApiFormat(task),
      );

      if (response.statusCode == 201) {
        return _taskFromApiFormat(response.data['task']);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Get task by ID
  Future<TaskModel?> getTask(String taskId) async {
    try {
      final response = await _dio.get(ApiConfig.getTaskById(taskId));

      if (response.statusCode == 200) {
        return _taskFromApiFormat(response.data['task']);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Get user's tasks (with optional date filter)
  Future<List<TaskModel>> getUserTasks(String userId, {DateTime? date}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (date != null) {
        queryParams['date'] = date.toIso8601String();
      }

      final response = await _dio.get(
        ApiConfig.getTasks,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final tasks = (response.data['tasks'] as List)
            .map((task) => _taskFromApiFormat(task))
            .toList();
        return tasks;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Get today's tasks
  Future<List<TaskModel>> getTodayTasks(String userId) async {
    try {
      final response = await _dio.get(ApiConfig.getTodayTasks);

      if (response.statusCode == 200) {
        final tasks = (response.data['tasks'] as List)
            .map((task) => _taskFromApiFormat(task))
            .toList();
        return tasks;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Get overdue tasks
  Future<List<TaskModel>> getOverdueTasks(String userId) async {
    try {
      final response = await _dio.get(ApiConfig.getOverdueTasks);

      if (response.statusCode == 200) {
        final tasks = (response.data['tasks'] as List)
            .map((task) => _taskFromApiFormat(task))
            .toList();
        return tasks;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Update task
  Future<TaskModel?> updateTask(TaskModel task) async {
    try {
      final response = await _dio.put(
        ApiConfig.updateTask(task.id),
        data: _taskToApiFormat(task),
      );

      if (response.statusCode == 200) {
        return _taskFromApiFormat(response.data['task']);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete task
  Future<bool> deleteTask(String taskId) async {
    try {
      final response = await _dio.delete(ApiConfig.deleteTask(taskId));
      return response.statusCode == 200;
    } catch (e) {
      rethrow;
    }
  }

  /// Complete task with details
  Future<TaskModel?> completeTask(
    String taskId, {
    String? imageUrl,
    String? contactName,
    String? contactPhone,
    String? notes,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (imageUrl != null) data['completionImageUrl'] = imageUrl;
      if (contactName != null) data['completionContactName'] = contactName;
      if (contactPhone != null) data['completionContactPhone'] = contactPhone;
      if (notes != null) data['completionNotes'] = notes;

      final response = await _dio.post(
        ApiConfig.completeTask(taskId),
        data: data,
      );

      if (response.statusCode == 200) {
        return _taskFromApiFormat(response.data['task']);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Add subtask
  Future<TaskModel?> addSubTask(String taskId, String title) async {
    try {
      final response = await _dio.post(
        ApiConfig.addSubTask(taskId),
        data: {'title': title},
      );

      if (response.statusCode == 201) {
        return _taskFromApiFormat(response.data['task']);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle subtask completion
  Future<TaskModel?> toggleSubTask(String taskId, String subTaskId) async {
    try {
      final response = await _dio.patch(
        ApiConfig.toggleSubTask(taskId, subTaskId),
      );

      if (response.statusCode == 200) {
        return _taskFromApiFormat(response.data['task']);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Search tasks
  Future<List<TaskModel>> searchTasks(String query) async {
    try {
      final response = await _dio.get(
        ApiConfig.getTasks,
        queryParameters: {'search': query},
      );

      if (response.statusCode == 200) {
        final tasks = (response.data['tasks'] as List)
            .map((task) => _taskFromApiFormat(task))
            .toList();
        return tasks;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Get tasks by category
  Future<List<TaskModel>> getTasksByCategory(String category) async {
    try {
      final response = await _dio.get(
        ApiConfig.getTasks,
        queryParameters: {'category': category},
      );

      if (response.statusCode == 200) {
        final tasks = (response.data['tasks'] as List)
            .map((task) => _taskFromApiFormat(task))
            .toList();
        return tasks;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Get tasks by priority
  Future<List<TaskModel>> getTasksByPriority(String priority) async {
    try {
      final response = await _dio.get(
        ApiConfig.getTasks,
        queryParameters: {'priority': priority},
      );

      if (response.statusCode == 200) {
        final tasks = (response.data['tasks'] as List)
            .map((task) => _taskFromApiFormat(task))
            .toList();
        return tasks;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Convert TaskModel to API format
  Map<String, dynamic> _taskToApiFormat(TaskModel task) {
    return {
      'title': task.title,
      'description': task.description,
      'dueDate': task.dueDate.toIso8601String(),
      'dueTime': task.dueTime,
      'category': task.categoryId ?? 'other',
      'priority': task.priority ?? 'medium',
      'reminderEnabled': task.recurrence.type != 'once',
      'isRecurring': task.recurrence.type != 'once',
      'recurrencePattern': _mapRecurrenceType(task.recurrence.type),
      if (task.recurrenceEndDate != null)
        'recurrenceEndDate': task.recurrenceEndDate!.toIso8601String(),
    };
  }

  /// Convert API format to TaskModel
  TaskModel _taskFromApiFormat(Map<String, dynamic> json) {
    return TaskModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      dueDate: DateTime.parse(json['dueDate']),
      dueTime: json['dueTime'],
      status: json['isCompleted'] == true ? 'done' : 'open',
      priority: json['priority'],
      categoryId: json['category'],
      recurrence: RecurrenceRule(
        type: _mapRecurrencePattern(json['recurrencePattern']),
      ),
      isOverdue: json['isOverdue'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      recurrenceGroupId: json['recurrenceGroupId'],
      recurrenceEndDate: json['recurrenceEndDate'] != null
          ? DateTime.parse(json['recurrenceEndDate'])
          : null,
      completionDetails: json['completionImageUrl'] != null ||
              json['completionContactName'] != null
          ? TaskCompletionDetails(
              completedAt: json['completedAt'] != null
                  ? DateTime.parse(json['completedAt'])
                  : DateTime.now(),
              imageUrl: json['completionImageUrl'],
              contactName: json['completionContactName'],
              contactPhone: json['completionContactPhone'],
              notes: json['completionNotes'],
              completedBy: json['userId'] ?? '',
            )
          : null,
      assignment: json['assignedTo'] != null
          ? TaskAssignment(
              assignedBy: json['assignedBy'] ?? '',
              assignedByName: '', // Backend doesn't populate this yet
              assignedTo: json['assignedTo'] ?? '',
              assignedToName: '', // Backend doesn't populate this yet
              assignedAt: DateTime.now(),
              status: _mapAssignmentStatus(json['assignmentStatus']),
            )
          : null,
      subTasks: json['subTasks'] != null
          ? (json['subTasks'] as List)
              .map((st) => SubTask(
                    id: st['_id'] ?? '',
                    title: st['title'] ?? '',
                    isDone: st['isCompleted'] ?? false,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ))
              .toList()
          : [],
    );
  }

  /// Map recurrence type to API pattern
  String? _mapRecurrenceType(String type) {
    switch (type) {
      case 'daily':
        return 'daily';
      case 'weekly':
        return 'weekly';
      case 'monthly':
        return 'monthly';
      case 'yearly':
        return 'yearly';
      default:
        return null;
    }
  }

  /// Map API recurrence pattern to local type
  String _mapRecurrencePattern(String? pattern) {
    switch (pattern) {
      case 'daily':
        return 'daily';
      case 'weekly':
        return 'weekly';
      case 'monthly':
        return 'monthly';
      case 'yearly':
        return 'yearly';
      default:
        return 'once';
    }
  }

  /// Map API assignment status to local status
  TaskAssignmentStatus _mapAssignmentStatus(String? status) {
    switch (status) {
      case 'pending':
        return TaskAssignmentStatus.pending;
      case 'accepted':
        return TaskAssignmentStatus.accepted;
      case 'rejected':
        return TaskAssignmentStatus.rejected;
      default:
        return TaskAssignmentStatus.pending;
    }
  }
}
