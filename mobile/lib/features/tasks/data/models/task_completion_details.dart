import 'package:equatable/equatable.dart';

/// Task completion details
/// Stores information about when and how a task was completed
class TaskCompletionDetails extends Equatable {
  final DateTime completedAt;
  final String? imageUrl; // Optional image attachment
  final String? contactName; // Optional contact name
  final String? contactPhone; // Optional contact phone
  final String? notes; // Optional completion notes
  final String completedBy; // userId who completed the task

  const TaskCompletionDetails({
    required this.completedAt,
    this.imageUrl,
    this.contactName,
    this.contactPhone,
    this.notes,
    required this.completedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'completedAt': completedAt.toIso8601String(),
      'imageUrl': imageUrl,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'notes': notes,
      'completedBy': completedBy,
    };
  }

  factory TaskCompletionDetails.fromMap(Map<String, dynamic> map) {
    return TaskCompletionDetails(
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : DateTime.now(),
      imageUrl: map['imageUrl'] as String?,
      contactName: map['contactName'] as String?,
      contactPhone: map['contactPhone'] as String?,
      notes: map['notes'] as String?,
      completedBy: map['completedBy'] as String? ?? '',
    );
  }

  TaskCompletionDetails copyWith({
    DateTime? completedAt,
    String? imageUrl,
    String? contactName,
    String? contactPhone,
    String? notes,
    String? completedBy,
  }) {
    return TaskCompletionDetails(
      completedAt: completedAt ?? this.completedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      notes: notes ?? this.notes,
      completedBy: completedBy ?? this.completedBy,
    );
  }

  @override
  List<Object?> get props => [
        completedAt,
        imageUrl,
        contactName,
        contactPhone,
        notes,
        completedBy,
      ];
}
