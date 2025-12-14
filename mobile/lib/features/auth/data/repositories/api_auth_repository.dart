import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_config.dart';
import '../../../../core/services/token_storage_service.dart';

/// Result of authentication operations
class AuthResult {
  final bool success;
  final String message;
  final UserModel? user;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

/// API-based implementation of AuthRepository
class ApiAuthRepository {
  final Dio _dio;

  ApiAuthRepository({Dio? dio}) : _dio = dio ?? ApiClient().instance;

  /// Register new user
  Future<AuthResult> registerUser(String name, String email, String phone, String password) async {
    try {
      final response = await _dio.post(
        ApiConfig.register,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        final token = data['token'] as String;
        final userMap = data['user'] as Map<String, dynamic>;

        // Save token
        await TokenStorageService.saveToken(token);

        // Save user info
        await TokenStorageService.saveUserInfo(
          userId: userMap['id'],
          name: userMap['name'],
          email: userMap['email'],
          phone: userMap['phone'],
        );

        // Create user model
        final user = UserModel(
          id: userMap['id'],
          phone: userMap['phone'],
          role: 'user',
          language: 'ar',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        return AuthResult(
          success: true,
          message: data['message'] ?? 'تم إنشاء الحساب بنجاح',
          user: user,
        );
      }

      return const AuthResult(
        success: false,
        message: 'فشل التسجيل',
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        message: e.errorMessage,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'حدث خطأ: ${e.toString()}',
      );
    }
  }

  /// Login user
  Future<AuthResult> loginUser(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiConfig.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['token'] as String;
        final userMap = data['user'] as Map<String, dynamic>;

        // Save token
        await TokenStorageService.saveToken(token);

        // Save user info
        await TokenStorageService.saveUserInfo(
          userId: userMap['id'],
          name: userMap['name'],
          email: userMap['email'],
          phone: userMap['phone'],
        );

        // Create user model
        final user = UserModel(
          id: userMap['id'],
          phone: userMap['phone'],
          role: 'user',
          language: 'ar',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        return AuthResult(
          success: true,
          message: data['message'] ?? 'تم تسجيل الدخول بنجاح',
          user: user,
        );
      }

      return const AuthResult(
        success: false,
        message: 'فشل تسجيل الدخول',
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        message: e.errorMessage,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'حدث خطأ: ${e.toString()}',
      );
    }
  }

  /// Logout user
  Future<void> logout() async {
    await TokenStorageService.clearAll();
  }

  /// Get current user
  Future<UserModel?> getCurrentUser() async {
    try {
      final userId = await TokenStorageService.getUserId();
      if (userId == null) return null;

      final response = await _dio.get(ApiConfig.profile);

      if (response.statusCode == 200) {
        final userMap = response.data['user'] as Map<String, dynamic>;
        return UserModel(
          id: userMap['id'],
          phone: userMap['phone'],
          role: 'user',
          language: 'ar',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Update user profile
  Future<bool> updateUserProfile({
    String? name,
    String? phone,
    String? profileImage,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (phone != null) data['phone'] = phone;
      if (profileImage != null) data['profileImage'] = profileImage;

      final response = await _dio.put(
        ApiConfig.updateProfile,
        data: data,
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Update FCM token
  Future<bool> updateFcmToken(String fcmToken) async {
    try {
      final response = await _dio.put(
        ApiConfig.updateFcmToken,
        data: {'fcmToken': fcmToken},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await TokenStorageService.isLoggedIn();
  }
}
