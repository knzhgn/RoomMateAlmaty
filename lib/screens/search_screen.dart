import 'package:flutter/material.dart';

import '../models/listing.dart';
import '../models/user.dart';
import '../widgets/listing_card.dart';
import '../widgets/skeleton_card.dart';
import '../services/firebase_service.dart';

class SearchScreen extends StatefulWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  final AppUser? currentUser;
  final String initialDistrict;
  final String initialUniversity;

  const SearchScreen({
    super.key,
    required this.onNavigate,
    this.currentUser,
    this.initialDistrict = '',
    this.initialUniversity = '',
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late String _district;
  late String _university;
  String _type = '';
  double _maxPrice = 200000;
  bool _showFilters = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _district = widget.initialDistrict;
    _university = widget.initialUniversity;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Простой Firestore запрос без составных индексов ─────────
  Stream<List<Listing>> _buildStream() {
    // Используем простой запрос — только orderBy price
    // Фильтрация делается локально после получения данных
    return FirebaseService().listingsStream();
  }

  List<Listing> _applyFilters(List<Listing> listings) {
    return listings.where((l) {
      if (_district.isNotEmpty && l.district != _district) return false;
      if (_university.isNotEmpty && l.university != _university) return false;
      if (_type.isNotEmpty && l.type != _type) return false;
      if (l.price > _maxPrice) return false;
      return true;
    }).toList();
  }

  // Текстовый поиск (локально по названию)
  List<Listing> _applySearch(List<Listing> listings) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return listings;
    return listings.where((l) =>
        l.title.toLowerCase().contains(q) ||
        l.district.toLowerCase().contains(q) ||
        l.university.toLowerCase().contains(q)).toList();
  }

  bool get _hasFilters =>
      _district.isNotEmpty || _university.isNotEmpty || _type.isNotEmpty;

  void _clearFilters() => setState(() {
        _district = '';
        _university = '';
        _type = '';
        _maxPrice = 200000;
        _searchCtrl.clear();
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────
            Container(
              color: theme.colorScheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text('Поиск жилья',
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800)),
                      const Spacer(),
                      // Кнопка добавить объявление
                      if (widget.currentUser != null)
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline,
                              color: Color(0xFF2563EB)),
                          tooltip: 'Добавить объявление',
                          onPressed: () => widget.onNavigate('add_listing'),
                        ),
                      IconButton(
                        icon: Icon(
                          _showFilters ? Icons.filter_list : Icons.tune,
                          color: _hasFilters
                              ? const Color(0xFF2563EB)
                              : theme.colorScheme.onSurface,
                        ),
                        onPressed: () =>
                            setState(() => _showFilters = !_showFilters),
                      ),
                    ],
                  ),
                  // Строка текстового поиска
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Название, район, университет...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              })
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                  if (_showFilters) ...[
                    const SizedBox(height: 10),
                    _buildFilters(theme),
                  ],
                ],
              ),
            ),

            // ── StreamBuilder с локальной фильтрацией ──────────
            Expanded(
              child: StreamBuilder<List<Listing>>(
                stream: _buildStream(),
                builder: (context, snapshot) {
                  // Skeleton loading
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: 4,
                      itemBuilder: (_, __) => const SkeletonCard(),
                    );
                  }

                  // Ошибка сети
                  if (snapshot.hasError) {
                    return _buildError(snapshot.error.toString());
                  }

                  final allData = snapshot.hasData && snapshot.data!.isNotEmpty
                      ? snapshot.data!
                      : allListings;

                  // Применяем фильтры локально
                  final filtered = _applySearch(_applyFilters(allData));

                  return Column(
                    children: [
                      // Счётчик + сброс
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Row(
                          children: [
                            Text(
                              'Найдено: ${filtered.length}',
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 13),
                            ),
                            const Spacer(),
                            if (_hasFilters || _searchCtrl.text.isNotEmpty)
                              TextButton.icon(
                                onPressed: _clearFilters,
                                icon: const Icon(Icons.clear, size: 14),
                                label: const Text('Сбросить',
                                    style: TextStyle(fontSize: 13)),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? _buildEmpty()
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: filtered.length,
                                itemBuilder: (ctx, i) => ListingCard(
                                  listing: filtered[i],
                                  currentUser: widget.currentUser,
                                  onTap: () => widget.onNavigate('listing',
                                      listing: filtered[i]),
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(ThemeData theme) {
    return Column(
      children: [
        _filterDropdown('Район', _district, [
          'Бостандыкский район',
          'Алмалинский район',
          'Медеуский район',
          'Ауэзовский район',
          'Алатауский район',
        ], (v) => setState(() => _district = v), theme),
        const SizedBox(height: 8),
        _filterDropdown('Университет', _university, [
          'КазНУ', 'КБТУ', 'KIMEP', 'SDU', 'AITU', 'Университет Сатпаева'
        ], (v) => setState(() => _university = v), theme),
        const SizedBox(height: 8),
        _filterDropdown('Тип жилья', _type, [
          'Комната', '1-комнатная', '2-комнатная', '3-комнатная', 'Студия'
        ], (v) => setState(() => _type = v), theme),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('До ${(_maxPrice / 1000).round()}k ₸',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
            Expanded(
              child: Slider(
                value: _maxPrice,
                min: 30000,
                max: 250000,
                divisions: 22,
                onChanged: (v) => setState(() => _maxPrice = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _filterDropdown(String label, String value, List<String> items,
      Function(String) onChanged, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(10)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value.isEmpty ? null : value,
          hint: Text(label,
              style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant, fontSize: 14)),
          isExpanded: true,
          items: items
              .map((e) => DropdownMenuItem(
                  value: e, child: Text(e, style: const TextStyle(fontSize: 14))))
              .toList(),
          onChanged: (v) => onChanged(v ?? ''),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('Ничего не найдено',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 8),
          TextButton(onPressed: _clearFilters, child: const Text('Сбросить фильтры')),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    final isNetwork = error.contains('network') ||
        error.contains('unavailable') ||
        error.contains('UNAVAILABLE');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isNetwork ? Icons.wifi_off : Icons.error_outline,
                size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              isNetwork
                  ? 'Нет подключения к интернету'
                  : 'Ошибка загрузки данных',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isNetwork
                  ? 'Показаны сохранённые объявления'
                  : 'Попробуйте позже',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Показываем статичные данные как fallback
            if (isNetwork)
              Expanded(
                child: ListView.builder(
                  itemCount: allListings.length,
                  itemBuilder: (ctx, i) => ListingCard(
                    listing: allListings[i],
                    onTap: () {},
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
