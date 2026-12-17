import 'package:flutter_test/flutter_test.dart';
import 'package:stretchnow/core/models/stretch_model.dart';
import 'package:stretchnow/core/services/notification_service.dart';
import 'package:stretchnow/core/services/storage_service.dart';
import 'package:stretchnow/features/history/history_view_model.dart';
import 'package:stretchnow/features/home/home_view_model.dart';
import 'package:stretchnow/features/schedule/schedule_view_model.dart';
import 'package:stretchnow/features/settings/settings_view_model.dart';
import 'package:timezone/timezone.dart' as tz;

class _ScheduledCall {
  final int id;
  final tz.TZDateTime scheduledDate;
  final String channelId;
  final bool enableVibration;

  _ScheduledCall({
    required this.id,
    required this.scheduledDate,
    required this.channelId,
    required this.enableVibration,
  });
}

class _FakeNotificationDriver implements LocalNotificationDriver {
  bool permissionGranted = true;
  bool notificationsEnabled = true;
  String? timezoneId = 'Africa/Lagos';
  int cancelAllCount = 0;
  final List<int> cancelledIds = [];
  final List<_ScheduledCall> scheduled = [];

  @override
  Future<bool> initialize() async => true;

  @override
  Future<void> ensureChannels() async {}

  @override
  Future<bool> areNotificationsEnabled() async => notificationsEnabled;

  @override
  Future<bool> requestPermissions() async {
    notificationsEnabled = permissionGranted;
    return permissionGranted;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
    scheduled.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required bool enableVibration,
    required String payload,
  }) async {
    scheduled.add(
      _ScheduledCall(
        id: id,
        scheduledDate: scheduledDate,
        channelId: channelId,
        enableVibration: enableVibration,
      ),
    );
  }

  @override
  Future<String?> getLocalTimezoneId() async => timezoneId;
}

