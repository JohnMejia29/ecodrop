import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/providers.dart';
import '../../theme/app_theme.dart';
 
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
 
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}
 
class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<HydrationProvider>().loadWeeklyData(userId);
      }
    });
  }
 
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, HydrationProvider>(
      builder: (ctx, auth, hydro, _) {
        final user = auth.user;
        final goalMl = user?.dailyGoalMl ?? 2000;
        final weekly = hydro.weeklyData;
 
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Historial',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: EcoDropTheme.textDark),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tu consumo de agua de los últimos 7 días',
                style:
                    TextStyle(color: EcoDropTheme.textMedium, fontSize: 13),
              ),
              const SizedBox(height: 24),
 
              // Tarjeta de gráfico semanal
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: EcoDropTheme.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Últimos 7 días',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: EcoDropTheme.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Meta diaria: ${(goalMl / 1000).toStringAsFixed(1)}L',
                      style: const TextStyle(
                          fontSize: 12, color: EcoDropTheme.textMedium),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: weekly.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : _WeeklyBarChart(
                              data: weekly,
                              goalMl: goalMl,
                            ),
                    ),
                  ],
                ),
              ),
 
              const SizedBox(height: 20),
 
              // Estadísticas de la semana
              _WeeklyStats(weekly: weekly, goalMl: goalMl),
 
              const SizedBox(height: 20),
 
              // Logs de hoy detallados
              const Text(
                'Registros de hoy',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: EcoDropTheme.textDark),
              ),
              const SizedBox(height: 12),
              if (hydro.todayLogs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EcoDropTheme.divider),
                  ),
                  child: const Center(
                    child: Text('No hay registros hoy',
                        style: TextStyle(color: EcoDropTheme.textMedium)),
                  ),
                )
              else
                ...hydro.todayLogs.reversed.map(
                  (log) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: EcoDropTheme.divider),
                    ),
                    child: Row(
                      children: [
                        const Text('💧', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${log.amountMl} ml',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: EcoDropTheme.textDark),
                              ),
                              Text(
                                _formatTime(log.timestamp),
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: EcoDropTheme.textMedium),
                              ),
                            ],
                          ),
                        ),
                        _SourceBadge(source: log.source),
                      ],
                    ),
                  ),
                ),
 
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
 
  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} · ${dt.day}/${dt.month}/${dt.year}';
  }
}
 
// ── Bar Chart ──────────────────────────────────────
 
class _WeeklyBarChart extends StatelessWidget {
  final Map<String, int> data;
  final int goalMl;
 
  const _WeeklyBarChart({required this.data, required this.goalMl});
 
  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxY = (goalMl * 1.3).toDouble();
 
    return BarChart(
      BarChartData(
        maxY: maxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: EcoDropTheme.textDark.withOpacity(0.9),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final ml = rod.toY.round();
              return BarTooltipItem(
                '${(ml / 1000).toStringAsFixed(2)}L',
                const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= entries.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    entries[value.toInt()].key,
                    style: const TextStyle(
                        fontSize: 10, color: EcoDropTheme.textMedium),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) => Text(
                '${(value / 1000).toStringAsFixed(1)}L',
                style: const TextStyle(
                    fontSize: 10, color: EcoDropTheme.textMedium),
              ),
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          drawHorizontalLine: true,
          horizontalInterval: goalMl / 4,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: EcoDropTheme.divider, strokeWidth: 1),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        // Línea de meta
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: goalMl.toDouble(),
              color: EcoDropTheme.primaryGreen.withOpacity(0.6),
              strokeWidth: 1.5,
              dashArray: [6, 4],
              label: HorizontalLineLabel(
                show: true,
                labelResolver: (_) => 'Meta',
                style: const TextStyle(
                    fontSize: 10, color: EcoDropTheme.primaryGreen),
              ),
            ),
          ],
        ),
        barGroups: List.generate(entries.length, (i) {
          final ml = entries[i].value.toDouble();
          final reachedGoal = ml >= goalMl;
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: ml,
                width: 22,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6)),
                color: reachedGoal
                    ? EcoDropTheme.primaryGreen
                    : EcoDropTheme.lightGreen.withOpacity(0.5),
              ),
            ],
          );
        }),
      ),
    );
  }
}
 
// ── Stats Cards ────────────────────────────────────
 
class _WeeklyStats extends StatelessWidget {
  final Map<String, int> weekly;
  final int goalMl;
 
  const _WeeklyStats({required this.weekly, required this.goalMl});
 
  @override
  Widget build(BuildContext context) {
    if (weekly.isEmpty) return const SizedBox();
 
    final values = weekly.values.toList();
    final avg = values.isEmpty
        ? 0
        : values.fold(0, (a, b) => a + b) ~/ values.length;
    final daysGoalMet =
        values.where((v) => v >= goalMl).length;
    final best = values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b);
 
    return Row(
      children: [
        _StatCard(
          label: 'Promedio',
          value: '${(avg / 1000).toStringAsFixed(1)}L',
          icon: '📊',
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Metas cumplidas',
          value: '$daysGoalMet/7 días',
          icon: '🎯',
          highlight: daysGoalMet >= 5,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Mejor día',
          value: '${(best / 1000).toStringAsFixed(1)}L',
          icon: '🏆',
        ),
      ],
    );
  }
}
 
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final bool highlight;
 
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });
 
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: highlight ? EcoDropTheme.backgroundGreen : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: highlight
                  ? EcoDropTheme.lightGreen.withOpacity(0.4)
                  : EcoDropTheme.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: highlight
                      ? EcoDropTheme.primaryGreen
                      : EcoDropTheme.textDark),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: EcoDropTheme.textMedium)),
          ],
        ),
      ),
    );
  }
}
 
class _SourceBadge extends StatelessWidget {
  final String source;
  const _SourceBadge({required this.source});
 
  @override
  Widget build(BuildContext context) {
    final label = source == 'bluetooth'
        ? '🔵 BT'
        : source == 'reminder'
            ? '🔔 alerta'
            : '✏️ manual';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: EcoDropTheme.backgroundGreen,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 11, color: EcoDropTheme.textMedium)),
    );
  }
}
 