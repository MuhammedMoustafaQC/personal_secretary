import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../../../../core/constants/app_secrets.dart';

/// Abstract repository for authentication operations.
abstract class AuthRepository {
  Future<AuthResult> registerUser(String phone, String password);
  Future<AuthResult> loginUser(String phone, String password);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
  Future<void> updateUserLanguage(String userId, String language);
  Future<void> updatePrayerStartDate(String userId, DateTime date);
}

/// Firebase implementation of AuthRepository.
class FirebaseAuthRepository implements AuthRepository {
  final fb_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseAuthRepository({
    fb_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<AuthResult> registerUser(String phone, String password) async {
    try {
      // Validate phone and password
      if (phone.isEmpty) {
        return const AuthResult(
          success: false,
          message: 'يرجى إدخال رقم الهاتف',
        );
      }
      if (password.isEmpty) {
        return const AuthResult(
          success: false,
          message: 'يرجى إدخال كلمة المرور',
        );
      }
      if (password.length < 6) {
        return const AuthResult(
          success: false,
          message: 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
        );
      }

      // Check if user already exists in Firestore
      final existingUser = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      if (existingUser.docs.isNotEmpty) {
        return const AuthResult(
          success: false,
          message: 'رقم الهاتف مسجل بالفعل',
        );
      }

      // Create user in Firebase Auth using email (phone as identifier)
      final emailAuth =
          '${phone.replaceAll(RegExp(r'[^0-9]'), '')}@personalsecretary.local';

      try {
        final userCredential =
            await _firebaseAuth.createUserWithEmailAndPassword(
          email: emailAuth,
          password: password,
        );

        // Create user document in Firestore
        final newUser = UserModel(
          id: userCredential.user?.uid ?? '',
          phone: phone,
          role: 'user',
          language: 'ar',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(newUser.id)
            .set(newUser.toMap());

        return AuthResult(
          success: true,
          message: 'تم إنشاء الحساب بنجاح',
          user: newUser,
        );
      } on fb_auth.FirebaseAuthException catch (e) {
        String errorMessage = 'فشل التسجيل';

        if (e.code == 'email-already-in-use') {
          errorMessage = 'رقم الهاتف مسجل بالفعل';
        } else if (e.code == 'weak-password') {
          errorMessage = 'كلمة المرور ضعيفة جداً';
        } else if (e.code == 'invalid-email') {
          errorMessage = 'بيانات غير صحيحة';
        } else {
          errorMessage = e.message ?? 'فشل التسجيل';
        }

        return AuthResult(
          success: false,
          message: errorMessage,
        );
      }
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'حدث خطأ: ${e.toString()}',
      );
    }
  }

  @override
  Future<AuthResult> loginUser(String phone, String password) async {
    try {
      // Validate input
      if (phone.isEmpty) {
        return const AuthResult(
          success: false,
          message: 'Please enter your phone number',
        );
      }
      if (password.isEmpty) {
        return const AuthResult(
          success: false,
          message: 'Please enter your password',
        );
      }

      // Check for admin login using secure credentials
      if (AppSecrets.validateAdminCredentials(phone, password)) {
        // Create admin user object (always work locally for admin)
        final admin = UserModel(
          id: AppSecrets.adminId,
          phone: AppSecrets.adminPhone,
          role: 'admin',
          language: 'ar',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Try to sync with Firestore in background (don't wait)
        _firestore
            .collection('users')
            .doc(AppSecrets.adminId)
            .set(admin.toMap(), SetOptions(merge: true))
            .catchError((error) {
          // Silent fail for admin sync - app works offline
          return;
        });

        return AuthResult(
          success: true,
          message: 'تم تسجيل الدخول بنجاح كمسؤول',
          user: admin,
        );
      }

      // Regular user login
      final emailAuth =
          '${phone.replaceAll(RegExp(r'[^0-9]'), '')}@personalsecretary.local';

      try {
        final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
          email: emailAuth,
          password: password,
        );

        // Fetch user from Firestore
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user?.uid)
            .get();

        if (!userDoc.exists) {
          return const AuthResult(
            success: false,
            message: 'حسابك غير موجود، يرجى إنشاء حساب جديد',
          );
        }

        final user = UserModel.fromMap(userDoc.data() as Map<String, dynamic>);

        return AuthResult(
          success: true,
          message: 'تم تسجيل الدخول بنجاح',
          user: user,
        );
      } on fb_auth.FirebaseAuthException catch (e) {
        String errorMessage = 'فشل تسجيل الدخول';

        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          errorMessage = 'INVALID_CREDENTIALS';
        } else if (e.code == 'INVALID_LOGIN_CREDENTIALS') {
          errorMessage = 'INVALID_CREDENTIALS';
        } else if (e.code == 'invalid-email') {
          errorMessage = 'رقم الهاتف غير صحيح';
        } else if (e.code == 'user-disabled') {
          errorMessage = 'الحساب معطل';
        } else {
          errorMessage = e.message ?? 'فشل تسجيل الدخول';
        }

        return AuthResult(
          success: false,
          message: errorMessage,
        );
      }
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'حدث خطأ غير متوقع: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;

      final userDoc =
          await _firestore.collection('users').doc(firebaseUser.uid).get();

      if (!userDoc.exists) return null;

      return UserModel.fromMap(userDoc.data() as Map<String, dynamic>);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateUserLanguage(String userId, String language) async {
    await _firestore.collection('users').doc(userId).update({
      'language': language,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> updatePrayerStartDate(String userId, DateTime date) async {
    await _firestore.collection('users').doc(userId).update({
      'prayerStartDate': date.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
