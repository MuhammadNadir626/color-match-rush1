
import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../screens/home/home_screen.dart';
import '../screens/play/play_screen.dart';
import '../screens/modes/modes_screen.dart';
import '../screens/rank/rank_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../widgets/game_top_bar.dart';
import '../widgets/bottom_navigation.dart';

class ColorMatchRushApp extends StatelessWidget {
  const ColorMatchRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Color Match Rush',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Arial',
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// SPLASH SCREEN

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.05,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MainNavigationScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080D25),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Color(0xFF20245A),
              Color(0xFF111735),
              Color(0xFF080D25),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 210,
                    height: 210,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(35),
                      border: Border.all(
                        color: const Color(0xFF20DDF5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF20DDF5)
                              .withOpacity(0.35),
                          blurRadius: 35,
                          spreadRadius: 5,
                        ),
                        BoxShadow(
                          color: const Color(0xFFFF3F91)
                              .withOpacity(0.20),
                          blurRadius: 50,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(27),
                      child: Image.asset(
                        'assets/icon/app_icon.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              FadeTransition(
                opacity: _fadeAnimation,
                child: const Column(
                  children: [
                    Text(
                      'COLOR MATCH',
                      style: TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        color: Color(0xFF20DDF5),
                        shadows: [
                          Shadow(
                            color: Color(0xFF20DDF5),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'R U S H',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8,
                        color: Color(0xFFFF3F91),
                        shadows: [
                          Shadow(
                            color: Color(0xFFFF3F91),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              const SizedBox(
                width: 38,
                height: 38,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color(0xFF20DDF5),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'GET READY TO PLAY',
                style: TextStyle(
                  color: Color(0xFF8C9ABF),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),

              const SizedBox(height: 35),
            ],
          ),
        ),
      ),
    );
  }
}

// MAIN NAVIGATION SCREEN

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int selectedTab = 0;
  int homeRefreshKey = 0;
  int topBarRefreshKey = 0;

  void _onTabSelected(int index) {
    setState(() {
      if (index == 0) {
        homeRefreshKey++;
      }

      topBarRefreshKey++;
      selectedTab = index;
    });
  }

  void _openProfile() {
    setState(() {
      topBarRefreshKey++;
      selectedTab = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        key: ValueKey('home_$homeRefreshKey'),
      ),
      const PlayScreen(),
      const ModesScreen(),
      const RankScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            GameTopBar(
              key: ValueKey('topbar_$topBarRefreshKey'),
              onProfileTap: _openProfile,
            ),
            Expanded(
              child: IndexedStack(
                index: selectedTab,
                children: screens,
              ),
            ),
            GameBottomNavigation(
              selectedIndex: selectedTab,
              onTap: _onTabSelected,
            ),
          ],
        ),
      ),
    );
  }
}
