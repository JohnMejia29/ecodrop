import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/providers.dart';
import 'services/notification_service.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/map/map_screen.dart';
import 'screens/achievements/achievements_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const EcoDropApp());
}

class EcoDropApp extends StatelessWidget {
  const EcoDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HydrationProvider()),
        ChangeNotifierProvider(create: (_) => AchievementsProvider()),
      ],
      child: MaterialApp(
        title: 'EcoDrop',
        debugShowCheckedModeBanner: false,
        theme: EcoDropTheme.theme,
        home: const _AppGate(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const HomeShell(),
        },
      ),
    );
  }
}

// ── App Gate: decide si mostrar login o home ──────

class _AppGate extends StatefulWidget {
  const _AppGate();

  @override
  State<_AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<_AppGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AuthProvider>().tryAutoLogin();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (ctx, auth, _) {
        if (auth.loading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('💧', style: TextStyle(fontSize: 60)),
                  SizedBox(height: 16),
                  Text(
                    'EcoDrop',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: EcoDropTheme.textDark,
                    ),
                  ),
                  SizedBox(height: 24),
                  CircularProgressIndicator(color: EcoDropTheme.primaryGreen),
                ],
              ),
            ),
          );
        }

        return auth.isLoggedIn ? const HomeShell() : const LoginScreen();
      },
    );
  }
}

// ── Home Shell con Bottom Navigation ─────────────

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const HistoryScreen(),
    const MapScreen(),
    const AchievementsScreen(),
  ];

  final List<String> _titles = ['EcoDrop', 'Historial', 'Mapa eco', 'Logros'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (_currentIndex == 0)
              const Text('💧', style: TextStyle(fontSize: 20)),
            if (_currentIndex == 0) const SizedBox(width: 6),
            Text(_titles[_currentIndex]),
          ],
        ),
        actions: [
          if (_currentIndex == 0) ...[
            // Botón de perfil
            Consumer<AuthProvider>(
              builder: (_, auth, __) => GestureDetector(
                onTap: () => _showProfileSheet(context, auth),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: EcoDropTheme.backgroundGreen,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: EcoDropTheme.divider),
                  ),
                  child: Center(
                    child: Text(
                      (auth.user?.name.isNotEmpty == true)
                          ? auth.user!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: EcoDropTheme.primaryGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.water_drop_outlined),
            activeIcon: Icon(Icons.water_drop),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_outlined),
            activeIcon: Icon(Icons.emoji_events),
            label: 'Logros',
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProfileSheet(auth: auth),
    );
  }
}

// ── Profile Sheet ─────────────────────────────────

class _ProfileSheet extends StatelessWidget {
  final AuthProvider auth;
  const _ProfileSheet({required this.auth});

  @override
  Widget build(BuildContext context) {
    final user = auth.user!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: EcoDropTheme.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Avatar
          CircleAvatar(
            radius: 32,
            backgroundColor: EcoDropTheme.backgroundGreen,
            child: Text(
              user.name[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: EcoDropTheme.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: EcoDropTheme.textDark,
            ),
          ),
          Text(
            user.email,
            style: const TextStyle(
              color: EcoDropTheme.textMedium,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),

          // Stats rápidos
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: EcoDropTheme.backgroundGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ProfileStat(label: 'Edad', value: '${user.age} años'),
                _ProfileStat(label: 'Peso', value: '${user.weight.round()} kg'),
                _ProfileStat(
                  label: 'Meta/día',
                  value: '${(user.dailyGoalMl / 1000).toStringAsFixed(1)}L',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Botón de logout
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: Colors.red, size: 18),
              label: const Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                Navigator.pop(context);
                context.read<HydrationProvider>().reset();
                await auth.logout();
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: EcoDropTheme.textDark,
        ),
      ),
      Text(
        label,
        style: const TextStyle(fontSize: 11, color: EcoDropTheme.textMedium),
      ),
    ],
  );
}
