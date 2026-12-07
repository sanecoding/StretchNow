import 'package:flutter/material.dart';

/// User-selectable difficulty / effort tier for the routine.
enum RoutineTier {
  halfway(
    id: 'halfway',
    label: 'Halfway',
    badge: '½',
    optionNote: 'Level ½',
    subtitle: 'Gentle starter · lightest recommended dose',
    accentColor: Color(0xFF14B8A6),
  ),
  sweatless(
    id: 'sweatless',
    label: 'Sweatless',
    badge: '1',
    optionNote: 'Level 1',
    subtitle: 'Easy baseline · healthy everyday mobility',
    accentColor: Color(0xFF8B5CF6),
  ),
  sweaty(
    id: 'sweaty',
    label: 'Sweaty',
    badge: '2',
    optionNote: 'Level 2',
    subtitle: 'Balanced daily dose · steady holds & reps',
    accentColor: Color(0xFFF59E0B),
  ),
  intense(
    id: 'intense',
    label: 'Intense',
    badge: '3',
    optionNote: 'Level 3',
    subtitle: 'Full recommended dose · stays within safe limits',
    accentColor: Color(0xFFEF4444),
  );

  final String id;
  final String label;
  final String badge;
  final String optionNote;
  final String subtitle;
  final Color accentColor;

  const RoutineTier({
    required this.id,
    required this.label,
    required this.badge,
    required this.optionNote,
    required this.subtitle,
    required this.accentColor,
  });

  static RoutineTier fromId(String? id) {
    for (final tier in RoutineTier.values) {
      if (tier.id == id) return tier;
    }
    return RoutineTier.sweatless;
  }
}

/// Flow blocks matching the routine's physical transitions (floor -> plank/flow -> standing).
enum RoutineBlock {
  floorBlock(
    title: 'Floor Block',
    rangeLabel: '#1–4 · Lying & Push',
    flowNote: 'Rotation → posterior chain → anterior core → pushing',
    icon: Icons.layers_rounded,
    accentColor: Color(0xFF8B5CF6),
  ),
  plankMobility(
    title: 'Plank & Spine',
    rangeLabel: '#5–6 · Core & Flow',
    flowNote: 'Forearm plank stability into kneeling Cobra to Child\'s Pose',
    icon: Icons.accessibility_new_rounded,
    accentColor: Color(0xFF14B8A6),
  ),
  standingFinisher(
    title: 'Standing & Finisher',
    rangeLabel: '#7–12 · Upright & Cardio',
    flowNote:
        'Neck mobility → toe touches → reverse fly → IT band → skipping scissors → squats',
    icon: Icons.directions_run_rounded,
    accentColor: Color(0xFF6366F1),
  );

  final String title;
  final String rangeLabel;
  final String flowNote;
  final IconData icon;
  final Color accentColor;

  const RoutineBlock({
    required this.title,
    required this.rangeLabel,
    required this.flowNote,
    required this.icon,
    required this.accentColor,
  });
}

/// Identifies which exercise animation choreography to play.
enum ExerciseMotionId {
  spinalTwist,
  hollowBodyHold,
  hamstringBridge,
  pushUps,
  standardPlank,
  cobraToChildsPose,
  neckRotations,
  crossoverToeTouch,
  standingReverseFly,
  itBandStretch,
  skippingScissors,
  squats,
}

/// Sub-phase motion cue used by both the preview player and guided workout player.
enum MotionCue {
  twistCycle,
  twistLeft,
  twistRight,
  hollowHold,
  restFlat,
  bridge,
  pushupKnees,
  pushupStandard,
  pushupElevated,
  plankHold,
  cobraToChildsPose,
  neckCycle,
  neckTurnRight,
  neckTurnLeft,
  neckTiltRight,
  neckTiltLeft,
  neckRoll,
  neckRollReverse,
  toeTouchAlternating,
  standingReverseFly,
  itBandAlternating,
  itBandLeft,
  itBandRight,
  skippingScissors,
  squats,
}

/// Single step in an exercise's execution timeline.
class ExercisePhaseStep {
  final String title;
  final String instruction;
  final MotionCue motionCue;
  final bool isRepBased;
  final bool isRest;
  final int durationSeconds;
  final int targetReps;
  final double secondsPerRep;

  const ExercisePhaseStep({
    required this.title,
    required this.instruction,
    required this.motionCue,
    this.isRepBased = false,
    this.isRest = false,
    this.durationSeconds = 0,
    this.targetReps = 0,
    this.secondsPerRep = 2.5,
  });

  int get estimatedSeconds =>
      isRepBased ? (targetReps * secondsPerRep).round() : durationSeconds;
}

