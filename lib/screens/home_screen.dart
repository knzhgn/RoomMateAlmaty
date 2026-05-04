import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/listing.dart';
import '../models/user.dart';
import '../widgets/listing_card.dart';
import '../services/firebase_service.dart';

class HomeScreen extends StatelessWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  final AppUser? currentUser;
  final bool darkMode;
  final VoidCallback onToggleTheme;
  const HomeScreen({super.key, required this.onNavigate, this.currentUser, this.darkMode = false, this.onToggleTheme = _noop});
  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Row(
              children: [
                Icon(Icons.home, color: Color(0xFF2563EB), size: 28),
                SizedBox(width: 8),
                Text('RoomMate Almaty',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: Color(0xFF1E293B))),
              ],
            ),
            actions: [
              if (currentUser == null)
                TextButton(
                  onPressed: () => onNavigate('auth'),
                  child: const Text('Войти',
                      style: TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w600)),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(children: [
                    const Icon(Icons.account_circle, color: Color(0xFF2563EB), size: 22),
                    const SizedBox(width: 6),
                    Text(
                      currentUser!.name.split(' ').first,
                      style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w600,
                          fontSize: 14),
                    ),
                  ]),
                ),
            ],
          ),
          SliverToBoxAdapter(child: _HeroSection(onNavigate: onNavigate)),
          SliverToBoxAdapter(child: _StatsSection()),
          SliverToBoxAdapter(child: _FeaturesSection()),

          // ── Заголовок секции объявлений ──────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Актуальные предложения',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    'Свежие объявления от проверенных арендодателей',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
          ),

          // ══════════════════════════════════════════════════════
          //  STREAMBUILDER — Объявления из Firestore в реальном времени
          // ══════════════════════════════════════════════════════
          SliverToBoxAdapter(
            child: StreamBuilder<List<Listing>>(
              stream: FirebaseService().listingsStream(),
              builder: (context, snapshot) {
                // Состояние загрузки
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                // Ошибка или пустые данные — используем статичные данные как fallback
                final listings = (snapshot.hasData && snapshot.data!.isNotEmpty)
                    ? snapshot.data!.take(3).toList()
                    : allListings.take(3).toList();

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: listings
                        .map((l) => ListingCard(
                              listing: l,
                              currentUser: currentUser,
                              onTap: () => onNavigate('listing', listing: l),
                            ))
                        .toList(),
                  ),
                );
              },
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => onNavigate('search'),
                  child: const Text('Показать все объявления'),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _CTASection(onNavigate: onNavigate)),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

// ─── Hero ─────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  const _HeroSection({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEFF6FF), Colors.white, Color(0xFFF5F3FF)],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(20)),
            child: const Text('Для студентов и молодых специалистов',
                style: TextStyle(
                    color: Color(0xFF1D4ED8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 16),
          const Text('Решение Жилищного Вопроса в Алматы',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  height: 1.2)),
          const SizedBox(height: 12),
          Text(
            'Студенты и молодые специалисты в Алматы сталкиваются со значительными трудностями при поиске подходящего жилья и сожителей, особенно вблизи образовательных учреждений.',
            style: TextStyle(
                color: Colors.grey[600], fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl:
                  'https://images.unsplash.com/photo-1603072845032-7b5bd641a82a?w=800',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (c, u) =>
                  Container(height: 200, color: Colors.grey[200]),
              errorWidget: (c, u, e) =>
                  Container(height: 200, color: Colors.grey[200]),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => onNavigate('search'),
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Начать поиск'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onNavigate('auth'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Разместить объявление',
                      textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Stats ────────────────────────────────────────────────────
class _StatsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2563EB),
      padding:
          const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _stat('1000+', 'Объявлений'),
          _stat('500+', 'Студентов'),
          _stat('50+', 'Районов')
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final features = [
      {
        'icon': Icons.verified_outlined,
        'title': 'Проверенные объявления',
        'desc': 'Все объявления проходят модерацию'
      },
      {
        'icon': Icons.school_outlined,
        'title': 'Рядом с университетами',
        'desc': 'Фильтр по учебным заведениям'
      },
      {
        'icon': Icons.people_outline,
        'title': 'Поиск соседей',
        'desc': 'Найди совместимых сожителей'
      },
      {
        'icon': Icons.security_outlined,
        'title': 'Безопасные сделки',
        'desc': 'Защита от мошенников'
      },
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Почему выбирают нас',
              style:
                  TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: features
                .map((f) => Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8)
                          ]),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(f['icon'] as IconData,
                                color: const Color(0xFF2563EB), size: 28),
                            const SizedBox(height: 8),
                            Text(f['title'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(f['desc'] as String,
                                style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12)),
                          ]),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─── CTA ──────────────────────────────────────────────────────
class _CTASection extends StatelessWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  const _CTASection({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('Готовы найти жилье?',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
              'Присоединяйтесь к тысячам студентов, нашедших идеальное жильё',
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => onNavigate('auth'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2563EB)),
            child: const Text('Зарегистрироваться бесплатно'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => onNavigate('faq'),
            child: const Text('Узнать больше',
                style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
