import 'package:flutter/material.dart';
import '../models/listing.dart';
import '../models/user.dart';

class FAQScreen extends StatelessWidget {
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  const FAQScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final faqData = [
      {
        'category': 'Общие вопросы',
        'items': [
          {'q': 'Как работает платформа RoomMate Almaty?', 'a': 'RoomMate Almaty — это платформа для поиска жилья и соседей по комнате в Алматы. Студенты и молодые специалисты могут размещать объявления о сдаче жилья или поиске соседей, а также просматривать объявления других пользователей.'},
          {'q': 'Платная ли платформа?', 'a': 'Регистрация и базовый поиск на платформе бесплатны. Мы также предлагаем премиум-подписку с дополнительными возможностями, такими как приоритетное размещение объявлений и расширенные фильтры.'},
          {'q': 'Как создать аккаунт?', 'a': 'Нажмите кнопку «Регистрация», заполните форму с вашими данными (имя, email, телефон, пароль) и подтвердите email.'},
        ],
      },
      {
        'category': 'Поиск жилья',
        'items': [
          {'q': 'Как найти жилье рядом с моим университетом?', 'a': 'Используйте фильтр «Университет» в форме поиска. Выберите ваш университет из списка, и система покажет объявления в непосредственной близости.'},
          {'q': 'Что означает бейдж «Проверено»?', 'a': 'Бейдж «Проверено» означает, что мы проверили документы владельца и подтвердили, что объявление соответствует действительности.'},
          {'q': 'Могу ли я сохранить понравившиеся объявления?', 'a': 'Да! Нажмите на иконку сердца на любом объявлении, чтобы добавить его в избранное. Все сохраненные объявления будут доступны в вашем профиле.'},
        ],
      },
      {
        'category': 'Размещение объявлений',
        'items': [
          {'q': 'Как разместить объявление о сдаче жилья?', 'a': 'Войдите в свой аккаунт и нажмите кнопку «Разместить объявление». Заполните форму и добавьте качественные фотографии. После модерации (обычно 24 часа) объявление будет опубликовано.'},
          {'q': 'Сколько стоит размещение объявления?', 'a': 'Базовое размещение объявления бесплатно. Платные опции позволяют поднять объявление в топ или выделить его в результатах поиска.'},
        ],
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.white,
              leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => onNavigate('home')),
              title: const Text('FAQ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Часто задаваемые\nвопросы', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.2)),
                    const SizedBox(height: 4),
                    Text('Ответы на самые популярные вопросы', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 24),
                    ...faqData.map((section) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(section['category'] as String,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2563EB))),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            children: (section['items'] as List).map((item) => ExpansionTile(
                              title: Text(item['q'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              expandedCrossAxisAlignment: CrossAxisAlignment.start,
                              children: [Text(item['a'] as String, style: TextStyle(color: Colors.grey[700], fontSize: 13, height: 1.5))],
                            )).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    )),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF7C3AED)]),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text('Не нашли ответ?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          const Text('Свяжитесь с нашей службой поддержки', style: TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF2563EB)),
                            icon: const Icon(Icons.email_outlined, size: 18),
                            label: const Text('support@roommate.kz'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
