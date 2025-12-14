/// API Configuration
class ApiConfig {
  // Base URLs
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android Emulator
  // static const String baseUrl = 'http://localhost:5000/api'; // iOS Simulator
  // static const String baseUrl = 'https://your-production-api.com/api'; // Production

  // API Endpoints
  static const String auth = '/auth';
  static const String tasks = '/tasks';
  static const String friends = '/friends';

  // Auth Endpoints
  static const String register = '$auth/register';
  static const String login = '$auth/login';
  static const String profile = '$auth/profile';
  static const String updateProfile = '$auth/profile';
  static const String updateFcmToken = '$auth/fcm-token';

  // Task Endpoints
  static const String createTask = tasks;
  static const String getTasks = tasks;
  static const String getTodayTasks = '$tasks/today';
  static const String getOverdueTasks = '$tasks/overdue';
  static String getTaskById(String id) => '$tasks/$id';
  static String updateTask(String id) => '$tasks/$id';
  static String deleteTask(String id) => '$tasks/$id';
  static String completeTask(String id) => '$tasks/$id/complete';
  static String addSubTask(String id) => '$tasks/$id/subtasks';
  static String toggleSubTask(String taskId, String subTaskId) =>
      '$tasks/$taskId/subtasks/$subTaskId/toggle';

  // Friend Endpoints
  static const String sendFriendRequest = '$friends/request';
  static const String getFriendRequests = '$friends/requests';
  static String respondToFriendRequest(String id) => '$friends/requests/$id/respond';
  static const String getFriends = friends;
  static String removeFriend(String id) => '$friends/$id';
  static const String searchUsers = '$friends/search';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
