import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/prayer_model.dart';

/// Repository for managing prayer tracking.
abstract class PrayerRepository {
  Future<void> initializePrayerLogs(String userId, DateTime prayerStartDate);
  Future<List<PrayerModel>> getPrayerLogs(String userId, DateTime date);
  Future<void> updatePrayerPerformed(
    String userId,
    String prayerType,
    DateTime date,
  );
  Future<void> updatePrayerNotPerformed(
    String userId,
    String prayerType,
    DateTime date,
  );
}

/// Firebase implementation of PrayerRepository.
class FirebasePrayerRepository implements PrayerRepository {
  final FirebaseFirestore _firestore;
  final List<String> _prayerTypes = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  FirebasePrayerRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Calculate expected prayer count from start date to target date.
  int _calculateExpectedCount(DateTime startDate, DateTime targetDate) {
    // Both dates inclusive
    final difference = targetDate.difference(startDate).inDays + 1;
    return difference > 0 ? difference : 0;
  }

  @override
  Future<void> initializePrayerLogs(
      String userId, DateTime prayerStartDate) async {
    try {
      final today = DateTime.now();
      final todayDateOnly = DateTime(today.year, today.month, today.day);
      final startDateOnly =
          DateTime(prayerStartDate.year, prayerStartDate.month, prayerStartDate.day);

      for (final prayerType in _prayerTypes) {
        final expectedCount =
            _calculateExpectedCount(startDateOnly, todayDateOnly);

        final id = '${userId}_${todayDateOnly.toIso8601String().split('T')[0]}_$prayerType';

        final prayer = PrayerModel(
          id: id,
          userId: userId,
          prayerType: prayerType,
          performedCount: 0,
          expectedCount: expectedCount,
          date: todayDateOnly,
          lastUpdated: DateTime.now(),
        );

        await _firestore
            .collection('prayer_logs')
            .doc(id)
            .set(prayer.toMap());
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<PrayerModel>> getPrayerLogs(String userId, DateTime date) async {
    try {
      // Normalize date to start of day (00:00:00)
      final dateOnly = DateTime(date.year, date.month, date.day);
      final dateStr = dateOnly.toIso8601String().split('T')[0]; // "YYYY-MM-DD"

      // Query using date string for consistency
      // Note: This assumes 'date' field in Firestore is stored as ISO8601 string
      final querySnapshot = await _firestore
          .collection('prayer_logs')
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: dateStr)
          .where('date', isLessThan: '${dateStr}T23:59:59')
          .get();

      if (querySnapshot.docs.isEmpty) {
        // If no logs for this date, check if user has prayer start date
        // and initialize if necessary
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists && userDoc.data()?['prayerStartDate'] != null) {
          await initializePrayerLogs(
            userId,
            DateTime.parse(userDoc.data()?['prayerStartDate'] as String),
          );

          // Fetch again after initialization
          final retrySnapshot = await _firestore
              .collection('prayer_logs')
              .where('userId', isEqualTo: userId)
              .where('date', isGreaterThanOrEqualTo: dateStr)
              .where('date', isLessThan: '${dateStr}T23:59:59')
              .get();

          return retrySnapshot.docs
              .map((doc) => PrayerModel.fromMap(doc.data()))
              .toList();
        }
        return [];
      }

      return querySnapshot.docs
          .map((doc) => PrayerModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updatePrayerPerformed(
    String userId,
    String prayerType,
    DateTime date,
  ) async {
    try {
      final dateOnly = DateTime(date.year, date.month, date.day);
      final dateStr = dateOnly.toIso8601String().split('T')[0];
      final id = '${userId}_${dateStr}_$prayerType';

      final docSnapshot =
          await _firestore.collection('prayer_logs').doc(id).get();

      if (docSnapshot.exists) {
        final prayer = PrayerModel.fromMap(docSnapshot.data() as Map<String, dynamic>);
        final newPerformed = (prayer.performedCount + 1)
            .clamp(0, prayer.expectedCount);

        await _firestore.collection('prayer_logs').doc(id).update({
          'performedCount': newPerformed,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updatePrayerNotPerformed(
    String userId,
    String prayerType,
    DateTime date,
  ) async {
    // Do nothing; keep the current count
    // This is just for record-keeping if needed in the future
  }
}