void main() {
  group('StretchExercise routine specification', () {
    test('contains all 12 exercises in exact flow order and blocks', () {
      final routine = StretchExercise.routine;
      expect(routine.length, 12);

      final expectedNames = [
        'Spinal Twist',
        'Hamstring Bridge',
        'Hollow Body Hold',
        'Push-Ups',
        'Standard Plank',
        'Kneeling Cobra to Child\'s Pose',
        'Neck Rotations',
        'Bending Crossover Toe Touch',
        'Standing Reverse Fly',
        'Left & Right IT Band Stretch',
        'Skipping Scissors',
        'Squats',
      ];

      for (var i = 0; i < 12; i++) {
        expect(routine[i].number, i + 1);
        expect(routine[i].name, expectedNames[i]);
      }

      // Flow blocks: #1-4 floor, #5-6 plank & spine, #7-12 standing & finisher
      expect(
        StretchExercise.byBlock(RoutineBlock.floorBlock)
            .map((e) => e.number)
            .toList(),
        [1, 2, 3, 4],
      );
      expect(
        StretchExercise.byBlock(RoutineBlock.plankMobility)
            .map((e) => e.number)
            .toList(),
        [5, 6],
      );
      expect(
        StretchExercise.byBlock(RoutineBlock.standingFinisher)
            .map((e) => e.number)
            .toList(),
        [7, 8, 9, 10, 11, 12],
      );
    });

    test('every exercise defines prescriptions for all 4 tiers accurately', () {
      for (final ex in StretchExercise.routine) {
        for (final tier in RoutineTier.values) {
          final p = ex.forTier(tier);
          expect(p.steps, isNotEmpty, reason: '${ex.name} ${tier.label}');
          expect(p.totalEstimatedSeconds, greaterThan(0));
        }
      }

      // Verify key tier mappings
      final twist = StretchExercise.findById('spinal_twist')!;
      expect(twist.forTier(RoutineTier.halfway).targetSummary, '2 / side');
      expect(twist.forTier(RoutineTier.halfway).steps.length, 4);
      expect(
        twist.forTier(RoutineTier.halfway).steps.map((s) => s.motionCue).toList(),
        [
          MotionCue.twistLeft,
          MotionCue.twistRight,
          MotionCue.twistLeft,
          MotionCue.twistRight,
        ],
      );
      expect(twist.forTier(RoutineTier.halfway).steps.first.isRepBased, isTrue);
      expect(twist.forTier(RoutineTier.halfway).steps.first.targetReps, 1);
      expect(twist.forTier(RoutineTier.halfway).steps.first.secondsPerRep, 5.0);
      expect(twist.forTier(RoutineTier.sweatless).targetSummary, '3 / side');
      expect(twist.forTier(RoutineTier.sweatless).steps.length, 6);
      expect(twist.forTier(RoutineTier.sweatless).steps.first.secondsPerRep, 5.0);
      expect(twist.forTier(RoutineTier.sweaty).targetSummary, '4 / side');
      expect(twist.forTier(RoutineTier.sweaty).steps.length, 8);
      expect(twist.forTier(RoutineTier.sweaty).steps.first.secondsPerRep, 8.0);
      expect(twist.forTier(RoutineTier.intense).targetSummary, '5 / side');
      expect(twist.forTier(RoutineTier.intense).steps.length, 10);
      expect(twist.forTier(RoutineTier.intense).steps.first.secondsPerRep, 10.0);

      final scissors = StretchExercise.findById('skipping_scissors')!;
      expect(scissors.forTier(RoutineTier.halfway).targetSummary, '15 reps');
      expect(scissors.forTier(RoutineTier.sweatless).targetSummary, '20 reps');
      expect(scissors.forTier(RoutineTier.sweaty).targetSummary, '30 reps');
      expect(scissors.forTier(RoutineTier.intense).targetSummary, '40 reps');
      for (final tier in RoutineTier.values) {
        final step = scissors.forTier(tier).steps.first;
        expect(step.isRepBased, isTrue);
        expect(step.targetReps, greaterThan(0));
      }

      final hollow = StretchExercise.findById('hollow_body_hold')!;
      expect(hollow.forTier(RoutineTier.halfway).targetSummary, '5s ×3');
      expect(hollow.forTier(RoutineTier.sweatless).targetSummary, '5s ×4');
      expect(hollow.forTier(RoutineTier.sweaty).targetSummary, '8s ×4');
      expect(hollow.forTier(RoutineTier.intense).targetSummary, '10s ×5');

      final cobra = StretchExercise.findById('childs_pose_to_cobra')!;
      expect(cobra.forTier(RoutineTier.halfway).targetSummary, '5 reps');
      expect(cobra.forTier(RoutineTier.sweatless).targetSummary, '6 reps');
      expect(cobra.forTier(RoutineTier.sweaty).targetSummary, '8 reps');
      expect(cobra.forTier(RoutineTier.intense).targetSummary, '10 reps');
      expect(cobra.forTier(RoutineTier.sweatless).steps.first.isRepBased, isTrue);

      final fly = StretchExercise.findById('standing_reverse_fly')!;
      final toeTouch = StretchExercise.findById('crossover_toe_touch')!;
      expect(StretchExercise.findById('prone_ytw_raises'), isNull);
      expect(fly.number, toeTouch.number + 1);
      expect(fly.block, RoutineBlock.standingFinisher);
      expect(fly.forTier(RoutineTier.halfway).targetSummary, '6 reps');
      expect(fly.forTier(RoutineTier.sweatless).targetSummary, '10 reps');
      expect(fly.forTier(RoutineTier.sweaty).targetSummary, '15 reps');
      expect(fly.forTier(RoutineTier.intense).targetSummary, '20 reps');

      final itBand = StretchExercise.findById('it_band_stretch')!;
      expect(itBand.forTier(RoutineTier.halfway).targetSummary, '3 / side');
      expect(itBand.forTier(RoutineTier.sweatless).targetSummary, '5 / side');
      expect(itBand.forTier(RoutineTier.sweaty).targetSummary, '7 / side');
      expect(itBand.forTier(RoutineTier.intense).targetSummary, '10 / side');

      final pushups = StretchExercise.findById('push_ups')!;
      expect(
        pushups.forTier(RoutineTier.halfway).steps.first.motionCue,
        MotionCue.pushupKnees,
      );
      expect(
        pushups.forTier(RoutineTier.sweatless).steps.first.motionCue,
        MotionCue.pushupKnees,
      );
      expect(
        pushups.forTier(RoutineTier.sweaty).steps.first.motionCue,
        MotionCue.pushupStandard,
      );
      expect(
        pushups.forTier(RoutineTier.intense).steps.first.motionCue,
        MotionCue.pushupElevated,
      );

      final neck = StretchExercise.findById('neck_rotations')!;
      expect(neck.forTier(RoutineTier.halfway).steps.length, 6);
      expect(neck.forTier(RoutineTier.sweatless).steps.length, 6);
      expect(neck.forTier(RoutineTier.sweaty).steps.length, 6);
      expect(neck.forTier(RoutineTier.intense).steps.length, 12);
      expect(neck.forTier(RoutineTier.sweatless).steps.last.motionCue, MotionCue.neckRollReverse);
    });
  });

  group('ViewModels state & synchronization', () {
    test('completing all 12 exercises updates routine progress, streak, and history', () async {
      final storage = StorageService.inMemory();
      final homeVm = HomeViewModel(storage);
      final historyVm = HistoryViewModel(storage);
      final settingsVm = SettingsViewModel(storage, NotificationService());

      expect(homeVm.prepSeconds, 3);
      expect(settingsVm.prepSeconds, 3);

      await homeVm.selectTier(RoutineTier.halfway);
      expect(homeVm.selectedTier, RoutineTier.halfway);
      expect(settingsVm.selectedTier, RoutineTier.halfway);

      for (var i = 0; i < StretchExercise.routine.length - 1; i++) {
        final full = await homeVm.markExerciseDone(StretchExercise.routine[i].id);
        expect(full, isFalse);
      }

      expect(homeVm.completedExerciseCount, 11);
      expect(homeVm.dailyProgress, 0);
      expect(homeVm.currentStreak, 1);

      final fullNow =
          await homeVm.markExerciseDone(StretchExercise.routine.last.id);
      expect(fullNow, isTrue);
      expect(homeVm.completedExerciseCount, 12);
      expect(homeVm.dailyProgress, 1);
      expect(historyVm.totalRoutines, 1);
      expect(historyVm.currentStreak, 1);

      await settingsVm.resetData();
      expect(homeVm.completedExerciseCount, 0);
      expect(homeVm.dailyProgress, 0);
      expect(homeVm.currentStreak, 0);
      expect(historyVm.totalRoutines, 0);

      homeVm.dispose();
      historyVm.dispose();
      settingsVm.dispose();
    });

    test('ScheduleViewModel manages wake-up routine time, days, and delay', () async {
      final storage = StorageService.inMemory();
      final scheduleVm = ScheduleViewModel(storage, NotificationService());

      expect(scheduleVm.formattedWakeUpTime, '7:00 AM');
      expect(scheduleVm.formattedStretchTime, '7:00 AM');
      expect(scheduleVm.repeatSummary, 'Every day');
      expect(scheduleVm.reminderEnabled, isTrue);

      await scheduleVm.updateWakeUpTime(6, 45);
      await scheduleVm.updateDelayMinutes(10);
      await scheduleVm.setRepeatPreset(ScheduleViewModel.weekdaysOnly);

      expect(scheduleVm.formattedWakeUpTime, '6:45 AM');
      expect(scheduleVm.formattedStretchTime, '6:55 AM');
      expect(scheduleVm.repeatSummary, 'Weekdays');

      scheduleVm.dispose();
    });

    test('HistoryViewModel calendar supports manual tick/untick and month navigation', () async {
      final storage = StorageService.inMemory();
      DateTime fixedClock() => DateTime(2026, 12, 7, 10);
      final historyVm = HistoryViewModel(storage, clock: fixedClock);
      final homeVm = HomeViewModel(storage, clock: fixedClock);

      expect(historyVm.focusedMonthLabel, 'December 2026');
      expect(historyVm.canGoToNextMonth, isFalse);
      expect(historyVm.tickedDaysInFocusedMonth, 0);

      final today = DateTime(2026, 12, 7);
      final yesterday = DateTime(2026, 12, 6);
      final tomorrow = DateTime(2026, 12, 8);

      // Future day cannot be ticked
      await historyVm.toggleDay(tomorrow);
      expect(historyVm.isDayTicked(tomorrow), isFalse);
      expect(historyVm.totalRoutines, 0);

      // Manual tick of today & yesterday builds streak
      await historyVm.toggleDay(today);
      expect(historyVm.isDayTicked(today), isTrue);
      expect(historyVm.currentStreak, 1);
      expect(historyVm.longestStreak, 1);
      expect(historyVm.totalRoutines, 1);
      expect(historyVm.tickedDaysInFocusedMonth, 1);

      await historyVm.toggleDay(yesterday);
      expect(historyVm.isDayTicked(yesterday), isTrue);
      expect(historyVm.currentStreak, 2);
      expect(historyVm.longestStreak, 2);
      expect(historyVm.totalRoutines, 2);
      expect(historyVm.tickedDaysInFocusedMonth, 2);

      // Navigate back to previous month, tick a day, verify all-time totals
      historyVm.previousMonth();
      expect(historyVm.focusedMonthLabel, 'November 2026');
      expect(historyVm.canGoToNextMonth, isTrue);

      final nov20 = DateTime(2026, 11, 20);
      await historyVm.toggleDay(nov20);
      expect(historyVm.isDayTicked(nov20), isTrue);
      expect(historyVm.totalRoutines, 3);
      expect(historyVm.currentStreak, 2);

      historyVm.goToCurrentMonth();
      expect(historyVm.focusedMonthLabel, 'December 2026');

      // Manual untick of today recalculates streak back to yesterday (1)
      await historyVm.toggleDay(today);
      expect(historyVm.isDayTicked(today), isFalse);
      expect(historyVm.currentStreak, 1);
      expect(historyVm.totalRoutines, 2);

      // Unticking yesterday resets current streak to 0 while nov20 remains
      await historyVm.toggleDay(yesterday);
      expect(historyVm.currentStreak, 0);
      expect(historyVm.longestStreak, 1);
      expect(historyVm.totalRoutines, 1);

      homeVm.dispose();
      historyVm.dispose();
    });

    test('NotificationService schedules wake-up weekdays and handles permission state', () async {
      final driver = _FakeNotificationDriver();
      // Thursday Dec 17, 2026 at 06:50 local time
      final fixedNow = DateTime(2026, 12, 17, 6, 50);
      final notifService = NotificationService(
        driver: driver,
        nowProvider: () => fixedNow,
      );
      final storage = StorageService.inMemory();
      final scheduleVm = ScheduleViewModel(storage, notifService);

      await scheduleVm.updateWakeUpTime(6, 45);
      await scheduleVm.updateDelayMinutes(10); // 6:55 AM (after 6:50 on Thursday)
      await scheduleVm.setRepeatPreset(ScheduleViewModel.weekdaysOnly);

      expect(driver.scheduled.length, 5);
      expect(driver.scheduled.map((e) => e.id).toList(), [101, 102, 103, 104, 105]);
      // Thursday (ID 104) is today at 06:55 since 06:55 > 06:50
      final thursday = driver.scheduled.firstWhere((e) => e.id == 104);
      expect(thursday.scheduledDate.year, 2026);
      expect(thursday.scheduledDate.month, 12);
      expect(thursday.scheduledDate.day, 17);
      expect(thursday.scheduledDate.hour, 6);
      expect(thursday.scheduledDate.minute, 55);
      expect(thursday.channelId, NotificationService.vibrateChannelId);
      expect(thursday.enableVibration, isTrue);

      // Toggling vibration switches to quiet channel
      final settingsVm = SettingsViewModel(storage, notifService);
      await settingsVm.toggleVibration(false);
      expect(driver.scheduled.last.channelId, NotificationService.quietChannelId);
      expect(driver.scheduled.last.enableVibration, isFalse);

      // Toggling reminder off cancels all scheduled notifications
      expect(await scheduleVm.toggleReminder(false), isTrue);
      expect(scheduleVm.reminderEnabled, isFalse);
      expect(driver.scheduled, isEmpty);

      // Denying OS notification permission keeps reminder disabled
      driver.permissionGranted = false;
      expect(await scheduleVm.toggleReminder(true), isFalse);
      expect(scheduleVm.reminderEnabled, isFalse);
      expect(driver.scheduled, isEmpty);

      settingsVm.dispose();
      scheduleVm.dispose();
    });
  });
}
