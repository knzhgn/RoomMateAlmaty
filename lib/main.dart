import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/listing_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/firestore_demo_screen.dart';
import 'screens/add_listing_screen.dart';
import 'screens/splash_screen.dart';
import 'models/listing.dart';
import 'models/user.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseService().seedListings().catchError((_) {});
  FirebaseService().seedUsers().catchError((_) {});
  runApp(const RoommateAlmatyApp());
}

class RoommateAlmatyApp extends StatefulWidget {
  const RoommateAlmatyApp({super.key});

  @override
  State<RoommateAlmatyApp> createState() => _RoommateAlmatyAppState();
}

class _RoommateAlmatyAppState extends State<RoommateAlmatyApp> {
  bool _darkMode = false;

  void toggleTheme() => setState(() => _darkMode = !_darkMode);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoomMate Almaty',
      debugShowCheckedModeBanner: false,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: SplashScreen(
        onReady: () => const MainNavigator(),
        darkMode: _darkMode,
        onToggleTheme: toggleTheme,
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        primary: const Color(0xFF2563EB),
        secondary: const Color(0xFF7C3AED),
        brightness: brightness,
      ),
      textTheme: GoogleFonts.interTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ),
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class MainNavigator extends StatefulWidget {
  final bool darkMode;
  final VoidCallback onToggleTheme;
  const MainNavigator({super.key, this.darkMode = false, this.onToggleTheme = _noop});
  static void _noop() {}

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  String _currentPage = 'home';
  Listing? _selectedListing;
  AppUser? _currentUser;
  // Параметры фильтра переданные с главной
  String _searchDistrict = '';
  String _searchUniversity = '';

  @override
  void initState() {
    super.initState();
    fb_auth.FirebaseAuth.instance.authStateChanges().listen((fbUser) async {
      if (fbUser != null && _currentUser == null) {
        final appUser = await FirebaseService().getUser(fbUser.uid);
        if (appUser != null && mounted) setState(() => _currentUser = appUser);
      } else if (fbUser == null && _currentUser != null) {
        if (mounted) setState(() {
          _currentUser = null;
          _currentPage = 'home'; // после выхода → главная
        });
      }
    });
  }

  void navigate(String page, {Listing? listing, AppUser? user,
      String? district, String? university}) {
    setState(() {
      if (user != null) _currentUser = user;
      if (page == 'auth' && _currentUser != null) return; // уже залогинен
      const protectedPages = ['profile', 'add_listing'];
      if (protectedPages.contains(page) && _currentUser == null) {
        _currentPage = 'auth';
      } else {
        _currentPage = page;
      }
      if (listing != null) _selectedListing = listing;
      if (district != null) _searchDistrict = district;
      if (university != null) _searchUniversity = university;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;
    final showNavBar = !['auth', 'listing', 'faq', 'add_listing'].contains(_currentPage);

    switch (_currentPage) {
      case 'home':
        screen = HomeScreen(
          onNavigate: navigate,
          currentUser: _currentUser,
          darkMode: widget.darkMode,
          onToggleTheme: widget.onToggleTheme,
        );
        break;
      case 'search':
        screen = SearchScreen(
          onNavigate: navigate,
          currentUser: _currentUser,
          initialDistrict: _searchDistrict,
          initialUniversity: _searchUniversity,
        );
        _searchDistrict = '';
        _searchUniversity = '';
        break;
      case 'listing':
        screen = ListingDetailScreen(
          listing: _selectedListing ?? allListings[0],
          onNavigate: navigate,
          currentUser: _currentUser,
        );
        break;
      case 'profile':
        screen = ProfileScreen(
          onNavigate: navigate,
          user: _currentUser,
          darkMode: widget.darkMode,
          onToggleTheme: widget.onToggleTheme,
        );
        break;
      case 'auth':
        screen = AuthScreen(onNavigate: navigate);
        break;
      case 'faq':
        screen = FAQScreen(onNavigate: navigate);
        break;
      case 'firestore_demo':
        screen = FirestoreDemoScreen(onNavigate: navigate);
        break;
      case 'add_listing':
        screen = AddListingScreen(onNavigate: navigate, currentUser: _currentUser);
        break;
      default:
        screen = HomeScreen(onNavigate: navigate, currentUser: _currentUser);
    }

    if (!showNavBar) return screen;

    return Scaffold(
      body: screen,
      bottomNavigationBar: _BottomNav(
        currentPage: _currentPage,
        onNavigate: navigate,
        isLoggedIn: _currentUser != null,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final String currentPage;
  final Function(String, {Listing? listing, AppUser? user, String? district, String? university}) onNavigate;
  final bool isLoggedIn;

  const _BottomNav({required this.currentPage, required this.onNavigate, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: _pageIndex(currentPage),
      onDestinationSelected: (i) {
        const pages = ['home', 'search', 'profile'];
        onNavigate(pages[i]);
      },
      destinations: [
        const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Главная'),
        const NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search), label: 'Поиск'),
        NavigationDestination(
          icon: Icon(isLoggedIn ? Icons.person_outline : Icons.login_outlined),
          selectedIcon: Icon(isLoggedIn ? Icons.person : Icons.login),
          label: isLoggedIn ? 'Профиль' : 'Войти',
        ),
      ],
    );
  }

  int _pageIndex(String page) {
    switch (page) {
      case 'search': return 1;
      case 'profile': return 2;
      default: return 0;
    }
  }
}
