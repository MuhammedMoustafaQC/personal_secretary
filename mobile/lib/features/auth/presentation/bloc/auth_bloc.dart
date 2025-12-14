import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

// ============ Events ============
abstract class AuthEvent extends Equatable {
  const AuthEvent();
}

class RegisterEvent extends AuthEvent {
  final String phone;
  final String password;

  const RegisterEvent({required this.phone, required this.password});

  @override
  List<Object> get props => [phone, password];
}

class LoginEvent extends AuthEvent {
  final String phone;
  final String password;

  const LoginEvent({required this.phone, required this.password});

  @override
  List<Object> get props => [phone, password];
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

class UpdateLanguageEvent extends AuthEvent {
  final String userId;
  final String language;

  const UpdateLanguageEvent({required this.userId, required this.language});

  @override
  List<Object> get props => [userId, language];
}

class UpdatePrayerStartDateEvent extends AuthEvent {
  final String userId;
  final DateTime date;

  const UpdatePrayerStartDateEvent({required this.userId, required this.date});

  @override
  List<Object> get props => [userId, date];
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

// ============ Bloc ============
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(const AuthInitial()) {
    on<RegisterEvent>(_onRegister);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthEvent>(_onCheckAuth);
    on<UpdateLanguageEvent>(_onUpdateLanguage);
    on<UpdatePrayerStartDateEvent>(_onUpdatePrayerStartDate);
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final result = await authRepository.registerUser(event.phone, event.password);
      if (result.success && result.user != null) {
        emit(AuthSuccess(user: result.user!, message: result.message ?? 'تم التسجيل بنجاح'));
      } else {
        emit(AuthFailure(message: result.message ?? 'فشل التسجيل'));
      }
    } catch (e) {
      emit(AuthFailure(message: 'حدث خطأ: ${e.toString()}'));
    }
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final result = await authRepository.loginUser(event.phone, event.password);
      if (result.success && result.user != null) {
        emit(AuthSuccess(user: result.user!, message: result.message ?? 'تم تسجيل الدخول بنجاح'));
      } else {
        emit(AuthFailure(message: result.message ?? 'فشل تسجيل الدخول'));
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
      final user = await authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthSuccess(user: user, message: 'أنت مسجل دخول'));
      } else {
        emit(const AuthLoggedOut());
      }
    } catch (e) {
      emit(const AuthLoggedOut());
    }
  }

  Future<void> _onUpdateLanguage(
      UpdateLanguageEvent event, Emitter<AuthState> emit) async {
    try {
      await authRepository.updateUserLanguage(event.userId, event.language);
    } catch (e) {
      emit(AuthFailure(message: 'فشل تحديث اللغة: ${e.toString()}'));
    }
  }

  Future<void> _onUpdatePrayerStartDate(
      UpdatePrayerStartDateEvent event, Emitter<AuthState> emit) async {
    try {
      await authRepository.updatePrayerStartDate(event.userId, event.date);
    } catch (e) {
      emit(AuthFailure(message: 'فشل تحديث تاريخ بداية الصلاة: ${e.toString()}'));
    }
  }
}