/// Target and phase breakdown for one exercise at a specific [RoutineTier].
class TierPrescription {
  final String targetSummary;
  final String detailText;
  final String? variantTag;
  final List<ExercisePhaseStep> steps;

  const TierPrescription({
    required this.targetSummary,
    required this.detailText,
    this.variantTag,
    required this.steps,
  });

  int get totalEstimatedSeconds =>
      steps.fold(0, (sum, step) => sum + step.estimatedSeconds);
}

/// Interactive motion preview option displayed in the exercise detail sheet.
class MotionPreviewOption {
  final String label;
  final MotionCue cue;

  const MotionPreviewOption(this.label, this.cue);
}

class StretchExercise {
  final int number;
  final String id;
  final String name;
  final String shortCue;
  final String description;
  final String focusArea;
  final RoutineBlock block;
  final ExerciseMotionId motionId;
  final double previewCycleSeconds;
  final List<MotionPreviewOption> previewOptions;
  final Map<RoutineTier, TierPrescription> prescriptions;

  const StretchExercise({
    required this.number,
    required this.id,
    required this.name,
    required this.shortCue,
    required this.description,
    required this.focusArea,
    required this.block,
    required this.motionId,
    required this.previewCycleSeconds,
    required this.previewOptions,
    required this.prescriptions,
  });

  TierPrescription forTier(RoutineTier tier) => prescriptions[tier]!;

  /// Best showcase motion cue for preview cards at [tier].
  MotionCue previewCueFor(RoutineTier tier) => previewOptions.first.cue;

  /// Convenience getter for default/first tier duration when needed.
  int durationSecondsForTier(RoutineTier tier) =>
      forTier(tier).totalEstimatedSeconds;

  static List<ExercisePhaseStep> _spinalTwistSteps({
    required int repsPerSide,
    required int secondsPerRep,
  }) {
    final steps = <ExercisePhaseStep>[];
    for (var rep = 1; rep <= repsPerSide; rep++) {
      steps.addAll([
        ExercisePhaseStep(
          title: 'Left Side Twist ($rep/$repsPerSide)',
          instruction:
              'Drop both knees to the left for ${secondsPerRep}s, return to center.',
          motionCue: MotionCue.twistLeft,
          isRepBased: true,
          targetReps: 1,
          secondsPerRep: secondsPerRep.toDouble(),
        ),
        ExercisePhaseStep(
          title: 'Right Side Twist ($rep/$repsPerSide)',
          instruction:
              'Drop both knees to the right for ${secondsPerRep}s, return to center.',
          motionCue: MotionCue.twistRight,
          isRepBased: true,
          targetReps: 1,
          secondsPerRep: secondsPerRep.toDouble(),
        ),
      ]);
    }
    return steps;
  }

  static List<ExercisePhaseStep> _hollowSets({
    required int sets,
    required int holdSeconds,
    required int restSeconds,
  }) {
    final steps = <ExercisePhaseStep>[];
    for (var i = 1; i <= sets; i++) {
      steps.add(
        ExercisePhaseStep(
          title: 'Hold $i of $sets',
          instruction:
              'Lift shoulders & straight legs; press lower back firmly into the floor.',
          motionCue: MotionCue.hollowHold,
          durationSeconds: holdSeconds,
        ),
      );
      if (i < sets) {
        steps.add(
          ExercisePhaseStep(
            title: 'Brief Rest ($i/$sets done)',
            instruction: 'Relax flat on the mat and catch your breath.',
            motionCue: MotionCue.restFlat,
            isRest: true,
            durationSeconds: restSeconds,
          ),
        );
      }
    }
    return steps;
  }

  static List<ExercisePhaseStep> _neckRoundSteps({
    required int rounds,
    required int holdSeconds,
    required int rollSeconds,
  }) {
    final steps = <ExercisePhaseStep>[];
    for (var r = 1; r <= rounds; r++) {
      final prefix = rounds > 1 ? 'Round $r/$rounds · ' : '';
      steps.addAll([
        ExercisePhaseStep(
          title: '${prefix}Turn Head Right',
          instruction: 'Gently turn your chin toward your right shoulder and hold.',
          motionCue: MotionCue.neckTurnRight,
          durationSeconds: holdSeconds,
        ),
        ExercisePhaseStep(
          title: '${prefix}Turn Head Left',
          instruction: 'Gently turn your chin toward your left shoulder and hold.',
          motionCue: MotionCue.neckTurnLeft,
          durationSeconds: holdSeconds,
        ),
        ExercisePhaseStep(
          title: '${prefix}Ear to Right Shoulder',
          instruction: 'Tilt right ear toward right shoulder while keeping shoulders down.',
          motionCue: MotionCue.neckTiltRight,
          durationSeconds: holdSeconds,
        ),
        ExercisePhaseStep(
          title: '${prefix}Ear to Left Shoulder',
          instruction: 'Tilt left ear toward left shoulder and breathe softly.',
          motionCue: MotionCue.neckTiltLeft,
          durationSeconds: holdSeconds,
        ),
        ExercisePhaseStep(
          title: '${prefix}Slow Neck Roll',
          instruction: 'Roll smoothly front → right → back → left with relaxed shoulders.',
          motionCue: MotionCue.neckRoll,
          durationSeconds: rollSeconds,
        ),
        ExercisePhaseStep(
          title: '${prefix}Reverse Neck Roll',
          instruction: 'Reverse direction smoothly front → left → back → right.',
          motionCue: MotionCue.neckRollReverse,
          durationSeconds: rollSeconds,
        ),
      ]);
    }
    return steps;
  }

