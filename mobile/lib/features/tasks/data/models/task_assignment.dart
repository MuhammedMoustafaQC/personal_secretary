import 'package:equatable/equatable.dart';

/// Task assignment status
enum TaskAssignmentStatus {
  pending, // Waiting for assignee response
  accepted, // Assignee accepted the task
  rejected, // Assignee rejected the task
  completed, // Task completed by assignee
  cancelled, // Task cancelled by assigner
}

/// Task assignment details
/// Stores information about task assignment between users
class TaskAssignment extends Equatable {
  final String assignedBy; // userId/phone of assigner
  final String assignedByName; // Name of assigner
  final String assignedTo; // userId/phone of assignee
  final String assignedToName; // Name of assignee
  final TaskAssignmentStatus status; // Current status
  final String? responseReason; // Optional reason for rejection
  final DateTime assignedAt; // When task was assigned
  final DateTime? respondedAt; // When assignee responded
  final DateTime? completedAt; // When task was completed
  final bool deletedByAssigner; // True if assigner deleted the task

  const TaskAssignment({
    required this.assignedBy,
    required this.assignedByName,
    required this.assignedTo,
    required this.assignedToName,
    required this.status,
    this.responseReason,
    required this.assignedAt,
    this.respondedAt,
    this.completedAt,
    this.deletedByAssigner = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'assignedBy': assignedBy,
      'assignedByName': assignedByName,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'status': status.name,
      'responseReason': responseReason,
      'assignedAt': assignedAt.toIso8601String(),
      'respondedAt': respondedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'deletedByAssigner': deletedByAssigner,
    };
  }

  factory TaskAssignment.fromMap(Map<String, dynamic> map) {
    return TaskAssignment(
      assignedBy: map['assignedBy'] as String? ?? '',
      assignedByName: map['assignedByName'] as String? ?? '',
      assignedTo: map['assignedTo'] as String? ?? '',
      assignedToName: map['assignedToName'] as String? ?? '',
      status: _parseStatus(map['status'] as String?),
      responseReason: map['responseReason'] as String?,
      assignedAt: map['assignedAt'] != null
          ? DateTime.parse(map['assignedAt'] as String)
          : DateTime.now(),
      respondedAt: map['respondedAt'] != null
          ? DateTime.parse(map['respondedAt'] as String)
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      deletedByAssigner: map['deletedByAssigner'] as bool? ?? false,
    );
  }

  static TaskAssignmentStatus _parseStatus(String? status) {
    switch (status) {
      case 'pending':
        return TaskAssignmentStatus.pending;
      case 'accepted':
        return TaskAssignmentStatus.accepted;
      case 'rejected':
        return TaskAssignmentStatus.rejected;
      case 'completed':
        return TaskAssignmentStatus.completed;
      case 'cancelled':
        return TaskAssignmentStatus.cancelled;
      default:
        return TaskAssignmentStatus.pending;
    }
  }

  TaskAssignment copyWith({
    String? assignedBy,
    String? assignedByName,
    String? assignedTo,
    String? assignedToName,
    TaskAssignmentStatus? status,
    String? responseReason,
    DateTime? assignedAt,
    DateTime? respondedAt,
    DateTime? completedAt,
    bool? deletedByAssigner,
  }) {
    return TaskAssignment(
      assignedBy: assignedBy ?? this.assignedBy,
      assignedByName: assignedByName ?? this.assignedByName,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      status: status ?? this.status,
      responseReason: responseReason ?? this.responseReason,
      assignedAt: assignedAt ?? this.assignedAt,
      respondedAt: respondedAt ?? this.respondedAt,
      completedAt: completedAt ?? this.completedAt,
      deletedByAssigner: deletedByAssigner ?? this.deletedByAssigner,
    );
  }

  /// Check if assignee can edit core task fields
  bool get assigneeCanEdit => false; // Assignee can never edit core fields

  /// Check if assignee can add sub-tasks
  bool get assigneeCanAddSubTasks =>
      status == TaskAssignmentStatus.accepted ||
      status == TaskAssignmentStatus.completed;

  /// Check if task is assigned
  bool get isAssigned => true;

  /// Check if waiting for response
  bool get isPending => status == TaskAssignmentStatus.pending;

  /// Check if accepted
  bool get isAccepted =>
      status == TaskAssignmentStatus.accepted ||
      status == TaskAssignmentStatus.completed;

  @override
  List<Object?> get props => [
        assignedBy,
        assignedByName,
        assignedTo,
        assignedToName,
        status,
        responseReason,
        assignedAt,
        respondedAt,
        completedAt,
        deletedByAssigner,
      ];
}
