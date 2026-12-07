import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stretchnow/core/constants/app_constants.dart';
import 'package:stretchnow/core/models/stretch_model.dart';
import 'package:stretchnow/core/services/storage_service.dart';
import 'package:stretchnow/features/home/home_view_model.dart';

class HistoryEntry {
  final String date;
  final int completed;
  final int goal;
  final int exercisesDone;
  final String? tierLabel;

  HistoryEntry({
    required this.date,
    required this.completed,
    required this.goal,
    this.exercisesDone = 0,
    this.tierLabel,
  });

  bool get isTicked => completed > 0;
}

class HistoryViewModel extends ChangeNotifier {
  static final RegExp _dateKeyRegExp = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  final StorageService _storageService;
  final DateTime Function() _clock;
  late DateTime _focusedMonth;

  HistoryViewModel(
    this._storageService, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    final now = _clock();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _storageService.addListener(_onStorageChanged);
    loadHistoryData();
  }

  int _currentStreak = 0;
  int get currentStreak => _currentStreak;

  int _longestStreak = 0;
  int get longestStreak => _longestStreak;

  int _totalRoutines = 0;
  int get totalRoutines => _totalRoutines;

  int _dailyGoal = 1;
  int get dailyGoal => _dailyGoal;

  DateTime get focusedMonth => _focusedMonth;

  DateTime get _today => _clock();
  DateTime get _todayUtc => DateTime.utc(_today.year, _today.month, _today.day);

  bool get isCurrentMonth =>
      _focusedMonth.year == _today.year && _focusedMonth.month == _today.month;

  bool get canGoToNextMonth => !isCurrentMonth;

  String get focusedMonthLabel => DateFormat('MMMM yyyy').format(_focusedMonth);

  final Map<String, HistoryEntry> _entriesByDate = {};
  final List<HistoryEntry> _historyEntries = [];
  List<HistoryEntry> get historyEntries => _historyEntries;

  void _onStorageChanged() => loadHistoryData();

