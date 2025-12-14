import 'package:dio/dio.dart';
import 'api_config.dart';
import '../services/token_storage_service.dart';

/// API Client with interceptors for authentication and error handling
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    dio.interceptors.add(_AuthInterceptor());
    dio.interceptors.add(_LoggingInterceptor());
    dio.interceptors.add(_ErrorInterceptor());
  }

  /// Get instance
  Dio get instance => dio;
}

/// Interceptor for adding authentication token
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Get token from secure storage
    final token = await TokenStorageService.getToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}

/// Interceptor for logging requests and responses
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('🌐 Request: ${options.method} ${options.path}');
    if (options.data != null) {
      print('📤 Data: ${options.data}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('✅ Response: ${response.statusCode} ${response.requestOptions.path}');
    print('📥 Data: ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('❌ Error: ${err.message}');
    print('🔴 Response: ${err.response?.data}');
    handler.next(err);
  }
}

/// Interceptor for handling errors
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Unauthorized - Clear token and redirect to login
      await TokenStorageService.clearAll();
      // You can add navigation logic here
    }

    handler.next(err);
  }
}

/// Extension for easy API error handling
extension DioExceptionExtension on DioException {
  String get errorMessage {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'حدث خطأ في الاتصال. تأكد من اتصالك بالإنترنت';
      case DioExceptionType.badResponse:
        final statusCode = response?.statusCode;
        final message = response?.data?['message'];

        if (statusCode == 400) {
          return message ?? 'البيانات المدخلة غير صحيحة';
        } else if (statusCode == 401) {
          return message ?? 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى';
        } else if (statusCode == 403) {
          return message ?? 'غير مصرح لك بهذه العملية';
        } else if (statusCode == 404) {
          return message ?? 'البيانات المطلوبة غير موجودة';
        } else if (statusCode == 500) {
          return 'حدث خطأ في الخادم. يرجى المحاولة لاحقاً';
        }
        return message ?? 'حدث خطأ غير متوقع';
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب';
      case DioExceptionType.unknown:
        if (message?.contains('SocketException') == true) {
          return 'لا يمكن الاتصال بالخادم. تأكد من اتصالك بالإنترنت';
        }
        return 'حدث خطأ غير متوقع';
      default:
        return 'حدث خطأ غير متوقع';
    }
  }
}
