import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for managing application settings (local + Firebase).
class SettingsRepository {
  final SharedPreferences _prefs;
  final FirebaseFirestore _firestore;

  SettingsRepository({
    required SharedPreferences prefs,
    FirebaseFirestore? firestore,
  })  : _prefs = prefs,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Save language preference locally and in Firebase.
  Future<void> saveLanguage(String userId, String languageCode) async {
    // Save locally
    await _prefs.setString('language', languageCode);

    // Save to Firebase
    try {
      await _firestore.collection('users').doc(userId).update({
        'language': languageCode,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Fail silently; local save is sufficient
    }
  }

  /// Get language preference (default: 'ar').
  String getLanguage() {
    return _prefs.getString('language') ?? 'ar';
  }

  /// Save theme preference locally.
  Future<void> saveThemeMode(bool isDark) async {
    await _prefs.setBool('theme_mode', isDark);
  }

  /// Get theme preference (default: false = light).
  bool getThemeMode() {
    return _prefs.getBool('theme_mode') ?? false;
  }

  /// Sections visibility (Tasks, Prayer, Finance, Investment)
  Map<String, bool> getSectionsVisibility() {
    return {
      'tasks': _prefs.getBool('show_tasks') ?? true,
      'prayer': _prefs.getBool('show_prayer') ?? true,
      'finance': _prefs.getBool('show_finance') ?? true,
      'investment': _prefs.getBool('show_investment') ?? true,
    };
  }

  Future<void> saveSectionVisibility(String sectionKey, bool isVisible) async {
    switch (sectionKey) {
      case 'tasks':
        await _prefs.setBool('show_tasks', isVisible);
        break;
      case 'prayer':
        await _prefs.setBool('show_prayer', isVisible);
        break;
      case 'finance':
        await _prefs.setBool('show_finance', isVisible);
        break;
      case 'investment':
        await _prefs.setBool('show_investment', isVisible);
        break;
      default:
        await _prefs.setBool('show_$sectionKey', isVisible);
    }
  }

  /// Get or create task categories for a user.
  Future<List<String>> getTaskCategories(String userId) async {
    try {
      final userDoc =
          await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists && userDoc.data()?['taskCategories'] != null) {
        return List<String>.from(userDoc.data()?['taskCategories'] ?? []);
      }
    } catch (e) {
      // Return default
    }
    return ['Work', 'Personal', 'Health', 'Finance'];
  }

  /// Add or update task categories.
  Future<void> saveTaskCategories(
      String userId, List<String> categories) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'taskCategories': categories,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Fail silently
    }
  }

  /// Clear all local settings.
  Future<void> clearLocalSettings() async {
    await _prefs.clear();
  }
}
