import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/exercise_page.dart';
import 'pages/steps_page.dart';
import 'pages/water_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/nutrition_page.dart';
import 'pages/sleep_page.dart';
import 'providers.dart';
import 'theme.dart';
import 'auth.dart';
import 'pages/login_page.dart';
import 'pages/settings_page.dart';
import 'pages/welcome_page.dart';
import 'config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize backend base URL or Supabase (if provided)
  AppConfig.initialize(
    baseUrl: const String.fromEnvironment('BACKEND_BASE_URL', defaultValue: 'http://localhost:3000'),
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL', defaultValue: ''),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: ''),
  );
  runApp(const HealthFitnessApp());
}

class HealthFitnessApp extends StatelessWidget {
  const HealthFitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel()..load()),
        ChangeNotifierProvider(create: (_) => StepsModel()..initialize()),
        ChangeNotifierProvider(create: (_) => WaterModel()..load()),
        ChangeNotifierProvider(create: (_) => ExerciseModel()..load()),
        ChangeNotifierProvider(create: (_) => NutritionModel()),
        ChangeNotifierProvider(create: (_) => SleepModel()),
      ],
      child: MaterialApp(
        title: 'Health & Fitness Tracker',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    if (!auth.isLoggedIn) return const LoginPage();
    // After login, show welcome screen first
    return const WelcomeAfterLogin();
  }
}

class WelcomeAfterLogin extends StatefulWidget {
  const WelcomeAfterLogin({super.key});
  @override
  State<WelcomeAfterLogin> createState() => _WelcomeAfterLoginState();
}

class _WelcomeAfterLoginState extends State<WelcomeAfterLogin> {
  bool _showWelcome = true;
  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return WillPopScope(
        onWillPop: () async => false,
        child: Navigator(
          pages: const [
            MaterialPage(child: WelcomePage()),
          ],
          onPopPage: (route, result) {
            setState(() => _showWelcome = false);
            return route.didPop(result);
          },
        ),
      );
    }
    return const HomePage();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthModel?>()?.email;
    final pages = const [
      DashboardPage(),
      StepsPage(),
      WaterPage(),
      ExercisePage(),
      NutritionPage(),
      SleepPage(),
    ];

    return GradientScaffold(
      title: 'Health & Fitness Tracker',
      actions: [
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
        ),
        IconButton(
          tooltip: 'Logout',
          icon: const Icon(Icons.logout),
          onPressed: () => context.read<AuthModel>().logout(),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (email != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white12,
                    child: Text(
                      email.isNotEmpty ? email[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Signed in as: $email', style: const TextStyle(color: Colors.white70))),
                ],
              ),
            ),
          Expanded(child: IndexedStack(index: _currentIndex, children: pages)),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        index: _currentIndex,
        onChanged: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    return NavigationBar(
        selectedIndex: index,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.directions_walk), label: 'Steps'),
          NavigationDestination(icon: Icon(Icons.water_drop), label: 'Water'),
          NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Exercise'),
          NavigationDestination(icon: Icon(Icons.restaurant), label: 'Nutrition'),
          NavigationDestination(icon: Icon(Icons.bedtime), label: 'Sleep'),
        ],
        onDestinationSelected: onChanged,
      );
  }
}

class AppTheme {
  static const Color seed = Color(0xFFFF4500); // orangered

  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        appBarTheme: const AppBarTheme(centerTitle: true),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );

  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
}

