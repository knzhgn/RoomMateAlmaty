import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import 'firebase_service.dart';

/// AuthService — аутентификация через Firebase Auth + сохранение профиля в Firestore.
class AuthService {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final FirebaseService _firebaseService = FirebaseService();

  /// Текущий вошедший пользователь (или null)
  fb_auth.User? get currentFirebaseUser => _auth.currentUser;

  /// Стрим изменений статуса авторизации
  Stream<fb_auth.User?> get authStateChanges => _auth.authStateChanges();

  /// Регистрация нового пользователя
  Future<AppUser> register({
    required String name,
    required String email,
    String? phone,
    required String password,
  }) async {
    // 1. Создать аккаунт в Firebase Auth
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // 2. Обновить displayName
    await cred.user!.updateDisplayName(name);

    // 3. Сохранить профиль в Firestore
    final appUser = AppUser(
      uid: cred.user!.uid,
      name: name,
      email: email.trim(),
      phone: phone?.isNotEmpty == true ? phone : null,
      verified: false,
      createdAt: DateTime.now(),
    );
    await _firebaseService.saveUser(appUser);

    return appUser;
  }

  /// Вход по email и паролю
  Future<AppUser?> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // Загрузить профиль из Firestore
    final appUser = await _firebaseService.getUser(cred.user!.uid);

    // Если профиля ещё нет — создать минимальный
    if (appUser == null) {
      final newUser = AppUser(
        uid: cred.user!.uid,
        name: cred.user!.displayName ?? email,
        email: email.trim(),
      );
      await _firebaseService.saveUser(newUser);
      return newUser;
    }

    return appUser;
  }

  /// Выйти из аккаунта
  Future<void> logout() async {
    await _auth.signOut();
  }
}
