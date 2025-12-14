/// Application route names.
///
/// Centralizes route names for type-safe navigation.
class AppRoutes {
  AppRoutes._(); // Private constructor

  // Auth routes
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';

  // Main routes
  static const String home = '/';
  static const String settings = '/settings';

  // Task routes
  static const String tasks = '/tasks';
  static const String addTask = '/tasks/add';
  static const String editTask = '/tasks/edit';
  static const String taskCategories = '/tasks/categories';

  // Prayer routes
  static const String prayer = '/prayer';
  static const String prayerSettings = '/prayer/settings';

  // Finance routes
  static const String finance = '/finance';
  static const String financeOverview = '/finance/overview';
  static const String addTransaction = '/finance/transaction/add';
  static const String editTransaction = '/finance/transaction/edit';
  static const String accounts = '/finance/accounts';
  static const String addAccount = '/finance/account/add';
  static const String editAccount = '/finance/account/edit';
  static const String accountDetails = '/finance/account/details';

  // Investment routes
  static const String investment = '/investment';
  static const String addAsset = '/investment/asset/add';
  static const String editAsset = '/investment/asset/edit';
}
