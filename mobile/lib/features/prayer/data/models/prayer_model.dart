import 'package:equatable/equatable.dart';

/// Model representing prayer tracking data.
class PrayerModel extends Equatable {
  final String id; // Unique ID (userId_date_prayerType)
  final String userId;
  final String prayerType; // 'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'
  final int performedCount; // Count of prayers performed
  final int expectedCount; // Expected count based on start date
  final DateTime date; // Date for this prayer log
  final DateTime lastUpdated;

  const PrayerModel({
    required this.id,
    required this.userId,
    required this.prayerType,
    required this.performedCount,
    required this.expectedCount,
    required this.date,
    required this.lastUpdated,
  });

  /// Calculate remaining prayers (expected - performed, min 0).
  int get remaining => expectedCount - performedCount;

  /// Check if prayer is completed (performed >= expected).
  bool get isCompleted => performedCount >= expectedCount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'prayerType': prayerType,
      'performedCount': performedCount,
      'expectedCount': expectedCount,
      'date': date.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory PrayerModel.fromMap(Map<String, dynamic> map) {
    return PrayerModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      prayerType: map['prayerType'] as String? ?? '',
      performedCount: map['performedCount'] as int? ?? 0,
      expectedCount: map['expectedCount'] as int? ?? 0,
      date: map['date'] != null
          ? DateTime.parse(map['date'] as String)
          : DateTime.now(),
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.parse(map['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  PrayerModel copyWith({
    String? id,
    String? userId,
    String? prayerType,
    int? performedCount,
    int? expectedCount,
    DateTime? date,
    DateTime? lastUpdated,
  }) {
    return PrayerModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      prayerType: prayerType ?? this.prayerType,
      performedCount: performedCount ?? this.performedCount,
      expectedCount: expectedCount ?? this.expectedCount,
      date: date ?? this.date,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        prayerType,
        performedCount,
        expectedCount,
        date,
        lastUpdated,
      ];
}

/// Prayer types enum.
enum PrayerType {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

extension PrayerTypeExtension on PrayerType {
  String get value {
    switch (this) {
      case PrayerType.fajr:
        return 'Fajr';
      case PrayerType.dhuhr:
        return 'Dhuhr';
      case PrayerType.asr:
        return 'Asr';
      case PrayerType.maghrib:
        return 'Maghrib';
      case PrayerType.isha:
        return 'Isha';
    }
  }

  String get arabicName {
    switch (this) {
      case PrayerType.fajr:
        return 'الفجر';
      case PrayerType.dhuhr:
        return 'الظهر';
      case PrayerType.asr:
        return 'العصر';
      case PrayerType.maghrib:
        return 'المغرب';
      case PrayerType.isha:
        return 'العشاء';
    }
  }
}
