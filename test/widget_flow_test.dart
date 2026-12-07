import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stretchnow/core/models/stretch_model.dart';
import 'package:stretchnow/core/services/notification_service.dart';
import 'package:stretchnow/core/services/storage_service.dart';
import 'package:stretchnow/core/widgets/exercise_motion_player.dart';
import 'package:stretchnow/features/home/home_view_model.dart';
import 'package:stretchnow/features/routine/routine_player_screen.dart';
import 'package:stretchnow/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('All 12 ExerciseMotionPlayer widgets render and animate cleanly', (
    tester,
  ) async {
    for (final ex in StretchExercise.routine) {
      for (final opt in ex.previewOptions) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ExerciseMotionPlayer(
                exercise: ex,
                cueOverride: opt.cue,
                isPlaying: true,
                height: 180,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.byType(ExerciseMotionPlayer), findsOneWidget);
      }
    }
  });

  testWidgets(
    'Neck rotations, crossover toe touch, and IT band render cleanly across full keyframes',
    (tester) async {
      final targetIds = {
        'neck_rotations',
        'crossover_toe_touch',
        'it_band_stretch',
      };
      for (final ex in StretchExercise.routine.where(
        (e) => targetIds.contains(e.id),
      )) {
        for (final opt in ex.previewOptions) {
          for (final p in [0.0, 0.25, 0.5, 0.75, 0.95]) {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: ExerciseMotionPlayer(
                    exercise: ex,
                    cueOverride: opt.cue,
                    isPlaying: false,
                    externalProgress: p,
                    height: 220,
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
    },
  );

  testWidgets(
    'App navigates all 5 tabs on compact phone viewport without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = StorageService.inMemory();
      await tester.pumpWidget(
        StretchNowRoot(
          storageService: storage,
          notificationService: NotificationService(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));

      // Tier switching on Home (Spinal Twist targets across the 4 tiers)
      expect(find.text('3 / side'), findsWidgets);
      await tester.tap(find.text('Halfway'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('2 / side'), findsWidgets);

      await tester.tap(find.text('Sweaty'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('4 / side'), findsWidgets);

      await tester.tap(find.text('Intense'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('5 / side'), findsWidgets);

      // Navigate across Motions, Schedule, History, Settings
      await tester.tap(find.text('Motions'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Exercise Motions'), findsOneWidget);

      // Open Push-Ups (#4) detail sheet and tap variations
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Push-Ups'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('STANDARD'), findsOneWidget);
      await tester.drag(find.text('Standard'), const Offset(-200, 0));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Feet Elevated'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('FEET ELEVATED'), findsOneWidget);

      // Scroll down to CTA inside sheet and launch from #4
      final sheetScrollable = find.descendant(
        of: find.byType(DraggableScrollableSheet),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Start From #4'),
        150,
        scrollable: sheetScrollable,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Start From #4'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      expect(find.text('Push-Ups'), findsWidgets);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();

      // Navigate remaining tabs
      await tester.tap(find.text('Schedule'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Wake-Up Routine'), findsOneWidget);
      expect(find.text('7:00 AM'), findsOneWidget);

      await tester.ensureVisible(find.text('Weekdays'));
      await tester.pump();
      await tester.tap(find.text('Weekdays'));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.ensureVisible(find.text('5 minutes after wake-up'));
      await tester.pump();
      await tester.tap(find.text('5 minutes after wake-up'));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Stretch at 7:05 AM · Weekdays'), findsOneWidget);

      await tester.tap(find.text('History'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('This Week'), findsNothing);
      final now = DateTime.now();
      final todayCell =
          find.byKey(ValueKey('calendar_day_${now.year}_${now.month}_${now.day}'));
      expect(todayCell, findsOneWidget);

      // Manually tick today on calendar, then scroll to verify Recent Activity updates
      await tester.ensureVisible(todayCell);
      await tester.pump();
      await tester.tap(todayCell);
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Tap a day to tick/untick · 1 ticked'), findsOneWidget);

      await tester.ensureVisible(find.text('Manual check-in'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Recent Activity'), findsOneWidget);
      expect(find.text('Manual check-in'), findsOneWidget);

      // Scroll back up to untick today and confirm removal
      await tester.ensureVisible(todayCell);
      await tester.pump();
      await tester.tap(todayCell);
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Tap a day to tick/untick · 0 ticked'), findsOneWidget);
      expect(find.text('Manual check-in'), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Default Exercise Option'), findsOneWidget);
      final chip3s = tester.widget<ChoiceChip>(
        find.ancestor(
          of: find.text('3s'),
          matching: find.byType(ChoiceChip),
        ),
      );
      expect(chip3s.selected, isTrue);
    },
  );

  testWidgets(
    'Guided RoutinePlayerScreen supports prep skip, manual tap reps, and completion',
    (tester) async {
      final storage = StorageService.inMemory({}, {'routine_prep_seconds': '3'});
      final homeVm = HomeViewModel(storage);
      final bridge = StretchExercise.findById('hamstring_bridge')!;

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: homeVm,
          child: MaterialApp(
            home: RoutinePlayerScreen(
              exercises: [bridge],
              initialIndex: 0,
              tier: RoutineTier.halfway, // 6 reps
              sessionTitle: 'Quick Bridge Test',
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Start Now'), findsOneWidget);

      await tester.tap(find.text('Start Now'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('0/6'), findsOneWidget);

      // Switch to manual tap mode and increment reps
      await tester.tap(find.text('Auto-Paced'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Rep Done'), findsOneWidget);

      await tester.tap(find.text('Rep Done'));
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('1/6'), findsOneWidget);

      await tester.tap(find.text('Finish'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Routine Complete!'), findsOneWidget);
      expect(homeVm.completedExerciseCount, 1);

      homeVm.dispose();
    },
  );

  testWidgets(
    'Motions tier options are clickable, detail sheet tier tiles update tier, and Push-Ups shows Standard first',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Model contract: Push-Ups defaults to Standard across all tiers
      final pushUps = StretchExercise.findById('push_ups')!;
      expect(pushUps.previewOptions.first.label, 'Standard');
      for (final tier in RoutineTier.values) {
        expect(pushUps.previewCueFor(tier), MotionCue.pushupStandard);
      }

      await tester.pumpWidget(
        StretchNowRoot(
          storageService: StorageService.inMemory(),
          notificationService: NotificationService(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));

      await tester.tap(find.text('Motions'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(
        find.text('All 12 full-body routine moves · Sweatless targets shown'),
        findsOneWidget,
      );
      expect(find.text('10 reps'), findsWidgets);

      await tester.tap(find.text('Halfway'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text('All 12 full-body routine moves · Halfway targets shown'),
        findsOneWidget,
      );
      expect(find.text('6 reps'), findsWidgets);

      await tester.tap(find.text('Sweaty'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text('All 12 full-body routine moves · Sweaty targets shown'),
        findsOneWidget,
      );
      expect(find.text('15 reps'), findsWidgets);

      await tester.tap(find.text('Intense'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text('All 12 full-body routine moves · Intense targets shown'),
        findsOneWidget,
      );
      expect(find.text('20 reps'), findsWidgets);

      // Scroll to Push-Ups and verify Standard shows first even when Intense is active
      final motionsScrollable = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Push-Ups'),
        180,
        scrollable: motionsScrollable,
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.text('Push-Ups'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('STANDARD'), findsOneWidget);

      // Tapping an option tile inside the detail sheet updates the active tier
      final sheetScrollable = find.descendant(
        of: find.byType(DraggableScrollableSheet),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('½ · Halfway'),
        150,
        scrollable: sheetScrollable,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('½ · Halfway'));
      await tester.pump(const Duration(milliseconds: 100));

      // Dismiss bottom sheet (e.g. Android back) and confirm Motions tab updated
      Navigator.of(tester.element(find.text('½ · Halfway'))).pop();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('Exercise Motions'),
        -200,
        scrollable: motionsScrollable,
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        find.text('All 12 full-body routine moves · Halfway targets shown'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RoutinePlayerScreen waits for user to advance after timer or rep completion',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = StorageService.inMemory({}, {'routine_prep_seconds': '0'});
      final homeVm = HomeViewModel(storage);
      final twist = StretchExercise.findById('spinal_twist')!;
      final bridge = StretchExercise.findById('hamstring_bridge')!;

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: homeVm,
          child: MaterialApp(
            home: RoutinePlayerScreen(
              exercises: [twist, bridge],
              initialIndex: 0,
              tier: RoutineTier.halfway,
              sessionTitle: 'Manual Advance Test',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Exercise 1 of 2 · Floor Block'), findsOneWidget);
      expect(find.text('Left Side Twist (1/2)'), findsOneWidget);

      // Alternating rep 1 Left (5s) -> rep 1 Right (5s) -> rep 2 Left (5s) -> rep 2 Right (5s)
      for (var i = 0; i < 55; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Right Side Twist (1/2)'), findsOneWidget);

      for (var i = 0; i < 55; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Left Side Twist (2/2)'), findsOneWidget);

      for (var i = 0; i < 55; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Right Side Twist (2/2)'), findsOneWidget);

      // Final alternating rep finishes -> stays on Exercise 1 until user taps Next Exercise
      for (var i = 0; i < 55; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Exercise 1 of 2 · Floor Block'), findsOneWidget);
      expect(find.text('Move Complete!'), findsOneWidget);
      expect(find.text('UP NEXT · #2'), findsOneWidget);
      expect(find.text('Hamstring Bridge · 6 reps'), findsOneWidget);
      expect(find.text('Next Exercise'), findsOneWidget);
      expect(homeVm.completedExerciseCount, 1);

      // Waiting extra time never auto-advances to Exercise 2
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Exercise 1 of 2 · Floor Block'), findsOneWidget);
      expect(find.text('Move Complete!'), findsOneWidget);

      // Repeat restarts the current exercise cleanly without duplicate completion count
      await tester.ensureVisible(find.text('Repeat'));
      await tester.pump();
      await tester.tap(find.text('Repeat'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Left Side Twist (1/2)'), findsOneWidget);

      for (var i = 0; i < 215; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Move Complete!'), findsOneWidget);
      expect(homeVm.completedExerciseCount, 1);

      // User explicitly taps Next Exercise to move to Exercise 2
      await tester.ensureVisible(find.text('Next Exercise'));
      await tester.pump();
      await tester.tap(find.text('Next Exercise'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Exercise 2 of 2 · Floor Block'), findsOneWidget);
      expect(find.text('Hamstring Bridge'), findsOneWidget);

      // Complete all 6 manual reps -> stays on final move until user taps Finish
      await tester.tap(find.text('Auto-Paced'));
      await tester.pump(const Duration(milliseconds: 80));
      for (var rep = 0; rep < 6; rep++) {
        await tester.tap(find.text('Rep Done'));
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(find.text('Final Move Complete!'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
      expect(find.text('Routine Complete!'), findsNothing);
      expect(homeVm.completedExerciseCount, 2);

      await tester.ensureVisible(find.text('Finish'));
      await tester.pump();
      await tester.tap(find.text('Finish'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Routine Complete!'), findsOneWidget);

      homeVm.dispose();
    },
  );

  testWidgets(
    'RoutinePlayerScreen uses 3s default countdown between exercises and reps for Skipping Scissors',
    (tester) async {
      final storage = StorageService.inMemory();
      final homeVm = HomeViewModel(storage);
      final twist = StretchExercise.findById('spinal_twist')!;
      final scissors = StretchExercise.findById('skipping_scissors')!;

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: homeVm,
          child: MaterialApp(
            home: RoutinePlayerScreen(
              exercises: [twist, scissors],
              initialIndex: 0,
              tier: RoutineTier.halfway,
            ),
          ),
        ),
      );
      await tester.pump();

      // Exercise 1 starts with 3s prep countdown
      expect(find.text('GET READY · EXERCISE #1'), findsOneWidget);
      expect(find.text('3s'), findsOneWidget);

      await tester.ensureVisible(find.text('Start Now'));
      await tester.pump();
      await tester.tap(find.text('Start Now'));
      await tester.pump();
      await tester.ensureVisible(find.text('Done'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pump();

      // Moving between exercises triggers 3s prep countdown for Exercise #11 (Skipping Scissors)
      expect(find.text('GET READY · EXERCISE #11'), findsOneWidget);
      expect(find.text('Skipping Scissors'), findsOneWidget);
      expect(find.text('3s'), findsOneWidget);

      await tester.ensureVisible(find.text('Start Now'));
      await tester.pump();
      await tester.tap(find.text('Start Now'));
      await tester.pump();
      expect(find.text('0/15'), findsOneWidget);

      homeVm.dispose();
    },
  );
}
