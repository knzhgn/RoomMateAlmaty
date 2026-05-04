import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listing.dart';
import '../models/user.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _listingsCol => _db.collection('listings');
  CollectionReference<Map<String, dynamic>> get _usersCol => _db.collection('users');

  // ══════════════════════════════════════════════════════════════
  //  LISTINGS
  // ══════════════════════════════════════════════════════════════

  Stream<List<Listing>> listingsStream() {
    return _listingsCol
        .orderBy('price')
        .snapshots()
        .map((snap) => snap.docs.map(Listing.fromFirestore).toList());
  }

  Stream<List<Listing>> listingsByPriceStream(int maxPrice) {
    return _listingsCol
        .where('price', isLessThanOrEqualTo: maxPrice)
        .orderBy('price')
        .snapshots()
        .map((snap) => snap.docs.map(Listing.fromFirestore).toList());
  }

  Future<List<Listing>> getListings() async {
    final snap = await _listingsCol.orderBy('price').get();
    return snap.docs.map(Listing.fromFirestore).toList();
  }

  Future<String> addListing(Listing listing) async {
    final ref = await _listingsCol.add(listing.toFirestore());
    return ref.id;
  }

  Future<void> seedListings() async {
    final snap = await _listingsCol.limit(1).get();
    if (snap.docs.isNotEmpty) return;
    final batch = _db.batch();
    for (final listing in allListings) {
      batch.set(_listingsCol.doc(listing.id), listing.toFirestore());
    }
    await batch.commit();
  }

  // ══════════════════════════════════════════════════════════════
  //  USERS
  // ══════════════════════════════════════════════════════════════

  Stream<List<AppUser>> usersStream() {
    return _usersCol
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(AppUser.fromFirestore).toList());
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _usersCol.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  Future<void> saveUser(AppUser user) async {
    await _usersCol.doc(user.uid).set(user.toFirestore(), SetOptions(merge: true));
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _usersCol.doc(uid).update(data);
  }

  Future<void> seedUsers() async {
    final snap = await _usersCol.limit(1).get();
    if (snap.docs.isNotEmpty) return;
    final batch = _db.batch();
    for (final u in _testUsers) {
      batch.set(_usersCol.doc(), u);
    }
    await batch.commit();
  }

  static final _testUsers = [
    {
      'name': 'Айгерим Сапарова',
      'email': 'aigerim@example.com',
      'phone': '+7 777 111 2233',
      'createdAt': FieldValue.serverTimestamp(),
      'verified': true,
    },
    {
      'name': 'Данияр Алиев',
      'email': 'daniyar@example.com',
      'phone': '+7 701 234 5678',
      'createdAt': FieldValue.serverTimestamp(),
      'verified': false,
    },
    {
      'name': 'Мадина Жаксыбекова',
      'email': 'madina@example.com',
      'phone': '+7 705 987 6543',
      'createdAt': FieldValue.serverTimestamp(),
      'verified': true,
    },
  ];

  // ══════════════════════════════════════════════════════════════
  //  FAVORITES
  // ══════════════════════════════════════════════════════════════

  Stream<List<String>> favoritesStream(String uid) {
    return _usersCol
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toList());
  }

  Future<bool> toggleFavorite(String uid, String listingId) async {
    final ref = _usersCol.doc(uid).collection('favorites').doc(listingId);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
      return false;
    } else {
      await ref.set({'addedAt': FieldValue.serverTimestamp()});
      return true;
    }
  }

  Future<List<Listing>> getFavoriteListings(String uid) async {
    final favSnap = await _usersCol.doc(uid).collection('favorites').get();
    if (favSnap.docs.isEmpty) return [];
    final ids = favSnap.docs.map((d) => d.id).toList();
    final results = <Listing>[];
    for (final id in ids) {
      final doc = await _listingsCol.doc(id).get();
      if (doc.exists) results.add(Listing.fromFirestore(doc));
    }
    return results;
  }

  // ══════════════════════════════════════════════════════════════
  //  MESSAGES
  // ══════════════════════════════════════════════════════════════

  /// Отправить сообщение владельцу (сохраняется в Firestore)
  Future<void> sendMessage({
    required String listingId,
    required String listingTitle,
    required String senderName,
    required String senderEmail,
    required String senderPhone,
    required String message,
  }) async {
    await _db.collection('messages').add({
      'listingId': listingId,
      'listingTitle': listingTitle,
      'senderName': senderName,
      'senderEmail': senderEmail,
      'senderPhone': senderPhone,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }

  /// Стрим сообщений для объявления
  Stream<List<Map<String, dynamic>>> messagesStream(String listingId) {
    return _db
        .collection('messages')
        .where('listingId', isEqualTo: listingId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }
}
