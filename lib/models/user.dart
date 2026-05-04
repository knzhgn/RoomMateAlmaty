import 'package:cloud_firestore/cloud_firestore.dart';

/// AppUser — модель пользователя с поддержкой Firestore.
class AppUser {
  final String uid;       // Firebase Auth UID / Firestore doc ID
  final String name;
  final String email;
  final String? phone;
  final bool verified;
  final DateTime? createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.verified = false,
    this.createdAt,
  });

  /// Создать AppUser из Firestore документа
  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String?,
      verified: data['verified'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Конвертировать в Map для Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      if (phone != null) 'phone': phone,
      'verified': verified,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  /// Совместимость со старым кодом (legacy toMap)
  Map<String, dynamic> toMap() => toFirestore();

  /// Создать из старого Map формата (legacy fromMap)
  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] as String? ?? map['id']?.toString() ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String?,
      verified: map['verified'] as bool? ?? false,
    );
  }
}

// ─── Legacy alias для обратной совместимости ─────────────────
/// Старый класс User — теперь алиас на AppUser для совместимости
typedef User = AppUser;
