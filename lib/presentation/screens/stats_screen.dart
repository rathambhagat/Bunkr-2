import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/palette.dart';
import '../../data/models/enums.dart';
import '../../data/models/subject.dart';
import '../../domain/providers/app_providers.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_card.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  Color _barColor(double percentage, BunkrPalette palette) {
    if (percentage > 85) {
      return palette.safe;
    }
    if (percentage >= 75) {
      return palette.warning;
    }
    return palette.danger;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final subjects = ref.watch(subjectsProvider);

    return GlassBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
          children: <Widget>[
            Text(
              'Subject Stats',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Every class counts as 1 unit. Theory and labs are separate.',
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            if (subjects.isEmpty)
              GlassCard(
                child: Text(
                  'No subjects yet. Restart the app to load the timetable.',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 13,
                  ),
                ),
              )
            else
              ...subjects.asMap().entries.map((entry) {
                final index = entry.key;
                final subject = entry.value;
                final stats = ref.watch(subjectStatsProvider(subject.id));
                final percentage =
                    (stats['percentage'] as double?) ?? 0;
                final total = (stats['total'] as int?) ?? 0;
                final attended = (stats['attended'] as int?) ?? 0;
                final bunked = (stats['bunked'] as int?) ?? 0;
                final color = _barColor(percentage, palette);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    onTap: () => context.push('/subject/${subject.id}'),
                    padding: const EdgeInsets.all(16),
                    borderRadius: 20,
                    glowColor: color,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                subject.type.label,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                subject.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: color,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: (percentage / 100)
                                .clamp(0.0, 1.0)
                                .toDouble(),
                            minHeight: 8,
                            backgroundColor: palette.glassBorder,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Text(
                              'Attended $attended / $total',
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Bunked $bunked',
                              style: TextStyle(
                                color: palette.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: palette.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                    .animate(delay: (index * 45).ms)
                    .fadeIn(duration: 350.ms)
                    .slideX(begin: 0.05);
              }),
          ],
        ),
      ),
    );
  }
}