  static List<ExercisePhaseStep> _itBandSteps(int repsPerSide) {
    return [
      ExercisePhaseStep(
        title: 'Left Side IT Band',
        instruction:
            'Cross left leg behind right, reach left arm up and lean right, hold.',
        motionCue: MotionCue.itBandLeft,
        isRepBased: true,
        targetReps: repsPerSide,
        secondsPerRep: 3.2,
      ),
      ExercisePhaseStep(
        title: 'Right Side IT Band',
        instruction:
            'Cross right leg behind left, reach right arm up and lean left, hold.',
        motionCue: MotionCue.itBandRight,
        isRepBased: true,
        targetReps: repsPerSide,
        secondsPerRep: 3.2,
      ),
    ];
  }

  static final List<StretchExercise> routine = [
    // 1. Spinal twist
    StretchExercise(
      number: 1,
      id: 'spinal_twist',
      name: 'Spinal Twist',
      shortCue: 'Lying down, drop knees to one side → other side',
      description:
          'Lie flat on your back with arms opened wide in a T. Bend both knees together and gently drop them to one side while keeping both shoulders anchored to the floor, then switch sides.',
      focusArea: 'Rotation',
      block: RoutineBlock.floorBlock,
      motionId: ExerciseMotionId.spinalTwist,
      previewCycleSeconds: 5.5,
      previewOptions: const [
        MotionPreviewOption('Both Sides', MotionCue.twistCycle),
        MotionPreviewOption('Left Side', MotionCue.twistLeft),
        MotionPreviewOption('Right Side', MotionCue.twistRight),
      ],
      prescriptions: {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '2 / side',
          detailText: '2 Left + 2 Right alternating (5s each)',
          variantTag: '5s / rep',
          steps: _spinalTwistSteps(repsPerSide: 2, secondsPerRep: 5),
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '3 / side',
          detailText: '3 Left + 3 Right alternating (5s each)',
          variantTag: '5s / rep',
          steps: _spinalTwistSteps(repsPerSide: 3, secondsPerRep: 5),
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '4 / side',
          detailText: '4 Left + 4 Right alternating (8s each)',
          variantTag: '8s / rep',
          steps: _spinalTwistSteps(repsPerSide: 4, secondsPerRep: 8),
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '5 / side',
          detailText: '5 Left + 5 Right alternating (10s each)',
          variantTag: '10s / rep',
          steps: _spinalTwistSteps(repsPerSide: 5, secondsPerRep: 10),
        ),
      },
    ),

