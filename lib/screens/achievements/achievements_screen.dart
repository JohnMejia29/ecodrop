import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
 
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});
 
  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}
 
class _AchievementsScreenState extends State<AchievementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
 
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<AchievementsProvider>().loadAchievements(userId);
      }
    });
  }
 
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, AchievementsProvider>(
      builder: (ctx, auth, achieves, _) {
        final user = auth.user;
        final hydro = context.read<HydrationProvider>();
 
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Logros',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: EcoDropTheme.textDark),
              ),
              const SizedBox(height: 16),
 
              // Resumen de eco-impacto
              _EcoImpactCard(
                totalMl: hydro.totalMlToday,
                bottlesSaved: hydro.bottlesSaved(),
                points: achieves.totalPoints,
                unlockedCount: achieves.unlocked.length,
              ),
 
              const SizedBox(height: 24),
 
              // Tabs
              Container(
                decoration: BoxDecoration(
                  color: EcoDropTheme.backgroundGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: EcoDropTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: EcoDropTheme.textMedium,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: 'Desbloqueados (${achieves.unlocked.length})'),
                    Tab(text: 'En progreso (${achieves.locked.length})'),
                  ],
                ),
              ),
 
              const SizedBox(height: 16),
 
              SizedBox(
                height: 400,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Desbloqueados
                    achieves.unlocked.isEmpty
                        ? const _EmptyAchievements(
                            message:
                                'Aún no desbloqueaste logros\n¡Empieza a hidratarte! 💧')
                        : ListView.separated(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: achieves.unlocked.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (ctx, i) => _AchievementTile(
                              achievement: achieves.unlocked[i],
                              unlocked: true,
                            ),
                          ),
 
                    // En progreso
                    achieves.locked.isEmpty
                        ? const _EmptyAchievements(
                            message:
                                '¡Completaste todos los logros! 🏆')
                        : ListView.separated(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: achieves.locked.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (ctx, i) => _AchievementTile(
                              achievement: achieves.locked[i],
                              unlocked: false,
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
 
// ── Eco Impact Card ───────────────────────────────
 
class _EcoImpactCard extends StatelessWidget {
  final int totalMl;
  final int bottlesSaved;
  final int points;
  final int unlockedCount;
 
  const _EcoImpactCard({
    required this.totalMl,
    required this.bottlesSaved,
    required this.points,
    required this.unlockedCount,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EcoDropTheme.primaryGreen, EcoDropTheme.darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🌍 Tu impacto eco',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ImpactStat(
                value: '$bottlesSaved',
                label: 'botellas\nahorradas',
                icon: '♻️',
              ),
              const _Divider(),
              _ImpactStat(
                value: '$points',
                label: 'puntos\necológicos',
                icon: '🌿',
              ),
              const _Divider(),
              _ImpactStat(
                value: '$unlockedCount',
                label: 'logros\nobtenidos',
                icon: '🏆',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
 
class _ImpactStat extends StatelessWidget {
  final String value;
  final String label;
  final String icon;
 
  const _ImpactStat(
      {required this.value, required this.label, required this.icon});
 
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      );
}
 
class _Divider extends StatelessWidget {
  const _Divider();
 
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 60,
        color: Colors.white24,
        margin: const EdgeInsets.symmetric(horizontal: 8),
      );
}
 
// ── Achievement Tile ──────────────────────────────
 
class _AchievementTile extends StatelessWidget {
  final Achievement achievement;
  final bool unlocked;
 
  const _AchievementTile(
      {required this.achievement, required this.unlocked});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unlocked ? EcoDropTheme.backgroundGreen : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked
              ? EcoDropTheme.lightGreen.withOpacity(0.4)
              : EcoDropTheme.divider,
        ),
      ),
      child: Row(
        children: [
          // Icono
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: unlocked
                  ? EcoDropTheme.primaryGreen.withOpacity(0.15)
                  : EcoDropTheme.divider.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: TextStyle(
                    fontSize: 24,
                    color: unlocked ? null : null),
              ),
            ),
          ),
          const SizedBox(width: 14),
 
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        achievement.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: unlocked
                              ? EcoDropTheme.textDark
                              : EcoDropTheme.textMedium,
                        ),
                      ),
                    ),
                    if (unlocked)
                      const Icon(Icons.verified,
                          color: EcoDropTheme.primaryGreen, size: 18),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  style: const TextStyle(
                      fontSize: 12, color: EcoDropTheme.textMedium),
                ),
                if (!unlocked) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearPercentIndicator(
                          lineHeight: 6,
                          percent: achievement.progressPercent,
                          progressColor: EcoDropTheme.primaryGreen,
                          backgroundColor:
                              EcoDropTheme.divider,
                          barRadius: const Radius.circular(3),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${achievement.currentProgress}/${achievement.targetValue}',
                        style: const TextStyle(
                            fontSize: 11,
                            color: EcoDropTheme.textMedium),
                      ),
                    ],
                  ),
                ],
                if (unlocked && achievement.unlockedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Desbloqueado el ${_formatDate(achievement.unlockedAt!)}',
                    style: const TextStyle(
                        fontSize: 11, color: EcoDropTheme.textLight),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
 
  String _formatDate(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year}';
}
 
class _EmptyAchievements extends StatelessWidget {
  final String message;
  const _EmptyAchievements({required this.message});
 
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 15, color: EcoDropTheme.textMedium, height: 1.5),
          ),
        ),
      );
}
 