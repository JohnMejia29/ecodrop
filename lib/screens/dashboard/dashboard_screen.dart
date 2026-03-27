import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../providers/providers.dart';
import '../../theme/app_theme.dart';
 
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
 
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}
 
class _DashboardScreenState extends State<DashboardScreen> {
  final List<int> _quickAmounts = [150, 250, 350, 500];
 
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }
 
  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<HydrationProvider>().loadTodayData(user.id!);
    await context.read<HydrationProvider>().loadWeeklyData(user.id!);
  }
 
  Future<void> _addWater(int ml) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
 
    final hydro = context.read<HydrationProvider>();
    await hydro.addWater(user.id!, ml);
 
    // Verificar logros
    final totalLogs =
        await _getTotalLogs(user.id!);
    final totalMl = await _getTotalMl(user.id!);
    final bottles = hydro.bottlesSaved();
 
    if (mounted) {
      await context.read<AchievementsProvider>().checkAndUpdate(
            user.id!,
            totalLogs: totalLogs,
            totalMl: totalMl,
            streak: 1, // simplificado
            bottlesSaved: bottles,
          );
    }
  }
 
  Future<int> _getTotalLogs(int userId) async {
    return await DatabaseService.getTotalLogsCount(userId);
  }
 
  Future<int> _getTotalMl(int userId) async {
    return await DatabaseService.getTotalMlAllTime(userId);
  }
 
  void _showCustomAmountDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cantidad personalizada'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
              labelText: 'Mililitros (ml)', suffixText: 'ml'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final ml = int.tryParse(ctrl.text);
              if (ml != null && ml > 0) {
                Navigator.pop(ctx);
                _addWater(ml);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
 
  String _getMotivationalMessage(double percent) {
    if (percent == 0) return '¡Empieza tu día hidratándote! 💧';
    if (percent < 0.3) return '¡Buen comienzo! Sigue así 🌱';
    if (percent < 0.6) return '¡Vas a mitad de camino! 💪';
    if (percent < 0.9) return '¡Casi llegas! Un esfuerzo más 🎯';
    if (percent < 1.0) return '¡Falta poco para tu meta! 🔥';
    return '¡Meta cumplida! Eres un eco-héroe 🌍';
  }
 
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, HydrationProvider>(
      builder: (ctx, auth, hydro, _) {
        final user = auth.user;
        if (user == null) return const SizedBox();
 
        final progress = hydro.progressPercent(user.dailyGoalMl);
        final totalMl = hydro.totalMlToday;
        final goalMl = user.dailyGoalMl;
 
        return RefreshIndicator(
          color: EcoDropTheme.primaryGreen,
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¡Hola, ${user.name.split(' ').first}! 👋',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: EcoDropTheme.textDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _today(),
                          style: const TextStyle(
                              color: EcoDropTheme.textMedium, fontSize: 13),
                        ),
                      ],
                    ),
                    // Eco points badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: EcoDropTheme.backgroundGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: EcoDropTheme.divider),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('♻️',
                              style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            '${hydro.bottlesSaved()} ahorradas',
                            style: const TextStyle(
                                fontSize: 12,
                                color: EcoDropTheme.primaryGreen,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
 
                const SizedBox(height: 28),
 
                // Círculo principal de progreso
                Center(
                  child: CircularPercentIndicator(
                    radius: 110,
                    lineWidth: 14,
                    percent: progress,
                    animation: true,
                    animationDuration: 800,
                    circularStrokeCap: CircularStrokeCap.round,
                    progressColor: EcoDropTheme.primaryGreen,
                    backgroundColor: EcoDropTheme.backgroundGreen,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(totalMl / 1000).toStringAsFixed(2)}L',
                          style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: EcoDropTheme.textDark,
                              letterSpacing: -1),
                        ),
                        Text(
                          'de ${(goalMl / 1000).toStringAsFixed(1)}L',
                          style: const TextStyle(
                              fontSize: 14, color: EcoDropTheme.textMedium),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: EcoDropTheme.backgroundGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: EcoDropTheme.primaryGreen),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
 
                const SizedBox(height: 16),
 
                // Mensaje motivacional
                Center(
                  child: Text(
                    _getMotivationalMessage(progress),
                    style: const TextStyle(
                        fontSize: 14, color: EcoDropTheme.textMedium),
                    textAlign: TextAlign.center,
                  ),
                ),
 
                const SizedBox(height: 28),
 
                // Botones rápidos
                const Text(
                  'Registrar consumo',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: EcoDropTheme.textDark),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ..._quickAmounts.map(
                      (ml) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _QuickAddButton(
                            label: ml >= 1000
                                ? '${ml / 1000}L'
                                : '${ml}ml',
                            onTap: () => _addWater(ml),
                          ),
                        ),
                      ),
                    ),
                    _QuickAddButton(
                      label: '✏️',
                      onTap: _showCustomAmountDialog,
                      isCustom: true,
                    ),
                  ],
                ),
 
                const SizedBox(height: 28),
 
                // Historial del día
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Hoy',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: EcoDropTheme.textDark),
                    ),
                    Text(
                      '${hydro.todayLogs.length} registros',
                      style: const TextStyle(
                          fontSize: 13, color: EcoDropTheme.textMedium),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (hydro.todayLogs.isEmpty)
                  _EmptyState()
                else
                  ...hydro.todayLogs.reversed
                      .take(5)
                      .map((log) => _LogTile(log: log)),
 
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
 
  String _today() {
    final days = [
      'lunes', 'martes', 'miércoles', 'jueves',
      'viernes', 'sábado', 'domingo'
    ];
    final months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} de ${months[now.month - 1]}';
  }
}
 
class _QuickAddButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isCustom;
 
  const _QuickAddButton(
      {required this.label,
      required this.onTap,
      this.isCustom = false});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: isCustom ? Colors.white : EcoDropTheme.primaryGreen,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isCustom
                  ? EcoDropTheme.divider
                  : EcoDropTheme.primaryGreen),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isCustom ? EcoDropTheme.textMedium : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
 
class _LogTile extends StatelessWidget {
  final dynamic log;
  const _LogTile({required this.log});
 
  @override
  Widget build(BuildContext context) {
    final time =
        '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcoDropTheme.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: EcoDropTheme.backgroundGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
                child: Text('💧', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${log.amountMl} ml',
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: EcoDropTheme.textDark),
            ),
          ),
          Text(time,
              style: const TextStyle(
                  fontSize: 13, color: EcoDropTheme.textMedium)),
        ],
      ),
    );
  }
}
 
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcoDropTheme.divider),
      ),
      child: const Column(
        children: [
          Text('💧', style: TextStyle(fontSize: 36)),
          SizedBox(height: 8),
          Text(
            'Aún no registraste agua hoy',
            style: TextStyle(
                fontWeight: FontWeight.w500, color: EcoDropTheme.textDark),
          ),
          SizedBox(height: 4),
          Text(
            'Usa los botones de arriba para empezar',
            style:
                TextStyle(fontSize: 13, color: EcoDropTheme.textMedium),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
 
// ignore import for simplicity
class DatabaseService {
  static getTotalLogsCount(int userId) {}
  static getTotalMlAllTime(int userId) {}
}