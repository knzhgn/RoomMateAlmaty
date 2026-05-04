import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/listing.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';

class ListingDetailScreen extends StatefulWidget {
  final Listing listing;
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  final AppUser? currentUser;

  const ListingDetailScreen({
    super.key,
    required this.listing,
    required this.onNavigate,
    this.currentUser,
  });

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  int _selectedImage = 0;
  bool _isFavorite = false;
  bool _loadingFav = false;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  final _messageController = TextEditingController(
      text: 'Здравствуйте! Меня заинтересовало ваше объявление. Когда можно посмотреть?');

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentUser?.name ?? '');
    _emailController = TextEditingController(text: widget.currentUser?.email ?? '');
    _phoneController = TextEditingController(text: widget.currentUser?.phone ?? '');
    if (widget.currentUser != null) _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      final favs = await FirebaseService().favoritesStream(widget.currentUser!.uid).first;
      if (mounted) setState(() => _isFavorite = favs.contains(widget.listing.id));
    } catch (_) {}
  }

  Future<void> _toggleFavorite() async {
    if (widget.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Войдите чтобы добавить в избранное')));
      widget.onNavigate('auth');
      return;
    }
    setState(() => _loadingFav = true);
    try {
      final added = await FirebaseService().toggleFavorite(widget.currentUser!.uid, widget.listing.id);
      if (mounted) {
        setState(() {
          _isFavorite = added;
          _loadingFav = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(added ? '❤️ Добавлено в избранное' : 'Убрано из избранного'),
          duration: const Duration(seconds: 1),
        ));
      }
    } catch (_) {
      if (mounted) setState(() => _loadingFav = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    final images = l.images.isNotEmpty ? l.images : [l.image];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).canPop()
                  ? Navigator.of(context).pop()
                  : widget.onNavigate('search'),
            ),
            actions: [
              _loadingFav
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(width: 24, height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : IconButton(
                      icon: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.red : null,
                      ),
                      onPressed: _toggleFavorite,
                    ),
              IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _selectedImage = i),
                    itemBuilder: (ctx, i) => CachedNetworkImage(
                      imageUrl: images[i],
                      fit: BoxFit.cover,
                      placeholder: (c, u) => Container(color: Colors.grey[200]),
                      errorWidget: (c, u, e) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.home, size: 64, color: Colors.grey)),
                    ),
                  ),
                  if (images.length > 1)
                    Positioned(
                      bottom: 16, left: 0, right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(images.length, (i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _selectedImage ? 20 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _selectedImage ? Colors.white : Colors.white54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        )),
                      ),
                    ),
                  if (l.verified)
                    Positioned(
                      top: 16, right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                        child: const Text('Проверено',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('${_fmt(l.price)} ₸/мес',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2563EB))),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text('${l.rating}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      _chip(Icons.location_on_outlined, l.district),
                      _chip(Icons.school_outlined, l.university),
                      _chip(Icons.home_outlined, l.type),
                      _chip(Icons.directions_walk, '${l.distance} км'),
                      _chip(Icons.people_outline, l.roommates == 0 ? 'Без соседей' : '${l.roommates} соседа'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('Описание', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(l.description,
                      style: TextStyle(color: Colors.grey[700], fontSize: 14, height: 1.6)),

                  if (l.details != null) ...[
                    const SizedBox(height: 20),
                    const Text('Параметры', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _detailItem('${l.details!['area']} м²', 'Площадь'),
                          _detailItem('${l.details!['floor']}/${l.details!['totalFloors']}', 'Этаж'),
                          _detailItem('${l.details!['rooms']}', 'Комнаты'),
                          _detailItem('${l.details!['bathrooms']}', 'Ванных'),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Text('Удобства', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _amenity(Icons.wifi, 'Wi-Fi'),
                    _amenity(Icons.local_parking, 'Парковка'),
                    _amenity(Icons.kitchen, 'Кухня'),
                    _amenity(Icons.bed, 'Мебель'),
                    _amenity(Icons.bathtub_outlined, 'Ванная'),
                    _amenity(Icons.security, 'Охрана'),
                  ]),

                  if (l.owner != null) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text('Владелец', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: CachedNetworkImage(
                              imageUrl: l.owner!.avatar,
                              width: 48, height: 48, fit: BoxFit.cover,
                              placeholder: (c, u) => Container(width: 48, height: 48, color: Colors.grey[200]),
                              errorWidget: (c, u, e) => Container(
                                  width: 48, height: 48, color: Colors.grey[200],
                                  child: const Icon(Icons.person)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Text(l.owner!.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  if (l.owner!.verified) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.verified, color: Color(0xFF2563EB), size: 16),
                                  ],
                                ]),
                                Text('С ${l.owner!.memberSince} · ${l.owner!.listingsCount} объявл.',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              ],
                            ),
                          ),
                          Row(children: [
                            const Icon(Icons.star, color: Colors.amber, size: 14),
                            Text(' ${l.owner!.rating}',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ]),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Text('Отзывы', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _ReviewCard(author: 'Асель К.', rating: 5, date: '15 сент. 2024',
                      text: 'Отличная квартира! Всё как на фото. Хозяйка приветливая.'),
                  const SizedBox(height: 8),
                  _ReviewCard(author: 'Данияр М.', rating: 4, date: '2 авг. 2024',
                      text: 'Хорошее расположение, рядом с университетом.'),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('Связаться с владельцем',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _buildContactForm(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final phone = l.owner?.phone;
                  if (phone == null || phone.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Телефон не указан')));
                    return;
                  }
                  final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Телефон: $phone')));
                    }
                  }
                },
                icon: const Icon(Icons.phone_outlined, size: 18),
                label: const Text('Позвонить'),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final phone = l.owner?.phone;
                  if (phone == null || phone.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Телефон не указан')));
                    return;
                  }
                  final number = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
                  final msg = Uri.encodeComponent(
                      'Здравствуйте! Меня интересует ваше объявление "${l.title}"');
                  final uri = Uri.parse('https://wa.me/$number?text=$msg');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('WhatsApp: $phone')));
                    }
                  }
                },
                icon: const Icon(Icons.message_outlined, size: 18),
                label: const Text('WhatsApp'),
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Ваше имя',
                  prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 12),
          TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined)),
              keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                  labelText: 'Телефон',
                  prefixIcon: Icon(Icons.phone_outlined)),
              keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                  labelText: 'Сообщение', alignLabelWithHint: true),
              maxLines: 3),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (_nameController.text.trim().isEmpty ||
                    _emailController.text.trim().isEmpty ||
                    _messageController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Заполните имя, email и сообщение')));
                  return;
                }
                try {
                  // Сохраняем сообщение в Firestore
                  await FirebaseService().sendMessage(
                    listingId: widget.listing.id,
                    listingTitle: widget.listing.title,
                    senderName: _nameController.text.trim(),
                    senderEmail: _emailController.text.trim(),
                    senderPhone: _phoneController.text.trim(),
                    message: _messageController.text.trim(),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('✅ Сообщение отправлено владельцу!')));
                    _messageController.text =
                        'Здравствуйте! Меня заинтересовало ваше объявление. Когда можно посмотреть?';
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Ошибка: $e')));
                  }
                }
              },
              child: const Text('Отправить сообщение'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: const Color(0xFF2563EB)),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1D4ED8),
                  fontWeight: FontWeight.w500)),
        ]),
      );

  Widget _detailItem(String value, String label) => Column(children: [
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        Text(label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ]);

  Widget _amenity(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 13)),
        ]),
      );

  String _fmt(int price) {
    final s = price.toString();
    if (s.length > 3)
      return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
    return s;
  }
}

class _ReviewCard extends StatelessWidget {
  final String author, date, text;
  final int rating;
  const _ReviewCard(
      {required this.author,
      required this.rating,
      required this.date,
      required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
                backgroundColor: const Color(0xFF2563EB),
                child: Text(author[0],
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700))),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(author,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(date,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ]),
            const Spacer(),
            Row(
                children: List.generate(rating,
                    (_) => const Icon(Icons.star, color: Colors.amber, size: 14))),
          ]),
          const SizedBox(height: 8),
          Text(text,
              style: TextStyle(
                  color: Colors.grey[700], fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}