    // 2. Hamstring bridge
    StretchExercise(
      number: 2,
      id: 'hamstring_bridge',
      name: 'Hamstring Bridge',
      shortCue: 'Lying on back, knees bent, feet flat, lift hips using hamstrings & lower back',
      description:
          'Lie on your back with knees bent and feet planted flat hip-width apart. Drive through your heels to lift your hips using your hamstrings, glutes, and lower back until thighs and torso align, then lower with control.',
      focusArea: 'Posterior Chain',
      block: RoutineBlock.floorBlock,
      motionId: ExerciseMotionId.hamstringBridge,
      previewCycleSeconds: 2.6,
      previewOptions: const [
        MotionPreviewOption('Bridge Flow', MotionCue.bridge),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '6 reps',
          detailText: '6 controlled bridges',
          steps: [
            ExercisePhaseStep(
              title: 'Hamstring Bridges',
              instruction: 'Drive through heels, squeeze hamstrings at the top.',
              motionCue: MotionCue.bridge,
              isRepBased: true,
              targetReps: 6,
              secondsPerRep: 2.6,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '10 reps',
          detailText: '10 controlled bridges',
          steps: [
            ExercisePhaseStep(
              title: 'Hamstring Bridges',
              instruction: 'Drive through heels, squeeze hamstrings at the top.',
              motionCue: MotionCue.bridge,
              isRepBased: true,
              targetReps: 10,
              secondsPerRep: 2.6,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '15 reps',
          detailText: '15 controlled bridges',
          steps: [
            ExercisePhaseStep(
              title: 'Hamstring Bridges',
              instruction: 'Steady tempo, pause briefly at the top of each lift.',
              motionCue: MotionCue.bridge,
              isRepBased: true,
              targetReps: 15,
              secondsPerRep: 2.6,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '20 reps',
          detailText: '20 controlled bridges',
          steps: [
            ExercisePhaseStep(
              title: 'Hamstring Bridges',
              instruction: 'Full hip extension every rep, keep ribs tucked.',
              motionCue: MotionCue.bridge,
              isRepBased: true,
              targetReps: 20,
              secondsPerRep: 2.5,
            ),
          ],
        ),
      },
    ),

    // 3. Hollow body hold
    StretchExercise(
      number: 3,
      id: 'hollow_body_hold',
      name: 'Hollow Body Hold',
      shortCue: 'Lying on back, lift shoulders and legs, lower back pressed down',
      description:
          'Lie face up on your back, tuck your ribs down, and press your lower back firmly into the floor. Lift your shoulder blades, arms, and straight legs slightly off the mat to hold a crisp hollow dish shape.',
      focusArea: 'Anterior Core',
      block: RoutineBlock.floorBlock,
      motionId: ExerciseMotionId.hollowBodyHold,
      previewCycleSeconds: 4.5,
      previewOptions: const [
        MotionPreviewOption('Active Hold', MotionCue.hollowHold),
        MotionPreviewOption('Rest Pose', MotionCue.restFlat),
      ],
      prescriptions: {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '5s ×3',
          detailText: '3 holds × 5s (5s rest)',
          steps: _hollowSets(sets: 3, holdSeconds: 5, restSeconds: 5),
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '5s ×4',
          detailText: '4 holds × 5s (5s rest)',
          steps: _hollowSets(sets: 4, holdSeconds: 5, restSeconds: 5),
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '8s ×4',
          detailText: '4 holds × 8s (6s rest)',
          steps: _hollowSets(sets: 4, holdSeconds: 8, restSeconds: 6),
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '10s ×5',
          detailText: '5 holds × 10s (6s rest)',
          steps: _hollowSets(sets: 5, holdSeconds: 10, restSeconds: 6),
        ),
      },
    ),

    // 4. Push-ups
    StretchExercise(
      number: 4,
      id: 'push_ups',
      name: 'Push-Ups',
      shortCue: 'Knees down → standard → feet elevated for advanced',
      description:
          'Place hands slightly wider than shoulder width and brace your core. Lower your chest smoothly toward the floor with elbows angled ~45° back, then press back up. Progress from knees down to standard to feet elevated.',
      focusArea: 'Pushing',
      block: RoutineBlock.floorBlock,
      motionId: ExerciseMotionId.pushUps,
      previewCycleSeconds: 2.2,
      previewOptions: const [
        MotionPreviewOption('Standard', MotionCue.pushupStandard),
        MotionPreviewOption('Knees Down', MotionCue.pushupKnees),
        MotionPreviewOption('Feet Elevated', MotionCue.pushupElevated),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '5 reps',
          detailText: '5 reps · Knees down',
          variantTag: 'Knees down',
          steps: [
            ExercisePhaseStep(
              title: 'Knees-Down Push-Ups',
              instruction: 'Keep body straight from knees to head, lower chest cleanly.',
              motionCue: MotionCue.pushupKnees,
              isRepBased: true,
              targetReps: 5,
              secondsPerRep: 2.2,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '8 reps',
          detailText: '8 reps · Knees down',
          variantTag: 'Knees down',
          steps: [
            ExercisePhaseStep(
              title: 'Knees-Down Push-Ups',
              instruction: 'Brace core and press evenly through both palms.',
              motionCue: MotionCue.pushupKnees,
              isRepBased: true,
              targetReps: 8,
              secondsPerRep: 2.2,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '12 reps',
          detailText: '12 reps · Standard',
          variantTag: 'Standard',
          steps: [
            ExercisePhaseStep(
              title: 'Standard Push-Ups',
              instruction: 'Rigid plank line from toes to shoulders on every rep.',
              motionCue: MotionCue.pushupStandard,
              isRepBased: true,
              targetReps: 12,
              secondsPerRep: 2.2,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '15 reps',
          detailText: '15 reps · Feet elevated',
          variantTag: 'Feet elevated',
          steps: [
            ExercisePhaseStep(
              title: 'Feet-Elevated Push-Ups',
              instruction: 'Elevate feet on a step or couch, keep core locked tight.',
              motionCue: MotionCue.pushupElevated,
              isRepBased: true,
              targetReps: 15,
              secondsPerRep: 2.2,
            ),
          ],
        ),
      },
    ),

    // 5. Standard plank
    StretchExercise(
      number: 5,
      id: 'standard_plank',
      name: 'Standard Plank',
      shortCue: 'Forearms and toes, body in straight line',
      description:
          'Set forearms parallel on the mat with elbows stacked directly under your shoulders. Step onto your toes, squeeze glutes and abs, and hold one straight line from head to heels without letting hips sag.',
      focusArea: 'Core Stability',
      block: RoutineBlock.plankMobility,
      motionId: ExerciseMotionId.standardPlank,
      previewCycleSeconds: 4.0,
      previewOptions: const [
        MotionPreviewOption('Forearm Hold', MotionCue.plankHold),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '15s',
          detailText: '15s straight-line hold',
          steps: [
            ExercisePhaseStep(
              title: 'Forearm Plank Hold',
              instruction: 'Elbows under shoulders, glutes & core braced.',
              motionCue: MotionCue.plankHold,
              durationSeconds: 15,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '25s',
          detailText: '25s straight-line hold',
          steps: [
            ExercisePhaseStep(
              title: 'Forearm Plank Hold',
              instruction: 'Push the floor away with your forearms and breathe steadily.',
              motionCue: MotionCue.plankHold,
              durationSeconds: 25,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '35s',
          detailText: '35s straight-line hold',
          steps: [
            ExercisePhaseStep(
              title: 'Forearm Plank Hold',
              instruction: 'Keep hips level with shoulders; steady nasal breathing.',
              motionCue: MotionCue.plankHold,
              durationSeconds: 35,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '45s',
          detailText: '45s straight-line hold',
          steps: [
            ExercisePhaseStep(
              title: 'Forearm Plank Hold',
              instruction: 'Maintain crisp form from heels through crown of head.',
              motionCue: MotionCue.plankHold,
              durationSeconds: 45,
            ),
          ],
        ),
      },
    ),

    // 6. Kneeling Cobra to Child's Pose
    StretchExercise(
      number: 6,
      id: 'childs_pose_to_cobra',
      name: 'Kneeling Cobra to Child\'s Pose',
      shortCue: 'Lift chest into Cobra with straight arms → glide hips back to heels in Child\'s Pose',
      description:
          'Start lifted in Cobra with hips lowered, arms straight, and chest open. Smoothly glide your hips back toward your heels with arms stretched forward into Child\'s Pose, then return forward to Cobra on every rep.',
      focusArea: 'Spine Flow',
      block: RoutineBlock.plankMobility,
      motionId: ExerciseMotionId.cobraToChildsPose,
      previewCycleSeconds: 3.8,
      previewOptions: const [
        MotionPreviewOption('Flow Cycle', MotionCue.cobraToChildsPose),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '5 reps',
          detailText: '5 smooth Cobra ↔ Child\'s Pose reps',
          steps: [
            ExercisePhaseStep(
              title: 'Cobra ↔ Child\'s Pose Flow',
              instruction: 'Start in Cobra with chest lifted, glide hips back to heels, return forward.',
              motionCue: MotionCue.cobraToChildsPose,
              isRepBased: true,
              targetReps: 5,
              secondsPerRep: 3.8,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '6 reps',
          detailText: '6 smooth Cobra ↔ Child\'s Pose reps',
          steps: [
            ExercisePhaseStep(
              title: 'Cobra ↔ Child\'s Pose Flow',
              instruction: 'Flow smoothly from open Cobra chest back into a deep Child\'s Pose reach.',
              motionCue: MotionCue.cobraToChildsPose,
              isRepBased: true,
              targetReps: 6,
              secondsPerRep: 3.8,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '8 reps',
          detailText: '8 smooth Cobra ↔ Child\'s Pose reps',
          steps: [
            ExercisePhaseStep(
              title: 'Cobra ↔ Child\'s Pose Flow',
              instruction: 'Inhale open in Cobra, exhale smoothly back into Child\'s Pose.',
              motionCue: MotionCue.cobraToChildsPose,
              isRepBased: true,
              targetReps: 8,
              secondsPerRep: 3.6,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '10 reps',
          detailText: '10 smooth Cobra ↔ Child\'s Pose reps',
          steps: [
            ExercisePhaseStep(
              title: 'Cobra ↔ Child\'s Pose Flow',
              instruction: 'Controlled full-spine articulation on every Cobra to Child\'s Pose rep.',
              motionCue: MotionCue.cobraToChildsPose,
              isRepBased: true,
              targetReps: 10,
              secondsPerRep: 3.5,
            ),
          ],
        ),
      },
    ),

    // 7. Neck rotations
    StretchExercise(
      number: 7,
      id: 'neck_rotations',
      name: 'Neck Rotations',
      shortCue: 'Right → left → ear right → ear left → roll F-R-B-L → reverse roll F-L-B-R',
      description:
          'Stand tall with relaxed shoulders. Turn head right, turn left, tilt ear to right shoulder, tilt to left shoulder, perform a slow circular roll front-right-back-left, then reverse direction front-left-back-right.',
      focusArea: 'Neck Mobility',
      block: RoutineBlock.standingFinisher,
      motionId: ExerciseMotionId.neckRotations,
      previewCycleSeconds: 12.0,
      previewOptions: const [
        MotionPreviewOption('Full Sequence', MotionCue.neckCycle),
        MotionPreviewOption('Turn Right', MotionCue.neckTurnRight),
        MotionPreviewOption('Turn Left', MotionCue.neckTurnLeft),
        MotionPreviewOption('Ear Right', MotionCue.neckTiltRight),
        MotionPreviewOption('Ear Left', MotionCue.neckTiltLeft),
        MotionPreviewOption('Slow Roll', MotionCue.neckRoll),
        MotionPreviewOption('Reverse Roll', MotionCue.neckRollReverse),
      ],
      prescriptions: {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '½ round',
          detailText: '1 light round (3s holds + 3s rolls both ways)',
          variantTag: '3s holds',
          steps: _neckRoundSteps(rounds: 1, holdSeconds: 3, rollSeconds: 3),
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '1 round',
          detailText: '1 round (4s holds + 4s rolls both ways)',
          variantTag: '4s holds',
          steps: _neckRoundSteps(rounds: 1, holdSeconds: 4, rollSeconds: 4),
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '1 deep round',
          detailText: '1 full round (5s holds + 6s rolls both ways)',
          variantTag: '5s holds',
          steps: _neckRoundSteps(rounds: 1, holdSeconds: 5, rollSeconds: 6),
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '2 rounds',
          detailText: '2 rounds (5s holds + 5s rolls both ways)',
          variantTag: '2 rounds',
          steps: _neckRoundSteps(rounds: 2, holdSeconds: 5, rollSeconds: 5),
        ),
      },
    ),

    // 8. Bending crossover toe touch
    StretchExercise(
      number: 8,
      id: 'crossover_toe_touch',
      name: 'Bending Crossover Toe Touch',
      shortCue: 'Bend over with legs spread apart, touch opposite toe while swinging other arm up',
      description:
          'Stand with your legs spread wide apart and bend forward at the hips. Reach one hand down to touch the opposite toe while swinging your other arm high up, then swing your arms back so the raised hand touches its opposite toe as the first arm swings up.',
      focusArea: 'Hamstrings & Back',
      block: RoutineBlock.standingFinisher,
      motionId: ExerciseMotionId.crossoverToeTouch,
      previewCycleSeconds: 3.2,
      previewOptions: const [
        MotionPreviewOption('Windmill Swing', MotionCue.toeTouchAlternating),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '6 reps',
          detailText: '6 wide-stance crossover swings (3 / side)',
          steps: [
            ExercisePhaseStep(
              title: 'Bending Crossover Toe Touches',
              instruction: 'Bend forward, touch opposite toe while swinging the other arm up.',
              motionCue: MotionCue.toeTouchAlternating,
              isRepBased: true,
              targetReps: 6,
              secondsPerRep: 2.8,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '8 reps',
          detailText: '8 wide-stance crossover swings (4 / side)',
          steps: [
            ExercisePhaseStep(
              title: 'Bending Crossover Toe Touches',
              instruction: 'Keep legs spread wide and swing arms smoothly side to side.',
              motionCue: MotionCue.toeTouchAlternating,
              isRepBased: true,
              targetReps: 8,
              secondsPerRep: 2.8,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '10 reps',
          detailText: '10 wide-stance crossover swings (5 / side)',
          steps: [
            ExercisePhaseStep(
              title: 'Bending Crossover Toe Touches',
              instruction: 'Alternate touching opposite toes while opening your chest.',
              motionCue: MotionCue.toeTouchAlternating,
              isRepBased: true,
              targetReps: 10,
              secondsPerRep: 2.6,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '12 reps',
          detailText: '12 wide-stance crossover swings (6 / side)',
          steps: [
            ExercisePhaseStep(
              title: 'Bending Crossover Toe Touches',
              instruction: 'Smooth windmill rotation every rep, reach high and touch low.',
              motionCue: MotionCue.toeTouchAlternating,
              isRepBased: true,
              targetReps: 12,
              secondsPerRep: 2.5,
            ),
          ],
        ),
      },
    ),

    // 9. Standing reverse fly
    StretchExercise(
      number: 9,
      id: 'standing_reverse_fly',
      name: 'Standing Reverse Fly',
      shortCue:
          'Stand tall, hinge slightly forward, squeeze shoulder blades pulling bent arms back',
      description:
          'Stand tall with feet hip-width apart and hinge slightly forward at the hips with a flat back. Keeping your arms slightly bent and close to your body, pull them back while squeezing your shoulder blades together cleanly on every rep.',
      focusArea: 'Upper Back & Rear Delts',
      block: RoutineBlock.standingFinisher,
      motionId: ExerciseMotionId.standingReverseFly,
      previewCycleSeconds: 2.4,
      previewOptions: const [
        MotionPreviewOption('Reverse Fly', MotionCue.standingReverseFly),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '6 reps',
          detailText: '6 controlled reverse flyes',
          steps: [
            ExercisePhaseStep(
              title: 'Standing Reverse Fly',
              instruction:
                  'Hinge slightly forward, keep arms slightly bent & close, squeeze shoulder blades back.',
              motionCue: MotionCue.standingReverseFly,
              isRepBased: true,
              targetReps: 6,
              secondsPerRep: 2.4,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '10 reps',
          detailText: '10 controlled reverse flyes',
          steps: [
            ExercisePhaseStep(
              title: 'Standing Reverse Fly',
              instruction:
                  'Keep arms slightly bent and close to your sides as you squeeze your upper back.',
              motionCue: MotionCue.standingReverseFly,
              isRepBased: true,
              targetReps: 10,
              secondsPerRep: 2.4,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '15 reps',
          detailText: '15 controlled reverse flyes',
          steps: [
            ExercisePhaseStep(
              title: 'Standing Reverse Fly',
              instruction:
                  'Brief pinch between the shoulder blades at the top of each rep.',
              motionCue: MotionCue.standingReverseFly,
              isRepBased: true,
              targetReps: 15,
              secondsPerRep: 2.3,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '20 reps',
          detailText: '20 controlled reverse flyes',
          steps: [
            ExercisePhaseStep(
              title: 'Standing Reverse Fly',
              instruction:
                  'Steady posture with slight hip hinge; keep arms tight and control the return.',
              motionCue: MotionCue.standingReverseFly,
              isRepBased: true,
              targetReps: 20,
              secondsPerRep: 2.2,
            ),
          ],
        ),
      },
    ),

    // 10. Left & right IT band stretch
    StretchExercise(
      number: 10,
      id: 'it_band_stretch',
      name: 'Left & Right IT Band Stretch',
      shortCue: 'Standing, cross one leg behind, lean to opposite side, hold',
      description:
          'Stand tall, step one leg behind the other, raise that same arm overhead, and gently lean your torso toward the opposite side until you feel a clean stretch along your outer hip and IT band.',
      focusArea: 'Outer Hip / IT Band',
      block: RoutineBlock.standingFinisher,
      motionId: ExerciseMotionId.itBandStretch,
      previewCycleSeconds: 5.6,
      previewOptions: const [
        MotionPreviewOption('Both Sides', MotionCue.itBandAlternating),
        MotionPreviewOption('Left IT Band', MotionCue.itBandLeft),
        MotionPreviewOption('Right IT Band', MotionCue.itBandRight),
      ],
      prescriptions: {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '3 / side',
          detailText: '3 Left + 3 Right side leans',
          steps: _itBandSteps(3),
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '5 / side',
          detailText: '5 Left + 5 Right side leans',
          steps: _itBandSteps(5),
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '7 / side',
          detailText: '7 Left + 7 Right side leans',
          steps: _itBandSteps(7),
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '10 / side',
          detailText: '10 Left + 10 Right side leans',
          steps: _itBandSteps(10),
        ),
      },
    ),

    // 11. Skipping scissors
    StretchExercise(
      number: 11,
      id: 'skipping_scissors',
      name: 'Skipping Scissors',
      shortCue: 'Jump and alternate legs front-to-back or side-to-side, steady rhythm',
      description:
          'Stay light on the balls of your feet and jump softly while alternating your legs front-to-back (or side-to-side) in crisp scissor switches. Keep your arms relaxed and maintain a steady breathing rhythm.',
      focusArea: 'Cardio Rhythm',
      block: RoutineBlock.standingFinisher,
      motionId: ExerciseMotionId.skippingScissors,
      previewCycleSeconds: 1.0,
      previewOptions: const [
        MotionPreviewOption('Steady Rhythm', MotionCue.skippingScissors),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '15 reps',
          detailText: '15 light scissor reps',
          steps: [
            ExercisePhaseStep(
              title: 'Skipping Scissors',
              instruction: 'Light bounces on balls of feet, alternate legs smoothly.',
              motionCue: MotionCue.skippingScissors,
              isRepBased: true,
              targetReps: 15,
              secondsPerRep: 1.0,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '20 reps',
          detailText: '20 steady scissor reps',
          steps: [
            ExercisePhaseStep(
              title: 'Skipping Scissors',
              instruction: 'Keep a steady, playful rhythm; soft knees on every landing.',
              motionCue: MotionCue.skippingScissors,
              isRepBased: true,
              targetReps: 20,
              secondsPerRep: 1.0,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '30 reps',
          detailText: '30 steady scissor reps',
          steps: [
            ExercisePhaseStep(
              title: 'Skipping Scissors',
              instruction: 'Crisp front-to-back switches, relaxed shoulders.',
              motionCue: MotionCue.skippingScissors,
              isRepBased: true,
              targetReps: 30,
              secondsPerRep: 1.0,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '40 reps',
          detailText: '40 energetic scissor reps',
          steps: [
            ExercisePhaseStep(
              title: 'Skipping Scissors',
              instruction: 'Maintain light, bouncy cadence without calf strain.',
              motionCue: MotionCue.skippingScissors,
              isRepBased: true,
              targetReps: 40,
              secondsPerRep: 1.0,
            ),
          ],
        ),
      },
    ),

    // 12. Squats
    StretchExercise(
      number: 12,
      id: 'squats',
      name: 'Squats',
      shortCue: 'Feet shoulder-width, sit back and down, chest up, knees track over toes',
      description:
          'Set your feet shoulder-width apart with toes slightly turned out. Sit your hips back and down while keeping your chest lifted and knees tracking over your toes, then drive through full feet to stand.',
      focusArea: 'Lower Body',
      block: RoutineBlock.standingFinisher,
      motionId: ExerciseMotionId.squats,
      previewCycleSeconds: 2.4,
      previewOptions: const [
        MotionPreviewOption('Bodyweight Squat', MotionCue.squats),
      ],
      prescriptions: const {
        RoutineTier.halfway: TierPrescription(
          targetSummary: '6 reps',
          detailText: '6 controlled squats',
          steps: [
            ExercisePhaseStep(
              title: 'Bodyweight Squats',
              instruction: 'Sit back and down, keep chest tall and knees tracking toes.',
              motionCue: MotionCue.squats,
              isRepBased: true,
              targetReps: 6,
              secondsPerRep: 2.4,
            ),
          ],
        ),
        RoutineTier.sweatless: TierPrescription(
          targetSummary: '10 reps',
          detailText: '10 controlled squats',
          steps: [
            ExercisePhaseStep(
              title: 'Bodyweight Squats',
              instruction: 'Smooth descent, drive evenly through heels to stand.',
              motionCue: MotionCue.squats,
              isRepBased: true,
              targetReps: 10,
              secondsPerRep: 2.4,
            ),
          ],
        ),
        RoutineTier.sweaty: TierPrescription(
          targetSummary: '15 reps',
          detailText: '15 controlled squats',
          steps: [
            ExercisePhaseStep(
              title: 'Bodyweight Squats',
              instruction: 'Hit parallel depth with proud chest on every rep.',
              motionCue: MotionCue.squats,
              isRepBased: true,
              targetReps: 15,
              secondsPerRep: 2.4,
            ),
          ],
        ),
        RoutineTier.intense: TierPrescription(
          targetSummary: '20 reps',
          detailText: '20 controlled squats',
          steps: [
            ExercisePhaseStep(
              title: 'Bodyweight Squats',
              instruction: 'Consistent controlled rhythm all the way to 20 — strong finish!',
              motionCue: MotionCue.squats,
              isRepBased: true,
              targetReps: 20,
              secondsPerRep: 2.3,
            ),
          ],
        ),
      },
    ),
  ];

  static StretchExercise? findById(String id) {
    for (final exercise in routine) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  static List<StretchExercise> byBlock(RoutineBlock block) =>
      routine.where((e) => e.block == block).toList();

  static int totalRoutineSeconds(RoutineTier tier) =>
      routine.fold(0, (sum, e) => sum + e.forTier(tier).totalEstimatedSeconds);

  static String formatDuration(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    if (mins == 0) return '${secs}s';
    if (secs == 0) return '${mins}m';
    return '${mins}m ${secs}s';
  }
}
