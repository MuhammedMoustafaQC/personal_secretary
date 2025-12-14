/// Application-wide string constants.
///
/// Centralizes magic strings to avoid typos and improve maintainability.
class AppStrings {
  AppStrings._(); // Private constructor

  // Status values
  static const String statusOpen = 'open';
  static const String statusDone = 'done';
  static const String statusOverdue = 'overdue';
  static const String statusClosed = 'closed';

  // User roles
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';

  // Languages
  static const String languageArabic = 'ar';
  static const String languageEnglish = 'en';

  // Transaction types
  static const String transactionPayment = 'payment';
  static const String transactionCollection = 'collection';
  static const String transactionService = 'service';
  static const String transactionIncome = 'income'; // Legacy
  static const String transactionExpense = 'expense'; // Legacy
  static const String transactionTransfer = 'transfer'; // Legacy

  // Account types
  static const String accountTypeRevenue = 'revenue';
  static const String accountTypeExpense = 'expense';
  static const String accountTypeOrganization = 'organization';
  static const String accountTypePerson = 'person';

  // Prayer types
  static const String prayerFajr = 'fajr';
  static const String prayerDhuhr = 'dhuhr';
  static const String prayerAsr = 'asr';
  static const String prayerMaghrib = 'maghrib';
  static const String prayerIsha = 'isha';
  static const String prayerSunnah = 'sunnah';
  static const String prayerQiyam = 'qiyam';
  static const String prayerDuha = 'duha';
  static const String prayerWitr = 'witr';
  static const String prayerFasting = 'fasting';
  static const String prayerQuran = 'quran';

  // Task recurrence
  static const String recurrenceDaily = 'daily';
  static const String recurrenceWeekly = 'weekly';
  static const String recurrenceMonthly = 'monthly';
  static const String recurrenceYearly = 'yearly';
  static const String recurrenceNone = 'none';

  // Priority levels
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityUrgent = 'urgent';

  // Collection names (Firestore)
  static const String collectionUsers = 'users';
  static const String collectionTasks = 'tasks';
  static const String collectionTransactions = 'transactions';
  static const String collectionAccounts = 'accounts';
  static const String collectionPrayerLogs = 'prayer_logs';
  static const String collectionInvestmentAssets = 'investment_assets';
  static const String collectionCategories = 'categories';

  // SharedPreferences keys
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyLanguage = 'language';
  static const String keyThemeMode = 'theme_mode';
  static const String keyPrayerStartDate = 'prayer_start_date';
  static const String keyIsLoggedIn = 'is_logged_in';

  // Default values
  static const String defaultCurrency = 'EGP';
  static const String defaultLanguage = languageArabic;
  static const String defaultRole = roleUser;

  // Validation messages (English)
  static const String errorEmptyField = 'This field cannot be empty';
  static const String errorInvalidEmail = 'Invalid email address';
  static const String errorInvalidPhone = 'Invalid phone number';
  static const String errorPasswordTooShort = 'Password must be at least 6 characters';
  static const String errorPasswordMismatch = 'Passwords do not match';
  static const String errorInvalidAmount = 'Invalid amount';
  static const String errorAmountMustBePositive = 'Amount must be greater than 0';

  // Success messages
  static const String successSaved = 'Saved successfully';
  static const String successDeleted = 'Deleted successfully';
  static const String successUpdated = 'Updated successfully';
  static const String successCreated = 'Created successfully';

  // Error messages
  static const String errorGeneric = 'An error occurred';
  static const String errorNetwork = 'Network error. Please check your connection';
  static const String errorUnauthorized = 'Unauthorized access';
  static const String errorNotFound = 'Not found';
  static const String errorPermissionDenied = 'Permission denied';

  // Date formats
  static const String dateFormatYMD = 'yyyy-MM-dd';
  static const String dateFormatDMY = 'dd/MM/yyyy';
  static const String dateFormatFull = 'dd MMMM yyyy';
  static const String dateFormatTime = 'HH:mm';
  static const String dateFormatDateTime = 'dd/MM/yyyy HH:mm';
}
