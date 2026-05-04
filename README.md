# 🏠 RoomMate Almaty — Flutter App

Мобильное приложение для поиска жилья в Алматы для студентов и молодых специалистов.

## 🚀 Быстрый старт

### 1. Установи Flutter (если ещё нет)
```bash
# macOS
brew install --cask flutter

# Или скачай с https://flutter.dev/docs/get-started/install
```

Проверь установку:
```bash
flutter doctor
```

### 2. Установи зависимости
```bash
flutter pub get
```

### 3. Запусти приложение

**На эмуляторе/симуляторе:**
```bash
# Проверь доступные устройства
flutter devices

# Запусти
flutter run
```

**Горячая перезагрузка:** нажми `r` в терминале  
**Перезапуск:** нажми `R`

---

## 📱 Экраны приложения

| Экран | Описание |
|-------|----------|
| 🏠 Главная | Герой-секция, статистика, поиск, топ объявлений |
| 🔍 Поиск | Фильтры по района/университету/типу/цене |
| 🏢 Детали | Галерея, описание, удобства, отзывы, форма связи |
| 👤 Профиль | Данные пользователя, избранное, настройки |
| 🔑 Авторизация | Вход и регистрация |
| ❓ FAQ | Частые вопросы с аккордеоном |

## 🗂 Структура проекта

```
lib/
├── main.dart               — Точка входа, навигация, нижнее меню
├── models/
│   └── listing.dart        — Модель объявления + моковые данные
├── screens/
│   ├── home_screen.dart    — Главная страница
│   ├── search_screen.dart  — Поиск с фильтрами
│   ├── listing_detail_screen.dart — Детальная страница
│   ├── profile_screen.dart — Профиль пользователя
│   ├── auth_screen.dart    — Авторизация
│   └── faq_screen.dart     — FAQ
└── widgets/
    └── listing_card.dart   — Карточка объявления
```

## 🛠 Технологии

- **Flutter** 3.x
- **Dart** 3.x
- `cached_network_image` — кэширование изображений
- `google_fonts` — шрифт Inter
- `flutter_rating_bar` — рейтинг
- `shared_preferences` — локальное хранилище

## 📦 Сборка

```bash
# Android APK
flutter build apk --release

# iOS (только на macOS)
flutter build ios --release
```
