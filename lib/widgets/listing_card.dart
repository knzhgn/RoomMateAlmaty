import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/listing.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';

class ListingCard extends StatefulWidget {
  final Listing listing;
  final VoidCallback onTap;
  final AppUser? currentUser;

  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.currentUser,
  });

  @override
  State<ListingCard> createState() => _ListingCardState();
}

class _ListingCardState extends State<ListingCard>
    with SingleTickerProviderStateMixin {
  bool _isFavorite = false;
  late AnimationController _heartCtrl;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _heartScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _heartCtrl, curve: Curves.easeInOut));

    if (widget.currentUser != null) _loadFavStatus();
  }

  Future<void> _loadFavStatus() async {
    try {
      final favs = await FirebaseService()
          .favoritesStream(widget.currentUser!.uid)
          .first;
      if (mounted) setState(() => _isFavorite = favs.contains(widget.listing.id));
    } catch (_) {}
  }

  Future<void> _toggleFav() async {
    if (widget.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Войдите чтобы добавить в избранное')));
      return;
    }
    _heartCtrl.forward(from: 0);
    final added = await FirebaseService()
        .toggleFavorite(widget.currentUser!.uid, widget.listing.id);
    if (mounted) setState(() => _isFavorite = added);
  }

  @override
  void dispose() {
    _heartCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Изображение ─────────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: CachedNetworkImage(
                    imageUrl: widget.listing.image,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (c, u) =>
                        Container(height: 200, color: Colors.grey[200]),
                    errorWidget: (c, u, e) => Container(
                        height: 200,
                        color: Colors.grey[200],
                        child: const Icon(Icons.home, size: 48, color: Colors.grey)),
                  ),
                ),
                // Кнопка избранного с анимацией
                Positioned(
                  top: 10,
                  right: 10,
                  child: ScaleTransition(
                    scale: _heartScale,
                    child: GestureDetector(
                      onTap: _toggleFav,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8)
                          ],
                        ),
                        child: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : Colors.grey[600],
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.listing.verified)
                  Positioned(
                    top: 12, left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20)),
                      child: const Text('Проверено',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                Positioned(
                  bottom: 12, left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      '${_fmt(widget.listing.price)} ₸/мес',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            // ── Информация ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(widget.listing.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      Row(children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 2),
                        Text(widget.listing.rating.toString(),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _infoRow(Icons.location_on_outlined, widget.listing.district, theme),
                  const SizedBox(height: 4),
                  _infoRow(Icons.home_outlined,
                      '${widget.listing.type} · ${widget.listing.university}', theme),
                  const SizedBox(height: 4),
                  _infoRow(
                    Icons.people_outline,
                    widget.listing.roommates == 0
                        ? 'Без соседей'
                        : '${widget.listing.roommates} ${widget.listing.roommates == 1 ? 'сосед' : 'соседа'}',
                    theme,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, ThemeData theme) {
    return Row(children: [
      Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
      const SizedBox(width: 6),
      Expanded(
          child: Text(text,
              style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
              overflow: TextOverflow.ellipsis)),
    ]);
  }

  String _fmt(int price) {
    final s = price.toString();
    if (s.length > 3)
      return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
    return s;
  }
}
