import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/listing.dart';
import '../services/firebase_service.dart';

/// FirestoreDemoScreen — экран-демонстрация всех требований задания:
///   Неделя 9: Создание коллекций, добавление записей, получение данных
///   Неделя 10: StreamBuilder, обновление в реальном времени
class FirestoreDemoScreen extends StatefulWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  const FirestoreDemoScreen({super.key, required this.onNavigate});

  @override
  State<FirestoreDemoScreen> createState() => _FirestoreDemoScreenState();
}

class _FirestoreDemoScreenState extends State<FirestoreDemoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _db = FirebaseFirestore.instance;
  final _fb = FirebaseService();

  // Контроллеры для формы добавления пользователя
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // ── Добавить нового пользователя в Firestore ─────────────────
  Future<void> _addUser() async {
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заполните имя и email')));
      return;
    }
    setState(() => _adding = true);
    try {
      // Шаг 2 задания: Добавление записи в коллекцию
      await _db.collection('users').add({
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim().isNotEmpty
            ? _phoneCtrl.text.trim()
            : null,
        'verified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _nameCtrl.clear();
      _emailCtrl.clear();
      _phoneCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('✅ Пользователь добавлен в Firestore!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => widget.onNavigate('home'),
        ),
        title: const Text('Firestore Demo',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: Color(0xFF1E293B))),
        bottom: TabBar(
          controller: _tabs,
          labelColor: const Color(0xFF2563EB),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF2563EB),
          tabs: const [
            Tab(text: 'Неделя 9: Данные'),
            Tab(text: 'Неделя 10: Real-time'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _Week9Tab(db: _db, fb: _fb),
          _Week10Tab(
            db: _db,
            nameCtrl: _nameCtrl,
            emailCtrl: _emailCtrl,
            phoneCtrl: _phoneCtrl,
            onAdd: _addUser,
            adding: _adding,
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Неделя 9: Создание коллекций, добавление и получение данных
// ══════════════════════════════════════════════════════════════
class _Week9Tab extends StatefulWidget {
  final FirebaseFirestore db;
  final FirebaseService fb;
  const _Week9Tab({required this.db, required this.fb});

  @override
  State<_Week9Tab> createState() => _Week9TabState();
}

class _Week9TabState extends State<_Week9Tab> {
  List<Map<String, dynamic>>? _fetchedUsers;
  List<Map<String, dynamic>>? _fetchedListings;
  bool _loadingUsers = false;
  bool _loadingListings = false;

  // Шаг 3: Получение данных (one-time get)
  Future<void> _fetchUsers() async {
    setState(() => _loadingUsers = true);
    final snap = await widget.db.collection('users').get();
    setState(() {
      _fetchedUsers = snap.docs
          .map((d) => {'id': d.id, ...d.data()})
          .toList();
      _loadingUsers = false;
    });
  }

  Future<void> _fetchListings() async {
    setState(() => _loadingListings = true);
    final snap = await widget.db.collection('listings').orderBy('price').get();
    setState(() {
      _fetchedListings = snap.docs
          .map((d) => {'id': d.id, ...d.data()})
          .toList();
      _loadingListings = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('📦 Шаг 1-2: Коллекции и записи'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _codeLabel('Коллекции в Firestore:'),
                _chip('users', Colors.blue),
                const SizedBox(width: 8),
                _chip('listings', Colors.green),
                const SizedBox(height: 12),
                const Text(
                  'При первом запуске приложение автоматически заполняет обе коллекции через seedListings() и seedUsers() в main.dart.',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _sectionTitle('📥 Шаг 3: Получение данных'),
          const SizedBox(height: 8),

          // Кнопка получить users
          _fetchCard(
            title: 'Коллекция: users',
            color: Colors.blue,
            onFetch: _fetchUsers,
            loading: _loadingUsers,
            data: _fetchedUsers,
            renderItem: (item) => ListTile(
              dense: true,
              leading: CircleAvatar(
                backgroundColor: Colors.blue[100],
                child: Text(
                  (item['name'] as String? ?? '?')[0].toUpperCase(),
                  style: const TextStyle(
                      color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(item['name'] as String? ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item['email'] as String? ?? '',
                  style: const TextStyle(fontSize: 12)),
              trailing: item['verified'] == true
                  ? const Icon(Icons.verified, color: Colors.blue, size: 18)
                  : null,
            ),
          ),

          const SizedBox(height: 16),

          // Кнопка получить listings
          _fetchCard(
            title: 'Коллекция: listings',
            color: Colors.green,
            onFetch: _fetchListings,
            loading: _loadingListings,
            data: _fetchedListings,
            renderItem: (item) => ListTile(
              dense: true,
              leading: CircleAvatar(
                backgroundColor: Colors.green[100],
                child:
                    const Icon(Icons.home, color: Colors.green, size: 18),
              ),
              title: Text(item['title'] as String? ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                  '${item['price']} ₸ · ${item['district']}',
                  style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fetchCard({
    required String title,
    required Color color,
    required VoidCallback onFetch,
    required bool loading,
    required List<Map<String, dynamic>>? data,
    required Widget Function(Map<String, dynamic>) renderItem,
  }) {
    return Container(
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: color)),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: loading ? null : onFetch,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8)),
                  icon: loading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.download, size: 16),
                  label: Text(data == null ? 'Получить' : 'Обновить',
                      style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
          if (data != null) ...[
            const Divider(height: 1),
            ...data.map(renderItem),
          ],
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
//  Неделя 10: StreamBuilder + реальное время
// ══════════════════════════════════════════════════════════════
class _Week10Tab extends StatelessWidget {
  final FirebaseFirestore db;
  final TextEditingController nameCtrl, emailCtrl, phoneCtrl;
  final VoidCallback onAdd;
  final bool adding;

  const _Week10Tab({
    required this.db,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.onAdd,
    required this.adding,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('➕ Добавить пользователя'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: _cardDeco(),
            child: Column(
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Имя',
                      prefixIcon: Icon(Icons.person_outline),
                      isDense: true),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      isDense: true),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Телефон (опционально)',
                      prefixIcon: Icon(Icons.phone_outlined),
                      isDense: true),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: adding ? null : onAdd,
                    icon: adding
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.add),
                    label: const Text('Добавить в Firestore'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          _sectionTitle('📡 StreamBuilder — обновление в реальном времени'),
          const SizedBox(height: 4),
          Text(
            'Список обновляется автоматически без перезапуска приложения',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),

          // ── STREAMBUILDER (Задание недели 10) ────────────────
          StreamBuilder<QuerySnapshot>(
            stream: db.collection('users').orderBy('name').snapshots(),
            builder: (context, snapshot) {
              // Состояние ожидания
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              // Ошибка соединения
              if (snapshot.hasError) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDeco(),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text('Ошибка: ${snapshot.error}',
                              style: const TextStyle(color: Colors.red))),
                    ],
                  ),
                );
              }

              // Нет данных
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: _cardDeco(),
                  child: const Center(
                    child: Text('Нет пользователей. Добавьте первого!',
                        style: TextStyle(color: Colors.grey)),
                  ),
                );
              }

              // ── Данные получены — отображаем список ──────────
              final docs = snapshot.data!.docs;
              return Container(
                decoration: _cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.people,
                              color: Color(0xFF2563EB), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Пользователи (${docs.length})',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(10)),
                            child: const Row(
                              children: [
                                Icon(Icons.circle,
                                    color: Colors.green, size: 8),
                                SizedBox(width: 4),
                                Text('Live',
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, indent: 60),
                      itemBuilder: (ctx, i) {
                        final data =
                            docs[i].data() as Map<String, dynamic>;
                        final name = data['name'] as String? ?? '—';
                        final email = data['email'] as String? ?? '';
                        final phone = data['phone'] as String?;
                        final verified = data['verified'] as bool? ?? false;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                const Color(0xFF2563EB).withOpacity(0.12),
                            child: Text(
                              name[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Color(0xFF2563EB),
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text(
                              phone != null ? '$email · $phone' : email,
                              style: const TextStyle(fontSize: 12)),
                          trailing: verified
                              ? const Icon(Icons.verified,
                                  color: Color(0xFF2563EB), size: 18)
                              : null,
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // ── StreamBuilder для объявлений (listings) ──────────
          _sectionTitle('🏠 StreamBuilder — объявления (listings)'),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: db
                .collection('listings')
                .orderBy('price')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Text('Нет объявлений',
                    style: TextStyle(color: Colors.grey));
              }
              final docs = snapshot.data!.docs;
              return Container(
                decoration: _cardDeco(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.home,
                              color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Объявления (${docs.length})',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(10)),
                            child: const Row(
                              children: [
                                Icon(Icons.circle,
                                    color: Colors.green, size: 8),
                                SizedBox(width: 4),
                                Text('Live',
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: docs.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, indent: 60),
                      itemBuilder: (ctx, i) {
                        final data =
                            docs[i].data() as Map<String, dynamic>;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green[50],
                            child: const Icon(Icons.home,
                                color: Colors.green, size: 18),
                          ),
                          title: Text(
                              data['title'] as String? ?? '—',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                          subtitle: Text(
                              '${data['price']} ₸ · ${data['district']}',
                              style: const TextStyle(fontSize: 12)),
                          trailing: data['verified'] == true
                              ? const Icon(Icons.verified,
                                  color: Colors.green, size: 18)
                              : null,
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────
BoxDecoration _cardDeco() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2))
      ],
    );

Widget _sectionTitle(String text) => Text(text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800));

Widget _codeLabel(String text) => Text(text,
    style: const TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54));

Widget _chip(String label, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w600, fontSize: 13)),
    );
