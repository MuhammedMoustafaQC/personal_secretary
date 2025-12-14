import 'package:equatable/equatable.dart';

/// Report type
enum ReportType {
  spam, // Spam/unwanted friend requests or task assignments
  abuse, // Abusive behavior
  other, // Other reasons
}

/// Report model
/// Tracks user reports for spam/abuse protection
class ReportModel extends Equatable {
  final String id; // Report ID
  final String reportedBy; // User who made the report
  final String reportedUser; // User being reported
  final ReportType type; // Type of report
  final String? reason; // Optional reason/description
  final String? context; // Context (e.g., 'friend_request', 'task_assignment')
  final DateTime reportedAt; // When the report was made
  final bool reviewed; // Whether report has been reviewed
  final DateTime createdAt;

  const ReportModel({
    required this.id,
    required this.reportedBy,
    required this.reportedUser,
    required this.type,
    this.reason,
    this.context,
    required this.reportedAt,
    this.reviewed = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reportedBy': reportedBy,
      'reportedUser': reportedUser,
      'type': type.name,
      'reason': reason,
      'context': context,
      'reportedAt': reportedAt.toIso8601String(),
      'reviewed': reviewed,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] as String? ?? '',
      reportedBy: map['reportedBy'] as String? ?? '',
      reportedUser: map['reportedUser'] as String? ?? '',
      type: _parseType(map['type'] as String?),
      reason: map['reason'] as String?,
      context: map['context'] as String?,
      reportedAt: map['reportedAt'] != null
          ? DateTime.parse(map['reportedAt'] as String)
          : DateTime.now(),
      reviewed: map['reviewed'] as bool? ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  static ReportType _parseType(String? type) {
    switch (type) {
      case 'spam':
        return ReportType.spam;
      case 'abuse':
        return ReportType.abuse;
      case 'other':
        return ReportType.other;
      default:
        return ReportType.spam;
    }
  }

  ReportModel copyWith({
    String? id,
    String? reportedBy,
    String? reportedUser,
    ReportType? type,
    String? reason,
    String? context,
    DateTime? reportedAt,
    bool? reviewed,
    DateTime? createdAt,
  }) {
    return ReportModel(
      id: id ?? this.id,
      reportedBy: reportedBy ?? this.reportedBy,
      reportedUser: reportedUser ?? this.reportedUser,
      type: type ?? this.type,
      reason: reason ?? this.reason,
      context: context ?? this.context,
      reportedAt: reportedAt ?? this.reportedAt,
      reviewed: reviewed ?? this.reviewed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        reportedBy,
        reportedUser,
        type,
        reason,
        context,
        reportedAt,
        reviewed,
        createdAt,
      ];
}

/// User ban model
/// Tracks temporary bans for spam violations
class UserBanModel extends Equatable {
  final String id; // Ban ID
  final String userId; // Banned user ID
  final DateTime bannedAt; // When the ban started
  final DateTime bannedUntil; // When the ban expires
  final String reason; // Reason for ban
  final int reportCount; // Number of reports that triggered ban
  final bool active; // Whether ban is currently active

  const UserBanModel({
    required this.id,
    required this.userId,
    required this.bannedAt,
    required this.bannedUntil,
    required this.reason,
    required this.reportCount,
    this.active = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'bannedAt': bannedAt.toIso8601String(),
      'bannedUntil': bannedUntil.toIso8601String(),
      'reason': reason,
      'reportCount': reportCount,
      'active': active,
    };
  }

  factory UserBanModel.fromMap(Map<String, dynamic> map) {
    return UserBanModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      bannedAt: map['bannedAt'] != null
          ? DateTime.parse(map['bannedAt'] as String)
          : DateTime.now(),
      bannedUntil: map['bannedUntil'] != null
          ? DateTime.parse(map['bannedUntil'] as String)
          : DateTime.now().add(const Duration(days: 7)),
      reason: map['reason'] as String? ?? '',
      reportCount: map['reportCount'] as int? ?? 0,
      active: map['active'] as bool? ?? true,
    );
  }

  UserBanModel copyWith({
    String? id,
    String? userId,
    DateTime? bannedAt,
    DateTime? bannedUntil,
    String? reason,
    int? reportCount,
    bool? active,
  }) {
    return UserBanModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bannedAt: bannedAt ?? this.bannedAt,
      bannedUntil: bannedUntil ?? this.bannedUntil,
      reason: reason ?? this.reason,
      reportCount: reportCount ?? this.reportCount,
      active: active ?? this.active,
    );
  }

  /// Check if ban is still active
  bool get isActive {
    return active && DateTime.now().isBefore(bannedUntil);
  }

  /// Get remaining ban duration
  Duration get remainingDuration {
    if (!isActive) return Duration.zero;
    return bannedUntil.difference(DateTime.now());
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        bannedAt,
        bannedUntil,
        reason,
        reportCount,
        active,
      ];
}
