import 'package:cloud_firestore/cloud_firestore.dart';

class Listing {
  final String id;
  final String image;
  final String title;
  final String district;
  final String university;
  final double distance;
  final int price;
  final String type;
  final int roommates;
  final double rating;
  final bool verified;
  final String description;
  final List<String> images;
  final Map<String, dynamic>? details;
  final Owner? owner;

  Listing({
    required this.id,
    required this.image,
    required this.title,
    required this.district,
    required this.university,
    required this.distance,
    required this.price,
    required this.type,
    required this.roommates,
    required this.rating,
    required this.verified,
    required this.description,
    List<String>? images,
    this.details,
    this.owner,
  }) : images = images ?? [];

  factory Listing.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Listing(
      id: doc.id,
      image: data['image'] as String? ?? '',
      title: data['title'] as String? ?? '',
      district: data['district'] as String? ?? '',
      university: data['university'] as String? ?? '',
      distance: (data['distance'] as num?)?.toDouble() ?? 0.0,
      price: (data['price'] as num?)?.toInt() ?? 0,
      type: data['type'] as String? ?? '',
      roommates: (data['roommates'] as num?)?.toInt() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      verified: data['verified'] as bool? ?? false,
      description: data['description'] as String? ?? '',
      images: List<String>.from(data['images'] as List? ?? []),
      details: data['details'] as Map<String, dynamic>?,
      owner: data['owner'] != null
          ? Owner.fromMap(data['owner'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'image': image,
      'title': title,
      'district': district,
      'university': university,
      'distance': distance,
      'price': price,
      'type': type,
      'roommates': roommates,
      'rating': rating,
      'verified': verified,
      'description': description,
      'images': images,
      if (details != null) 'details': details,
      if (owner != null) 'owner': owner!.toMap(),
    };
  }
}

class Owner {
  final String name;
  final String avatar;
  final double rating;
  final int listingsCount;
  final String memberSince;
  final bool verified;
  final String phone; // добавили телефон владельца

  Owner({
    required this.name,
    required this.avatar,
    required this.rating,
    required this.listingsCount,
    required this.memberSince,
    required this.verified,
    this.phone = '',
  });

  factory Owner.fromMap(Map<String, dynamic> map) {
    return Owner(
      name: map['name'] as String? ?? '',
      avatar: map['avatar'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      listingsCount: (map['listingsCount'] as num?)?.toInt() ?? 0,
      memberSince: map['memberSince'] as String? ?? '',
      verified: map['verified'] as bool? ?? false,
      phone: map['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'avatar': avatar,
      'rating': rating,
      'listingsCount': listingsCount,
      'memberSince': memberSince,
      'verified': verified,
      if (phone.isNotEmpty) 'phone': phone,
    };
  }
}

// ── Статичные данные ──────────────────────────────────────────
final List<Listing> allListings = [
  Listing(
    id: 'listing_1',
    image: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800',
    title: 'Уютная квартира рядом с КазНУ',
    district: 'Бостандыкский район',
    university: 'КазНУ',
    distance: 0.5,
    price: 120000,
    type: '2-комнатная',
    roommates: 1,
    rating: 4.8,
    verified: true,
    description: 'Просторная светлая квартира в 5 минутах ходьбы от КазНУ. Полностью меблирована, есть всё необходимое для комфортного проживания.',
    images: [
      'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800',
      'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800',
    ],
    details: {'area': 65, 'floor': 4, 'totalFloors': 9, 'rooms': 2, 'bathrooms': 1},
    owner: Owner(
      name: 'Айгерим С.',
      avatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
      rating: 4.9,
      listingsCount: 3,
      memberSince: '2022',
      verified: true,
      phone: '+7 777 111 2233',
    ),
  ),
  Listing(
    id: 'listing_2',
    image: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800',
    title: 'Комната для студентки KIMEP',
    district: 'Алмалинский район',
    university: 'KIMEP',
    distance: 0.3,
    price: 65000,
    type: 'Комната',
    roommates: 2,
    rating: 4.5,
    verified: true,
    description: 'Сдаётся комната в большой квартире для студентки. Тихий район, хорошие соседки.',
    images: ['https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800'],
    details: {'area': 18, 'floor': 2, 'totalFloors': 5, 'rooms': 1, 'bathrooms': 1},
    owner: Owner(
      name: 'Мадина Ж.',
      avatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
      rating: 4.7,
      listingsCount: 1,
      memberSince: '2023',
      verified: true,
      phone: '+7 701 234 5678',
    ),
  ),
  Listing(
    id: 'listing_3',
    image: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800',
    title: 'Студия у КБТУ',
    district: 'Медеуский район',
    university: 'КБТУ',
    distance: 1.2,
    price: 90000,
    type: 'Студия',
    roommates: 0,
    rating: 4.6,
    verified: false,
    description: 'Уютная студия для одного человека. Хорошая транспортная доступность, рядом с КБТУ.',
    images: ['https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800'],
    details: {'area': 35, 'floor': 7, 'totalFloors': 12, 'rooms': 1, 'bathrooms': 1},
    owner: Owner(
      name: 'Данияр А.',
      avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
      rating: 4.4,
      listingsCount: 2,
      memberSince: '2021',
      verified: false,
      phone: '+7 705 987 6543',
    ),
  ),
  Listing(
    id: 'listing_4',
    image: 'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800',
    title: '1-комнатная у Университета Сатпаева',
    district: 'Ауэзовский район',
    university: 'Университет Сатпаева',
    distance: 0.7,
    price: 80000,
    type: '1-комнатная',
    roommates: 1,
    rating: 4.3,
    verified: true,
    description: 'Хорошая квартира в тихом районе. 10 минут до университета на автобусе.',
    images: ['https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800'],
    details: {'area': 42, 'floor': 3, 'totalFloors': 9, 'rooms': 1, 'bathrooms': 1},
    owner: Owner(
      name: 'Нурлан К.',
      avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200',
      rating: 4.5,
      listingsCount: 4,
      memberSince: '2020',
      verified: true,
      phone: '+7 707 333 4455',
    ),
  ),
  Listing(
    id: 'listing_5',
    image: 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800',
    title: '3-комнатная для компании студентов КазНУ',
    district: 'Бостандыкский район',
    university: 'КазНУ',
    distance: 1.0,
    price: 180000,
    type: '3-комнатная',
    roommates: 3,
    rating: 4.7,
    verified: true,
    description: 'Большая квартира для группы студентов. Просторная гостиная, 3 отдельные комнаты.',
    images: ['https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800'],
    details: {'area': 90, 'floor': 5, 'totalFloors': 16, 'rooms': 3, 'bathrooms': 2},
    owner: Owner(
      name: 'Асель Т.',
      avatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200',
      rating: 4.8,
      listingsCount: 2,
      memberSince: '2021',
      verified: true,
      phone: '+7 777 555 6677',
    ),
  ),
  Listing(
    id: 'listing_6',
    image: 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800',
    title: 'Комната у SDU',
    district: 'Алатауский район',
    university: 'SDU',
    distance: 0.4,
    price: 55000,
    type: 'Комната',
    roommates: 1,
    rating: 4.2,
    verified: false,
    description: 'Недорогая комната для студента SDU. Всё необходимое есть, хозяева живут рядом.',
    images: ['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800'],
    details: {'area': 15, 'floor': 1, 'totalFloors': 4, 'rooms': 1, 'bathrooms': 1},
    owner: Owner(
      name: 'Болат М.',
      avatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
      rating: 4.3,
      listingsCount: 1,
      memberSince: '2023',
      verified: false,
      phone: '+7 702 888 9900',
    ),
  ),
];
