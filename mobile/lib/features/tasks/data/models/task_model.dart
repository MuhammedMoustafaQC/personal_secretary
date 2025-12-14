import 'package:equatable/equatable.dart';
import 'task_completion_details.dart';
import 'task_assignment.dart';
import 'sub_task.dart';

/// Recurrence rule for tasks
class RecurrenceRule extends Equatable {
  final String type; // 'once', 'daily', 'weekly', 'monthly', 'yearly', 'custom'
  final List<int>? daysOfWeek; // [1-7] for custom weekly (Mon=1, Sun=7)
  final int? intervalDays; // for custom interval (every X days)

  const RecurrenceRule({
    required this.type,
    this.daysOfWeek,
    this.intervalDays,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'daysOfWeek': daysOfWeek,
      'intervalDays': intervalDays,
    };
  }

  factory RecurrenceRule.fromMap(Map<String, dynamic> map) {
    return RecurrenceRule(
      type: map['type'] as String? ?? 'once',
      daysOfWeek: map['daysOfWeek'] != null
          ? List<int>.from(map['daysOfWeek'] as List)
          : null,
      intervalDays: map['intervalDays'] as int?,
    );
  }

  @override
  List<Object?> get props => [type, daysOfWeek, intervalDays];
}

/// Task model
class TaskModel extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final DateTime dueDate; // Date part only
  final String? dueTime; // HH:mm format
  final String status; // 'open', 'done', 'overdue'
  final String? priority; // 'low', 'medium', 'high'
  final String? categoryId; // Category name or ID
  final RecurrenceRule recurrence;
  final bool isOverdue; // Calculated flag
  final DateTime createdAt;
  final DateTime updatedAt;

  // New fields for enhanced task management
  final String? recurrenceGroupId; // Groups recurring task instances
  final DateTime? recurrenceEndDate; // End date for recurring tasks
  final TaskCompletionDetails? completionDetails; // Completion information
  final TaskAssignment? assignment; // Assignment information
  final List<SubTask> subTasks; // Sub-tasks checklist

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.dueDate,
    this.dueTime,
    required this.status,
    this.priority,
    this.categoryId,
    required this.recurrence,
    this.isOverdue = false,
    required this.createdAt,
    required this.updatedAt,
    this.recurrenceGroupId,
    this.recurrenceEndDate,
    this.completionDetails,
    this.assignment,
    this.subTasks = const [],
  });

  /// Check if task is today
  bool get isToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isAtSameMomentAs(today);
  }

  /// Check if task is overdue
  bool get isOverdueNow {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today) && status != 'done';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'dueTime': dueTime,
      'status': status,
      'priority': priority,
      'categoryId': categoryId,
      'recurrence': recurrence.toMap(),
      'isOverdue': isOverdue,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'recurrenceGroupId': recurrenceGroupId,
      'recurrenceEndDate': recurrenceEndDate?.toIso8601String(),
      'completionDetails': completionDetails?.toMap(),
      'assignment': assignment?.toMap(),
      'subTasks': subTasks.map((st) => st.toMap()).toList(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'] as String)
          : DateTime.now(),
      dueTime: map['dueTime'] as String?,
      status: map['status'] as String? ?? 'open',
      priority: map['priority'] as String?,
      categoryId: map['categoryId'] as String?,
      recurrence: map['recurrence'] != null
          ? RecurrenceRule.fromMap(map['recurrence'] as Map<String, dynamic>)
          : const RecurrenceRule(type: 'once'),
      isOverdue: map['isOverdue'] as bool? ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
      recurrenceGroupId: map['recurrenceGroupId'] as String?,
      recurrenceEndDate: map['recurrenceEndDate'] != null
          ? DateTime.parse(map['recurrenceEndDate'] as String)
          : null,
      completionDetails: map['completionDetails'] != null
          ? TaskCompletionDetails.fromMap(
              map['completionDetails'] as Map<String, dynamic>)
          : null,
      assignment: map['assignment'] != null
          ? TaskAssignment.fromMap(map['assignment'] as Map<String, dynamic>)
          : null,
      subTasks: map['subTasks'] != null
          ? (map['subTasks'] as List)
              .map((st) => SubTask.fromMap(st as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  TaskModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    DateTime? dueDate,
    String? dueTime,
    String? status,
    String? priority,
    String? categoryId,
    RecurrenceRule? recurrence,
    bool? isOverdue,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? recurrenceGroupId,
    DateTime? recurrenceEndDate,
    TaskCompletionDetails? completionDetails,
    TaskAssignment? assignment,
    List<SubTask>? subTasks,
  }) {
    return TaskModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      categoryId: categoryId ?? this.categoryId,
      recurrence: recurrence ?? this.recurrence,
      isOverdue: isOverdue ?? this.isOverdue,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      recurrenceGroupId: recurrenceGroupId ?? this.recurrenceGroupId,
      recurrenceEndDate: recurrenceEndDate ?? this.recurrenceEndDate,
      completionDetails: completionDetails ?? this.completionDetails,
      assignment: assignment ?? this.assignment,
      subTasks: subTasks ?? this.subTasks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        dueDate,
        dueTime,
        status,
        priority,
        categoryId,
        recurrence,
        isOverdue,
        createdAt,
        updatedAt,
        recurrenceGroupId,
        recurrenceEndDate,
        completionDetails,
        assignment,
        subTasks,
      ];
}