  void previousMonth() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
    notifyListeners();
  }

  void nextMonth() {
    if (!canGoToNextMonth) return;
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    notifyListeners();
  }

  void goToCurrentMonth() {
    if (isCurrentMonth) return;
    _focusedMonth = DateTime(_today.year, _today.month, 1);
    notifyListeners();
  }

  /// Sunday-leading 7-column calendar cells for [focusedMonth].
  List<DateTime?> get calendarGridDays {
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final leadingBlanks = firstDay.weekday % 7;
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    return [
      ...List<DateTime?>.filled(leadingBlanks, null),
      ...List<DateTime?>.generate(
        daysInMonth,
        (i) => DateTime(_focusedMonth.year, _focusedMonth.month, i + 1),
      ),
    ];
  }

  int get tickedDaysInFocusedMonth {
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    var count = 0;
    for (var day = 1; day <= daysInMonth; day++) {
      if (isDayTicked(DateTime(_focusedMonth.year, _focusedMonth.month, day))) {
        count++;
      }
    }
    return count;
  }

  HistoryEntry entryForDate(DateTime date) {
    final dateStr = HomeViewModel.todayDateStr(date);
    return _entriesByDate[dateStr] ??
        HistoryEntry(date: dateStr, completed: 0, goal: _dailyGoal);
  }

  bool isDayTicked(DateTime date) => entryForDate(date).isTicked;

  bool isDayPartial(DateTime date) {
    final entry = entryForDate(date);
    return !entry.isTicked && entry.exercisesDone > 0;
  }

  bool isFutureDay(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).isAfter(_todayUtc);

  bool isToday(DateTime date) {
    final now = _today;
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static DateTime? _parseDateUtc(String dateStr) {
    if (!_dateKeyRegExp.hasMatch(dateStr)) return null;
    final parts = dateStr.split('-');
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  Set<String> _collectStoredDateStrs() {
    final dates = <String>{};
    for (final key in _storageService.appDataKeys) {
      String? suffix;
      if (key.startsWith(AppConstants.keyDailyProgress)) {
        suffix = key.substring(AppConstants.keyDailyProgress.length);
      } else if (key.startsWith(AppConstants.keyDailyExercisesDone)) {
        suffix = key.substring(AppConstants.keyDailyExercisesDone.length);
      }
      if (suffix != null && _parseDateUtc(suffix) != null) {
        dates.add(suffix);
      }
    }
    return dates;
  }

  int _exercisesCountForDate(String dateStr) {
    final raw =
        _storageService.getString('${AppConstants.keyDailyExercisesDone}$dateStr') ??
            '';
    if (raw.trim().isEmpty) return 0;
    return raw.split(',').where((e) => e.trim().isNotEmpty).length;
  }

  void loadHistoryData() {
    _dailyGoal = _storageService
        .getSettingInt(AppConstants.keyDailyGoal, defaultValue: 1)
        .clamp(1, 5);

    _currentStreak = _storageService.getInt(AppConstants.keyStreak);
    _longestStreak = _storageService.getInt(AppConstants.keyLongestStreak);

    _entriesByDate.clear();
    _historyEntries.clear();
    _totalRoutines = 0;

    final sortedDateStrs = _collectStoredDateStrs().toList()
      ..sort((a, b) => b.compareTo(a));

    for (final dateStr in sortedDateStrs) {
      final progress =
          _storageService.getInt('${AppConstants.keyDailyProgress}$dateStr');
      final exercisesDone = _exercisesCountForDate(dateStr);
      final tierLabel =
          _storageService.getString('${AppConstants.keyDailyTierHistory}$dateStr');

      _totalRoutines += progress;

      if (progress > 0 || exercisesDone > 0) {
        final resolvedExercises = exercisesDone > 0
            ? exercisesDone
            : (progress > 0 && tierLabel != 'Manual check-in'
                ? StretchExercise.routine.length
                : 0);
        final entry = HistoryEntry(
          date: dateStr,
          completed: progress,
          goal: _dailyGoal,
          exercisesDone: resolvedExercises,
          tierLabel: tierLabel,
        );
        _entriesByDate[dateStr] = entry;
        if (_historyEntries.length < 30) {
          _historyEntries.add(entry);
        }
      }
    }

    notifyListeners();
  }

  /// Ticks an unticked day or unticks an already ticked day, then recalculates
  /// streaks and history consistently across all logged dates.
  Future<void> toggleDay(DateTime date) async {
    if (isFutureDay(date)) return;

    final dateStr = HomeViewModel.todayDateStr(date);
    final wasTicked =
        _storageService.getInt('${AppConstants.keyDailyProgress}$dateStr') > 0;
    final put = <String, String>{};
    final remove = <String>[];

    if (wasTicked) {
      remove.addAll([
        '${AppConstants.keyDailyProgress}$dateStr',
        '${AppConstants.keyDailyExercisesDone}$dateStr',
        '${AppConstants.keyDailyTierHistory}$dateStr',
      ]);
    } else {
      put['${AppConstants.keyDailyProgress}$dateStr'] = '1';
      final existingTier =
          _storageService.getString('${AppConstants.keyDailyTierHistory}$dateStr');
      if (existingTier == null || existingTier.isEmpty) {
        put['${AppConstants.keyDailyTierHistory}$dateStr'] = 'Manual check-in';
      }
    }

    final activeDates = <DateTime>[];
    final candidateDates = {..._collectStoredDateStrs(), dateStr};
    for (final dStr in candidateDates) {
      final parsed = _parseDateUtc(dStr);
      if (parsed == null || parsed.isAfter(_todayUtc)) continue;

      final isActive = dStr == dateStr
          ? !wasTicked
          : (_storageService.getInt('${AppConstants.keyDailyProgress}$dStr') >
                  0 ||
              _exercisesCountForDate(dStr) > 0);
      if (isActive) {
        activeDates.add(parsed);
      }
    }
    activeDates.sort();

    var longest = 0;
    var run = 0;
    DateTime? prev;
    for (final d in activeDates) {
      run = (prev != null && d.difference(prev).inDays == 1) ? run + 1 : 1;
      if (run > longest) longest = run;
      prev = d;
    }

    var current = 0;
    if (activeDates.isNotEmpty &&
        _todayUtc.difference(activeDates.last).inDays <= 1) {
      current = 1;
      for (var i = activeDates.length - 1; i > 0; i--) {
        if (activeDates[i].difference(activeDates[i - 1]).inDays == 1) {
          current++;
        } else {
          break;
        }
      }
    }

    put[AppConstants.keyStreak] = current.toString();
    put[AppConstants.keyLongestStreak] = longest.toString();
    put[AppConstants.keyLastStretchDate] = activeDates.isEmpty
        ? ''
        : HomeViewModel.todayDateStr(activeDates.last);

    await _storageService.updateAppData(put: put, remove: remove);
  }

  String formatDisplayDate(String dateStr) {
    final parsed = _parseDateUtc(dateStr);
    if (parsed == null) return dateStr;

    final todayUtc = _todayUtc;
    if (parsed == todayUtc) return 'Today';

    final yesterdayUtc = todayUtc.subtract(const Duration(days: 1));
    if (parsed == yesterdayUtc) return 'Yesterday';

    return DateFormat('MMM d, yyyy').format(
      DateTime(parsed.year, parsed.month, parsed.day),
    );
  }

  @override
  void dispose() {
    _storageService.removeListener(_onStorageChanged);
    super.dispose();
  }
}
