import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stretchnow/features/history/history_view_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const _completeGreen = Color(0xFF22C55E);
  static const _weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

  Future<void> _onToggleDay(
    HistoryViewModel viewModel,
    DateTime date,
  ) async {
    await viewModel.toggleDay(date);
    unawaited(HapticFeedback.selectionClick().catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Consumer<HistoryViewModel>(
        builder: (context, viewModel, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: RefreshIndicator(
                onRefresh: () async => viewModel.loadHistoryData(),
                child: ListView(
                  padding: const EdgeInsets.all(24.0),
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 4),
                        child: Text(
                          'History',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Stats row
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Current\nStreak',
                            value: '${viewModel.currentStreak}',
                            icon: Icons.local_fire_department_rounded,
                            iconColor: const Color(0xFFEA580C),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: 'Longest\nStreak',
                            value: '${viewModel.longestStreak}',
                            icon: Icons.emoji_events_rounded,
                            iconColor: const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: 'Routines\nDone',
                            value: '${viewModel.totalRoutines}',
                            icon: Icons.fitness_center_rounded,
                            iconColor: const Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Interactive Exercise Calendar
                    _ExerciseCalendarCard(
                      viewModel: viewModel,
                      onToggleDay: (d) => _onToggleDay(viewModel, d),
                    ),

                    const SizedBox(height: 22),

                    Text(
                      'Recent Activity',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (viewModel.historyEntries.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.self_improvement_outlined,
                                size: 48,
                                color: colorScheme.outlineVariant,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No routine history yet.\nStart the routine or tap any calendar day to tick your progress!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...viewModel.historyEntries.map((entry) {
                        final isComplete = entry.completed >= entry.goal;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colorScheme.outlineVariant
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isComplete
                                      ? _completeGreen.withValues(alpha: 0.15)
                                      : colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isComplete
                                      ? Icons.check_rounded
                                      : Icons.radio_button_unchecked,
                                  color: isComplete
                                      ? _completeGreen
                                      : colorScheme.outline,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      viewModel.formatDisplayDate(entry.date),
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (entry.exercisesDone > 0 ||
                                        entry.tierLabel != null)
                                      Text(
                                        [
                                          if (entry.tierLabel != null)
                                            entry.tierLabel!,
                                          if (entry.exercisesDone > 0)
                                            '${entry.exercisesDone}/12 moves',
                                        ].join(' · '),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isComplete
                                      ? _completeGreen.withValues(alpha: 0.12)
                                      : colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${entry.completed}/${entry.goal}',
                                  style: TextStyle(
                                    color: isComplete
                                        ? _completeGreen
                                        : colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ExerciseCalendarCard extends StatelessWidget {
  final HistoryViewModel viewModel;
  final ValueChanged<DateTime> onToggleDay;

  const _ExerciseCalendarCard({
    required this.viewModel,
    required this.onToggleDay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cells = viewModel.calendarGridDays;
    final tickedCount = viewModel.tickedDaysInFocusedMonth;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      viewModel.focusedMonthLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap a day to tick/untick · $tickedCount ticked',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!viewModel.isCurrentMonth)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: TextButton(
                    onPressed: viewModel.goToCurrentMonth,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Today'),
                  ),
                ),
              IconButton(
                onPressed: viewModel.previousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Previous month',
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed:
                    viewModel.canGoToNextMonth ? viewModel.nextMonth : null,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Next month',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: HistoryScreen._weekdays
                .map(
                  (w) => Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.80,
            ),
            itemCount: cells.length,
            itemBuilder: (context, index) {
              final date = cells[index];
              if (date == null) return const SizedBox.shrink();

              return _CalendarDayCell(
                key: ValueKey('calendar_day_${date.year}_${date.month}_${date.day}'),
                date: date,
                isToday: viewModel.isToday(date),
                isFuture: viewModel.isFutureDay(date),
                isTicked: viewModel.isDayTicked(date),
                isPartial: viewModel.isDayPartial(date),
                onTap: viewModel.isFutureDay(date)
                    ? null
                    : () => onToggleDay(date),
              );
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _CalendarLegendItem(
                indicator: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: HistoryScreen._completeGreen.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: HistoryScreen._completeGreen),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 10,
                    color: HistoryScreen._completeGreen,
                  ),
                ),
                label: 'Ticked',
              ),
              _CalendarLegendItem(
                indicator: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: colorScheme.primary),
                  ),
                  child: Center(
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                label: 'Partial',
              ),
              _CalendarLegendItem(
                indicator: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: colorScheme.primary, width: 1.6),
                  ),
                ),
                label: 'Today',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool isFuture;
  final bool isTicked;
  final bool isPartial;
  final VoidCallback? onTap;

  const _CalendarDayCell({
    super.key,
    required this.date,
    required this.isToday,
    required this.isFuture,
    required this.isTicked,
    required this.isPartial,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const green = HistoryScreen._completeGreen;

    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (isFuture) {
      bgColor = Colors.transparent;
      borderColor = colorScheme.outlineVariant.withValues(alpha: 0.18);
      textColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.35);
    } else if (isTicked) {
      bgColor = green.withValues(alpha: 0.18);
      borderColor = isToday ? colorScheme.primary : green;
      textColor = colorScheme.onSurface;
    } else if (isPartial) {
      bgColor = colorScheme.primary.withValues(alpha: 0.10);
      borderColor = colorScheme.primary;
      textColor = colorScheme.onSurface;
    } else if (isToday) {
      bgColor = colorScheme.primary.withValues(alpha: 0.06);
      borderColor = colorScheme.primary;
      textColor = colorScheme.primary;
    } else {
      bgColor = colorScheme.surface.withValues(alpha: 0.55);
      borderColor = colorScheme.outlineVariant.withValues(alpha: 0.35);
      textColor = colorScheme.onSurface;
    }

    return Semantics(
      label: '${date.year}-${date.month}-${date.day}',
      checked: isTicked,
      button: !isFuture,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(
            color: borderColor,
            width: isToday || isTicked ? 1.5 : 1.0,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.0,
                        fontWeight: (isToday || isTicked)
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (isTicked)
                      const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: green,
                      )
                    else if (isPartial)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 13),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarLegendItem extends StatelessWidget {
  final Widget indicator;
  final String label;

  const _CalendarLegendItem({
    required this.indicator,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
