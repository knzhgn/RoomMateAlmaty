import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../models/listing.dart';
import '../models/user.dart';
import '../widgets/listing_card.dart';

class ProfileScreen extends StatefulWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  final AppUser? user;
  final bool darkMode;
  final VoidCallback onToggleTheme;

  const ProfileScreen({
    super.key,
    required this.onNavigate,
    this.user,
    this.darkMode = false,
    this.onToggleTheme = _noop,
  });
  static void _noop() {}

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isEditing = false;
  bool _isSaving = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _nameCtrl = TextEditingController(text: widget.user?.name ?? '');
    _phoneCtrl = TextEditingController(text: widget.user?.phone ?? '');
    _bioCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (widget.user == null) return;
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Имя не может быть пустым')));
      return;
    }
    setState(() => _isSaving = true);
    try {
      await FirebaseService().updateUser(widget.user!.uid, {
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
      });
      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('✅ Профиль сохранён!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final theme = Theme.of(context);
    final initials =
        user != null && user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────
            Container(
              color: theme.colorScheme.surface,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text('Профиль',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      // Тёмная тема
                      IconButton(
                        icon: Icon(widget.darkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined),
                        onPressed: widget.onToggleTheme,
                        tooltip: widget.darkMode ? 'Светлая тема' : 'Тёмная тема',
                      ),
                      if (_isEditing)
                        Row(children: [
                          TextButton(
                            onPressed: () => setState(() => _isEditing = false),
                            child: const Text('Отмена',
                                style: TextStyle(color: Colors.grey)),
                          ),
                          _isSaving
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : TextButton.icon(
                                  onPressed: _saveProfile,
                                  icon: const Icon(Icons.check, size: 18),
                                  label: const Text('Сохранить'),
                                ),
                        ])
                      else
                        TextButton.icon(
                          onPressed: () => setState(() => _isEditing = true),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Редактировать'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF2563EB),
                    child: Text(initials,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _nameCtrl.text.isNotEmpty
                        ? _nameCtrl.text
                        : (user?.name ?? 'Пользователь'),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(user?.email ?? '',
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 13)),
                  if (user?.verified == true) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                          color: const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(20)),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.verified, color: Color(0xFF1D4ED8), size: 14),
                        SizedBox(width: 4),
                        Text('Верифицирован',
                            style: TextStyle(
                                color: Color(0xFF1D4ED8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ],
                ],
              ),
            ),

            // ── Tabs ─────────────────────────────────────────────
            Container(
              color: theme.colorScheme.surface,
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF2563EB),
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                indicatorColor: const Color(0xFF2563EB),
                tabs: const [
                  Tab(text: 'Профиль'),
                  Tab(text: 'Избранное'),
                  Tab(text: 'Настройки'),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildProfileTab(user, theme),
                  _buildFavoritesTab(user, theme),
                  _buildSettingsTab(context, theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(AppUser? user, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Личные данные',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _readonlyField('Email', user?.email ?? '', Icons.email_outlined, theme),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              enabled: _isEditing,
              decoration: InputDecoration(
                labelText: 'Имя',
                prefixIcon: const Icon(Icons.person_outline),
                filled: !_isEditing,
                fillColor:
                    theme.colorScheme.surfaceVariant.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              enabled: _isEditing,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Телефон',
                prefixIcon: const Icon(Icons.phone_outlined),
                filled: !_isEditing,
                fillColor:
                    theme.colorScheme.surfaceVariant.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bioCtrl,
              enabled: _isEditing,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'О себе',
                prefixIcon: const Icon(Icons.info_outline),
                hintText: 'Расскажите о себе...',
                filled: !_isEditing,
                fillColor:
                    theme.colorScheme.surfaceVariant.withOpacity(0.5),
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.save_outlined),
                  label: const Text('Сохранить изменения'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesTab(AppUser? user, ThemeData theme) {
    if (user == null) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.favorite_border, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('Войдите чтобы видеть избранное',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
        ]),
      );
    }

    return StreamBuilder<List<String>>(
      stream: FirebaseService().favoritesStream(user.uid),
      builder: (context, favSnap) {
        if (favSnap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final favIds = favSnap.data ?? [];
        if (favIds.isEmpty) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.favorite_border, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              const Text('Нет избранных объявлений',
                  style: TextStyle(color: Colors.grey, fontSize: 16)),
              const SizedBox(height: 8),
              Text('Нажмите ❤️ на объявлении чтобы добавить',
                  style: TextStyle(color: Colors.grey[400], fontSize: 13)),
            ]),
          );
        }

        return StreamBuilder<List<Listing>>(
          stream: FirebaseService().listingsStream(),
          builder: (context, listingsSnap) {
            if (!listingsSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final favListings = listingsSnap.data!
                .where((l) => favIds.contains(l.id))
                .toList();
            if (favListings.isEmpty) {
              return const Center(
                  child: Text('Избранные объявления не найдены'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favListings.length,
              itemBuilder: (ctx, i) => ListingCard(
                listing: favListings[i],
                currentUser: user,
                onTap: () =>
                    widget.onNavigate('listing', listing: favListings[i]),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSettingsTab(BuildContext context, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8)
          ],
        ),
        child: Column(
          children: [
            // Тёмная тема
            SwitchListTile(
              secondary: Icon(widget.darkMode
                  ? Icons.dark_mode
                  : Icons.light_mode_outlined),
              title: const Text('Тёмная тема',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              value: widget.darkMode,
              onChanged: (_) => widget.onToggleTheme(),
            ),
            const Divider(height: 1, indent: 16),
            _settingsTile(Icons.notifications_outlined, 'Уведомления', () {}),
            const Divider(height: 1, indent: 16),
            _settingsTile(Icons.security_outlined, 'Безопасность', () {}),
            const Divider(height: 1, indent: 16),
            _settingsTile(Icons.help_outline, 'FAQ', () => widget.onNavigate('faq')),
            const Divider(height: 1, indent: 16),
            _settingsTile(Icons.storage_outlined, 'Firestore Demo',
                () => widget.onNavigate('firestore_demo')),
            const Divider(height: 1, indent: 16),
            if (widget.user != null)
              _settingsTile(Icons.logout, 'Выйти', () async {
                // Диалог подтверждения
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Выйти из аккаунта?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Отмена')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Выйти',
                              style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) {
                  await AuthService().logout();
                  if (context.mounted) widget.onNavigate('home');
                }
              }, color: Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _readonlyField(
      String label, String value, IconData icon, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
          color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.3))),
      child: Row(children: [
        Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 20),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant, fontSize: 11)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 14)),
        ]),
      ]),
    );
  }

  Widget _settingsTile(IconData icon, String title, VoidCallback onTap,
      {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey[700]),
      title: Text(title,
          style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
