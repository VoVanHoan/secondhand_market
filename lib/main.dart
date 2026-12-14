import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom.dart';

import 'screens/home_page.dart';
import 'screens/search_page.dart';
import 'screens/chat_list_page.dart';
import 'screens/creat_listing_page.dart';
import 'screens/my_listings_page.dart';
import 'screens/profile_page.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';

import 'services/auth_service.dart';

// ==========================================
// 1. KHỞI TẠO ỨNG DỤNG
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SecondHandMarketApp());
}

// ==========================================
// 2. ROOT APPLICATION
// ==========================================

class SecondHandMarketApp extends StatelessWidget {
  const SecondHandMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SecondHand Market',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthFlow(),
    );
  }
}

// ==========================================
// 3. KIỂM TRA TRẠNG THÁI ĐĂNG NHẬP
// ==========================================

class AuthFlow extends StatefulWidget {
  const AuthFlow({super.key});

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  final AuthService _authService = AuthService();
  bool _isLoginPage = true;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return MainNavigation(onLogout: _authService.logout);
        }

        if (_isLoginPage) {
          return LoginPage(
            onGoToRegister: () {
              setState(() => _isLoginPage = false);
            },
          );
        }

        return RegisterPage(
          onGoToLogin: () {
            setState(() => _isLoginPage = true);
          },
        );
      },
    );
  }
}

// ==========================================
// 4. ĐIỀU HƯỚNG CÁC MÀN HÌNH CHÍNH
// ==========================================

class MainNavigation extends StatefulWidget {
  final VoidCallback onLogout;

  const MainNavigation({
    super.key,
    required this.onLogout,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  List<Widget> get _pages => [
        const HomePage(),
        const SearchPage(),
        const ChatListPage(),
        CreateListingPage(
          onListingCreated: () {
            setState(() {
              _currentIndex = 0;
            });
          },
        ),
        const MyListingsPage(),
        ProfilePage(onLogout: widget.onLogout),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
