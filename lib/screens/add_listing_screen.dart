import 'package:flutter/material.dart';
import '../models/listing.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';

class AddListingScreen extends StatefulWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  final AppUser? currentUser;

  const AddListingScreen({super.key, required this.onNavigate, this.currentUser});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  String _district = '';
  String _university = '';
  String _type = '';
  int _roommates = 0;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_district.isEmpty || _type.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Выберите район и тип жилья')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final listing = Listing(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: int.parse(_priceCtrl.text.trim()),
        image: _imageCtrl.text.trim().isNotEmpty
            ? _imageCtrl.text.trim()
            : 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800',
        district: _district,
        university: _university.isNotEmpty ? _university : 'Не указано',
        type: _type,
        roommates: _roommates,
        rating: 0.0,
        verified: false,
        distance: 0.0,
      );
      await FirebaseService().addListing(listing);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Объявление опубликовано!')));
        widget.onNavigate('search');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => widget.onNavigate('search'),
        ),
        title: const Text('Новое объявление',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _section('Основная информация'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                    labelText: 'Заголовок объявления *',
                    prefixIcon: Icon(Icons.title)),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Введите заголовок' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(
                    labelText: 'Цена (₸/мес) *',
                    prefixIcon: Icon(Icons.attach_money)),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите цену';
                  if (int.tryParse(v.trim()) == null) return 'Только цифры';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                    labelText: 'Описание *',
                    prefixIcon: Icon(Icons.description_outlined),
                    alignLabelWithHint: true),
                maxLines: 4,
                validator: (v) =>
                    v == null || v.trim().length < 20
                        ? 'Минимум 20 символов'
                        : null,
              ),
              const SizedBox(height: 20),
              _section('Местоположение'),
              const SizedBox(height: 12),
              _dropdown('Район *', _district, [
                'Бостандыкский район', 'Алмалинский район',
                'Медеуский район', 'Ауэзовский район', 'Алатауский район',
              ], (v) => setState(() => _district = v), theme),
              const SizedBox(height: 12),
              _dropdown('Ближайший университет', _university, [
                'КазНУ', 'КБТУ', 'KIMEP', 'SDU', 'AITU', 'Университет Сатпаева'
              ], (v) => setState(() => _university = v), theme),
              const SizedBox(height: 20),
              _section('Детали жилья'),
              const SizedBox(height: 12),
              _dropdown('Тип жилья *', _type, [
                'Комната', '1-комнатная', '2-комнатная', '3-комнатная', 'Студия'
              ], (v) => setState(() => _type = v), theme),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Количество соседей: $_roommates',
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  Expanded(
                    child: Slider(
                      value: _roommates.toDouble(),
                      min: 0,
                      max: 5,
                      divisions: 5,
                      label: _roommates == 0 ? 'Без соседей' : '$_roommates',
                      onChanged: (v) => setState(() => _roommates = v.toInt()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageCtrl,
                decoration: const InputDecoration(
                    labelText: 'Ссылка на фото (необязательно)',
                    prefixIcon: Icon(Icons.image_outlined)),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.publish),
                  label: const Text('Опубликовать объявление'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title) => Text(title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800));

  Widget _dropdown(String label, String value, List<String> items,
      Function(String) onChanged, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(12)),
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
}
