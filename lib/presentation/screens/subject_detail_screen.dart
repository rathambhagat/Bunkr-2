import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_card.dart';

class SubjectDetailScreen extends ConsumerWidget {
  final String subjectId;

  const SubjectDetailScreen({super.key, required this.subjectId});

  Color _statusColor(double percentage, BunkrPalette palette) {
    if (percentage > 85) {
      return palette.safe;
    }
    if (percentage >= 75) {
      return palette.warning;
    }
    return palette.danger;
  }

  List<PieChartSectionData> _sections({
    required int total,
    required int attended,
    required Color color,
    required BunkrPalette palette,
  }) {
    if (total <= 0) {
      return <PieChartSectionData>[
        PieChartSectionData(
          value: 1,
          color: palette.glassBorder,
          radius: 20,
          showTitle: false,
        ),
      ];
    }
    final attendedValue = attended <= 0 ? 0.0001 : attended.toDouble();
    final missedValue =
        total - attended <= 0 ? 0.0001 : (total - attended).toDouble();
    return <PieChartSectionData>[
      PieChartSectionData(
        value: attendedValue,
        color: color,
        radius: 20,
        showTitle: false,
      ),
      PieChartSectionData(
        value: missedValue,
        color: palette.danger.withOpacity(0.30),
        radius: 20,
        showTitle: false,
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final subject = ref.watch(subjectByIdProvider(subjectId));

    if (subject == null) {
      return GlassBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: const Text('Subject')),
          body: Center(
            child: Text(
              'Subject not found.',
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
        ),
      );
    }

    final stats = ref.watch(subjectStatsProvider(subject.id));
    final percentage = (stats['percentage'] as double?) ?? 0;
    final total = (stats['total'] as int?) ?? 0;
    final attended = (stats['attended'] as int?) ?? 0;
    final needed75 = (stats['needed75'] as int?) ?? 0;
    final canBunk75 = (stats['canBunk75'] as int?) ?? 0;
    final needed60 = (stats['needed60'] as int?) ?? 0;
    final canBunk60 = (stats['canBunk60'] as int?) ?? 0;
    final color = _statusColor(percentage, palette);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(subject.name),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: <Widget>[
            GlassCard(
              padding: const EdgeInsets.all(20),
              glowColor: color,
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: 210,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        PieChart(
                          PieChartData(
                            startDegreeOffset: -90,
                            sectionsSpace: 3,
                            centerSpaceRadius: 68,
                            sections: _sections(
                              total: total,
                              attended: attended,
                              color: color,
                              palette: palette,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              '${percentage.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$attended / $total attended',
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _LegendDot(color: color, label: 'Attended'),
                      const SizedBox(width: 18),
                      _LegendDot(
                        color: palette.danger.withOpacity(0.45),
                        label: 'Missed',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: color.withOpacity(0.4)),
                    ),
                    child: Text(
                      subject.type.label,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 450.ms)
                .slideY(begin: 0.08, curve: Curves.easeOutCubic),
            const SizedBox(height: 18),
            _MetricCard(
              icon: Icons.report_rounded,
              title: 'Classes to attend for 75%',
              value: '$needed75',
              subtitle: needed75 > 0
                  ? 'Attend these to climb back to 75%'
                  : 'You are already above 75%',
              color: palette.safe,
            ),
            const SizedBox(height: 12),
            _MetricCard(
              icon: Icons.beach_access_rounded,
              title: 'Classes you can bunk',
              value: '$canBunk75',
              subtitle: canBunk75 > 0
                  ? 'You can safely miss these and stay above 75%'
                  : 'You cannot bunk any class right now',
              color: palette.danger,
            ),
            const SizedBox(height: 18),
            Text(
              '60% safety net',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MiniCard(
                    label: 'Attend for 60%',
                    value: '$needed60',
                    color: palette.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniCard(
                    label: 'Bunk at 60%',
                    value: '$canBunk60',
                    color: palette.safe,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Subject breakdown',
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Type',
                    value: subject.type.label,
                  ),
                  _InfoRow(
                    label: 'Total classes marked',
                    value: '$total',
                  ),
                  _InfoRow(
                    label: 'Attended',
                    value: '$attended',
                  ),
                  _InfoRow(
                    label: 'Bunked',
                    value: '${(stats['bunked'] as int?) ?? 0}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: palette.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      glowColor: color,
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: palette.textSecondary.withOpacity(0.8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
