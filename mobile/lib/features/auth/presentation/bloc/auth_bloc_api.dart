import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/api_auth_repository.dart';

// ============ Events ============
abstract class AuthEvent extends Equatable {
  const AuthEvent();
}

class RegisterEvent extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final String password;

  const RegisterEvent({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  @override
  List<Object> get props => [name, email, phone, password];
}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();

  @override
  List<Object> get props => [];
}

class CheckAuthEvent extends AuthEvent {
  const CheckAuthEvent();

  @override
  List<Object> get props => [];
}

class UpdateProfileEvent extends AuthEvent {
  final String? name;
  final String? phone;
  final String? profileImage;

  const UpdateProfileEvent({this.name, this.phone, this.profileImage});

  @override
  List<Object?> get props => [name, phone, profileImage];
}

class UpdateFcmTokenEvent extends AuthEvent {
  final String fcmToken;

  const UpdateFcmTokenEvent({required this.fcmToken});

  @override
  List<Object> get props => [fcmToken];
}

// ============ States ============
abstract class AuthState extends Equatable {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();

  @override
  List<Object> get props => [];
}

class AuthLoading extends AuthState {
  const AuthLoading();

  @override
  List<Object> get props => [];
}

class AuthSuccess extends AuthState {
  final UserModel user;
  final String message;

  const AuthSuccess({required this.user, required this.message});

  @override
  List<Object> get props => [user, message];
}

class AuthFailure extends AuthState {
  final String message;

  const AuthFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();

  @override
  List<Object> get props => [];
}

class ProfileUpdated extends AuthState {
  final String message;

  const ProfileUpdated({required this.message});

  @override
  List<Object> get props => [message];
}

// ============ Bloc ============
class AuthBlocApi extends Bloc<AuthEvent, AuthState> {
  final ApiAuthRepository authRepository;

  AuthBlocApi({required this.authRepository}) : super(const AuthInitial()) {
    on<RegisterEvent>(_onRegister);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthEvent>(_onCheckAuth);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<UpdateFcmTokenEvent>(_onUpdateFcmToken);
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final result = await authRepository.registerUser(
        event.name,
        event.email,
        event.phone,
        event.password,
      );

      if (result.success && result.user != null) {
        emit(AuthSuccess(
          user: result.user!,
          message: result.message,
        ));
      } else {
        emit(AuthFailure(message: result.message));
      }
    } catch (e) {
      emit(AuthFailure(message: 'حدث خطأ: ${e.toString()}'));
    }
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final result = await authRepository.loginUser(
        event.email,
        event.password,
      );

      if (result.success && result.user != null) {
        emit(AuthSuccess(
          user: result.user!,
          message: result.message,
        ));
      } else {
        emit(AuthFailure(message: result.message));
      }
    } catch (e) {
      emit(AuthFailure(message: 'حدث خطأ: ${e.toString()}'));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await authRepository.logout();
      emit(const AuthLoggedOut());
    } catch (e) {
      emit(AuthFailure(message: 'فشل تسجيل الخروج: ${e.toString()}'));
    }
  }

  Future<void> _onCheckAuth(CheckAuthEvent event, Emitter<AuthState> emit) async {
    try {
      final isLoggedIn = await authRepository.isLoggedIn();
      if (isLoggedIn) {
        final user = await authRepository.getCurrentUser();
        if (user != null) {
          emit(AuthSuccess(user: user, message: 'أنت مسجل دخول'));
        } else {
          emit(const AuthLoggedOut());
        }
      } else {
        emit(const AuthLoggedOut());
      }
    } catch (e) {
      emit(const AuthLoggedOut());
    }
  }

  Future<void> _onUpdateProfile(
      UpdateProfileEvent event, Emitter<AuthState> emit) async {
    try {
      final success = await authRepository.updateUserProfile(
        name: event.name,
        phone: event.phone,
        profileImage: event.profileImage,
      );

      if (success) {
        emit(const ProfileUpdated(message: 'تم تحديث الملف الشخصي بنجاح'));
        // Reload user data
        add(const CheckAuthEvent());
      } else {
        emit(const AuthFailure(message: 'فشل تحديث الملف الشخصي'));
      }
    } catch (e) {
      emit(AuthFailure(message: 'فشل تحديث الملف الشخصي: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateFcmToken(
      UpdateFcmTokenEvent event, Emitter<AuthState> emit) async {
    try {
      await authRepository.updateFcmToken(event.fcmToken);
    } catch (e) {
      // Silent fail for FCM token update
      // TODO: Add proper logging framework
    }
  }
}
