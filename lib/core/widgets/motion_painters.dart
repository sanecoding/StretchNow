import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:stretchnow/core/models/stretch_model.dart';

/// Renders an articulated, smooth 2D exercise demonstration for all 12 moves.
class ExerciseMotionPainter extends CustomPainter {
  final ExerciseMotionId motionId;
  final MotionCue cue;
  final double progress;
  final Color primaryColor;
  final Color accentColor;
  final bool isDark;
  final bool compact;
  final bool isPreview;

  ExerciseMotionPainter({
    required this.motionId,
    required this.cue,
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
    required this.isDark,
    this.compact = false,
    this.isPreview = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final ox = (size.width - side) / 2;
    final oy = (size.height - side) / 2;
    final s = (side / 240.0).clamp(0.32, 1.5);

    Offset pt(double nx, double ny) => Offset(ox + nx * side, oy + ny * side);

    final farColor = Color.lerp(
      primaryColor,
      isDark ? const Color(0xFF0F1016) : Colors.white,
      0.48,
    )!;
    final matColor = (isDark ? Colors.white : primaryColor).withValues(
      alpha: isDark ? 0.11 : 0.12,
    );
    final guideColor = accentColor.withValues(alpha: compact ? 0.45 : 0.72);
    final shadowColor =
        (isDark ? Colors.black : primaryColor).withValues(alpha: isDark ? 0.35 : 0.14);

    final ctx = _PaintContext(
      canvas: canvas,
      pt: pt,
      side: side,
      s: s,
      primary: primaryColor,
      far: farColor,
      accent: accentColor,
      matColor: matColor,
      guideColor: guideColor,
      shadowColor: shadowColor,
      isDark: isDark,
      compact: compact,
      isPreview: isPreview,
    );

    switch (motionId) {
      case ExerciseMotionId.spinalTwist:
        _paintSpinalTwist(ctx, progress, cue);
      case ExerciseMotionId.hollowBodyHold:
        _paintHollowBodyHold(ctx, progress, cue);
      case ExerciseMotionId.hamstringBridge:
        _paintHamstringBridge(ctx, progress);
      case ExerciseMotionId.pushUps:
        _paintPushUps(ctx, progress, cue);
      case ExerciseMotionId.standardPlank:
        _paintStandardPlank(ctx, progress);
      case ExerciseMotionId.cobraToChildsPose:
        _paintCobraToChildsPose(ctx, progress);
      case ExerciseMotionId.neckRotations:
        _paintNeckRotations(ctx, progress, cue);
      case ExerciseMotionId.crossoverToeTouch:
        _paintCrossoverToeTouch(ctx, progress);
      case ExerciseMotionId.standingReverseFly:
        _paintStandingReverseFly(ctx, progress);
      case ExerciseMotionId.itBandStretch:
        _paintItBandStretch(ctx, progress, cue);
      case ExerciseMotionId.skippingScissors:
        _paintSkippingScissors(ctx, progress);
      case ExerciseMotionId.squats:
        _paintSquats(ctx, progress);
    }
  }

  @override
  bool shouldRepaint(covariant ExerciseMotionPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.motionId != motionId ||
        oldDelegate.cue != cue ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.compact != compact;
  }
}

class _PaintContext {
  final Canvas canvas;
  final Offset Function(double, double) pt;
  final double side;
  final double s;
  final Color primary;
  final Color far;
  final Color accent;
  final Color matColor;
  final Color guideColor;
  final Color shadowColor;
  final bool isDark;
  final bool compact;
  final bool isPreview;

  _PaintContext({
    required this.canvas,
    required this.pt,
    required this.side,
    required this.s,
    required this.primary,
    required this.far,
    required this.accent,
    required this.matColor,
    required this.guideColor,
    required this.shadowColor,
    required this.isDark,
    required this.compact,
    required this.isPreview,
  });

  void drawFloorMat({double y = 0.785, double left = 0.08, double right = 0.92}) {
    final p1 = pt(left, y);
    final p2 = pt(right, y);
    final h = 8.0 * s;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(p1.dx, p1.dy - h / 2, p2.dx, p2.dy + h / 2),
      Radius.circular(h / 2),
    );
    canvas.drawRRect(rect, Paint()..color = matColor);
  }

  void drawVerticalMat({
    double left = 0.31,
    double right = 0.69,
    double top = 0.09,
    double bottom = 0.91,
  }) {
    final tl = pt(left, top);
    final br = pt(right, bottom);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(tl.dx, tl.dy, br.dx, br.dy),
        Radius.circular(18 * s),
      ),
      Paint()..color = matColor,
    );
  }

  void drawFloorShadow({
    double cx = 0.50,
    double y = 0.83,
    double rx = 0.16,
    double ry = 0.025,
  }) {
    final c = pt(cx, y);
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: rx * 2 * side,
        height: ry * 2 * side,
      ),
      Paint()..color = shadowColor,
    );
  }

  void drawLimb(Offset a, Offset b, double thickness, Color color) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = thickness * s
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  void drawCurvedSpine(
    Offset hip,
    Offset control,
    Offset shoulder,
    double thickness,
    Color color,
  ) {
    final path = Path()
      ..moveTo(hip.dx, hip.dy)
      ..quadraticBezierTo(control.dx, control.dy, shoulder.dx, shoulder.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = thickness * s
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  void drawHead(
    Offset center, {
    double radius = 13.5,
    Color? color,
    double yaw = 0.0,
    double tilt = 0.0,
    double pitch = 0.0,
    bool showDirectionDot = false,
  }) {
    final c = color ?? primary;
    final r = radius * s;
    canvas.drawCircle(center, r, Paint()..color = c);
    if (showDirectionDot) {
      // Fade facial features slightly as head tilts far back looking up
      final visibility = (1.0 - math.max(0.0, -pitch - 0.35) * 0.9).clamp(0.25, 1.0);
      final featureColor = (isDark
              ? const Color(0xFF14131A)
              : Colors.white.withValues(alpha: 0.92))
          .withValues(alpha: visibility);
      final cosT = math.cos(tilt);
      final sinT = math.sin(tilt);
      Offset rot(double lx, double ly) => Offset(
            center.dx + lx * cosT - ly * sinT,
            center.dy + lx * sinT + ly * cosT,
          );

      final noseLocalX = yaw * r * 0.58;
      final pitchShift = pitch * r * 0.44;
      canvas.drawCircle(
        rot(noseLocalX, r * 0.06 + pitchShift),
        2.3 * s,
        Paint()..color = featureColor,
      );
      // Subtle eye pair
      final eyeOffset = 3.6 * s * (1 - yaw.abs() * 0.45);
      canvas.drawCircle(
        rot(noseLocalX - eyeOffset, -r * 0.16 + pitchShift),
        1.5 * s,
        Paint()..color = featureColor,
      );
      canvas.drawCircle(
        rot(noseLocalX + eyeOffset, -r * 0.16 + pitchShift),
        1.5 * s,
        Paint()..color = featureColor,
      );
    }
  }

  void drawJoint(Offset p, double radius, [Color? color]) {
    if (compact) return;
    canvas.drawCircle(
      p,
      radius * s,
      Paint()..color = (color ?? accent).withValues(alpha: 0.85),
    );
  }

  void drawGlowBand(Offset a, Offset b, double width) {
    if (compact) return;
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = accent.withValues(alpha: 0.28)
        ..strokeWidth = width * s
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  void drawCurvedArrow(
    Offset center,
    double rx,
    double ry,
    double startAngle,
    double sweepAngle,
  ) {
    if (compact) return;
    final rect = Rect.fromCenter(
      center: center,
      width: rx * 2 * side,
      height: ry * 2 * side,
    );
    final paint = Paint()
      ..color = guideColor
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

    // Arrowhead at end of arc
    final endAngle = startAngle + sweepAngle;
    final tip = Offset(
      center.dx + rx * side * math.cos(endAngle),
      center.dy + ry * side * math.sin(endAngle),
    );
    final tangentAngle =
        endAngle + (sweepAngle >= 0 ? math.pi / 2 : -math.pi / 2);
    final headLen = 6.5 * s;
    for (final spread in [-0.55, 0.55]) {
      final wing = Offset(
        tip.dx - headLen * math.cos(tangentAngle + spread),
        tip.dy - headLen * math.sin(tangentAngle + spread),
      );
      canvas.drawLine(tip, wing, paint);
    }
  }

  /// Draws a side-profile head lying face-up with a clear upward nose and eye
  /// oriented away from the floor toward the ceiling/toes.
  void drawSupineProfileHead(
    Offset center,
    Offset neck, {
    double radius = 13.0,
  }) {
    final r = radius * s;
    final axis = center - neck;
    final len = axis.distance;
    final u = len > 1e-6 ? axis / len : const Offset(-1, 0);
    // Screen coordinates: +y is down, so for head on the left looking up
    // toward ceiling & toes on the right, normal n = (-u.dy, u.dx) points up/right.
    final n = Offset(-u.dy, u.dx);

    canvas.drawCircle(center, r, Paint()..color = primary);
    canvas.drawCircle(
      center + n * r * 0.90 + u * r * 0.04,
      3.1 * s,
      Paint()..color = primary,
    );

    final featureColor =
        isDark ? const Color(0xFF14131A) : Colors.white.withValues(alpha: 0.94);
    canvas.drawCircle(
      center + n * r * 0.42 + u * r * 0.28,
      1.9 * s,
      Paint()..color = featureColor,
    );
  }
}

double _easePingPong(double t) {
  final tri = t <= 0.5 ? t * 2.0 : (1.0 - t) * 2.0;
  return Curves.easeInOut.transform(tri.clamp(0.0, 1.0));
}

double _easeHoldPingPong(double t) {
  if (t < 0.22) return Curves.easeInOut.transform((t / 0.22).clamp(0.0, 1.0));
  if (t <= 0.78) return 1.0;
  return 1.0 - Curves.easeInOut.transform(((t - 0.78) / 0.22).clamp(0.0, 1.0));
}

double _easeInOut(double t) => Curves.easeInOut.transform(t.clamp(0.0, 1.0));

Offset _lerp(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

// -----------------------------------------------------------------------------
// 1. SPINAL TWIST (Elevated 3/4 overhead view on vertical mat)
// -----------------------------------------------------------------------------
void _paintSpinalTwist(_PaintContext ctx, double t, MotionCue cue) {
  ctx.drawVerticalMat(left: 0.30, right: 0.70, top: 0.08, bottom: 0.90);

  double kneeDir; // -1 = left, +1 = right
  final breath = math.sin(t * math.pi * 6) * 0.02;
  if (cue == MotionCue.twistLeft) {
    final hold = _easeHoldPingPong(t);
    kneeDir = -(hold * 0.95 + (hold > 0.85 ? breath : 0.0));
  } else if (cue == MotionCue.twistRight) {
    final hold = _easeHoldPingPong(t);
    kneeDir = hold * 0.95 + (hold > 0.85 ? breath : 0.0);
  } else {
    // Full L <-> R sweep with gentle pauses on each side (left first to match badge)
    final wave = -math.sin(t * math.pi * 2);
    kneeDir = wave.sign * Curves.easeInOut.transform(wave.abs());
  }

  final pt = ctx.pt;
  final head = pt(0.50, 0.20);
  final shoulderL = pt(0.39, 0.33);
  final shoulderR = pt(0.61, 0.33);
  final handL = pt(0.14, 0.36);
  final handR = pt(0.86, 0.36);
  final chest = pt(0.50, 0.34);
  final pelvis = pt(0.50 + kneeDir * 0.025, 0.54);

  // Arms out in T
  ctx.drawLimb(shoulderL, handL, 8.5, ctx.primary);
  ctx.drawLimb(shoulderR, handR, 8.5, ctx.primary);
  ctx.drawLimb(shoulderL, shoulderR, 12, ctx.primary);

  // Torso
  ctx.drawCurvedSpine(
    pelvis,
    pt(0.50 + kneeDir * 0.015, 0.45),
    chest,
    17.5,
    ctx.primary,
  );

  // Bent legs dropping together (far leg offset subtly beneath near leg)
  final kneeTop = pt(0.50 + kneeDir * 0.24, 0.62 - kneeDir.abs() * 0.02);
  final footTop = pt(0.50 + kneeDir * 0.14, 0.79);
  final kneeBot = pt(0.50 + kneeDir * 0.22, 0.65 - kneeDir.abs() * 0.02);
  final footBot = pt(0.50 + kneeDir * 0.12, 0.82);

  // Bottom leg (far)
  ctx.drawLimb(pelvis, kneeBot, 11.5, ctx.far);
  ctx.drawLimb(kneeBot, footBot, 9.5, ctx.far);
  // Top leg (near)
  ctx.drawLimb(pelvis, kneeTop, 12.0, ctx.primary);
  ctx.drawLimb(kneeTop, footTop, 10.0, ctx.primary);

  // Neck & head looking gently away from knees
  ctx.drawLimb(chest, head, 8.5, ctx.primary);
  ctx.drawHead(
    head,
    radius: 13.0,
    yaw: -kneeDir * 0.45,
    showDirectionDot: !ctx.compact,
  );

  // Motion guide arc
  if (kneeDir.abs() > 0.18) {
    final arcSweep = kneeDir > 0 ? 0.85 : -0.85;
    ctx.drawCurvedArrow(pt(0.50, 0.57), 0.24, 0.10, math.pi * 0.5 - arcSweep * 0.4, arcSweep);
  }
}

// -----------------------------------------------------------------------------
// 2. HOLLOW BODY HOLD (Side profile on horizontal mat)
// -----------------------------------------------------------------------------
void _paintHollowBodyHold(_PaintContext ctx, double t, MotionCue cue) {
  ctx.drawFloorMat(y: 0.785);

  double holdAmt;
  if (cue == MotionCue.restFlat) {
    holdAmt = 0.0;
  } else if (ctx.isPreview) {
    // Smoothly lift, hold steady, lower
    if (t < 0.2) {
      holdAmt = _easeInOut(t / 0.2);
    } else if (t < 0.78) {
      holdAmt = 1.0;
    } else {
      holdAmt = 1.0 - _easeInOut((t - 0.78) / 0.22);
    }
  } else {
    final enter = _easeInOut((t / 0.12).clamp(0.0, 1.0));
    holdAmt = enter;
  }

  final breath = math.sin(t * math.pi * 8) * 0.005;
  final pt = ctx.pt;

  // Flat supine rest vs banana hollow dish (face & toes clearly pointing UP)
  final lowBack = pt(0.47, 0.75 + (1 - holdAmt) * 0.005);
  final shoulders = _lerp(pt(0.30, 0.745), pt(0.31, 0.625 + breath), holdAmt);
  final head = _lerp(pt(0.21, 0.715), pt(0.24, 0.53 + breath), holdAmt);
  // Arms extend along ear/back line without covering the upward-facing face
  final elbow = _lerp(pt(0.20, 0.76), pt(0.175, 0.59 + breath), holdAmt);
  final hand = _lerp(pt(0.11, 0.76), pt(0.085, 0.535 + breath), holdAmt);

  final pelvis = _lerp(pt(0.57, 0.75), pt(0.57, 0.735), holdAmt);
  final knee = _lerp(pt(0.71, 0.75), pt(0.71, 0.685 - breath), holdAmt);
  final ankle = _lerp(pt(0.84, 0.75), pt(0.845, 0.615 - breath), holdAmt);
  final toe = _lerp(pt(0.85, 0.695), pt(0.86, 0.56 - breath), holdAmt);

  // Far arm & far leg
  ctx.drawLimb(shoulders, elbow, 7.5, ctx.far);
  ctx.drawLimb(elbow, hand, 6.5, ctx.far);
  ctx.drawLimb(pelvis, knee, 11.5, ctx.far);
  ctx.drawLimb(knee, ankle, 9.5, ctx.far);
  ctx.drawLimb(ankle, toe, 5.8, ctx.far);

  // Lower-back contact glow when engaged
  if (holdAmt > 0.5) {
    ctx.drawGlowBand(pt(0.41, 0.77), pt(0.55, 0.77), 7.5);
  }

  // Spine + pelvis
  ctx.drawCurvedSpine(pelvis, lowBack, shoulders, 16.5, ctx.primary);

  // Near leg with upward-pointing toes
  ctx.drawLimb(pelvis, knee, 12.0, ctx.primary);
  ctx.drawLimb(knee, ankle, 9.8, ctx.primary);
  ctx.drawLimb(ankle, toe, 6.2, ctx.primary);

  // Neck, upward-facing profile head & near arm overhead
  ctx.drawLimb(shoulders, head, 8.0, ctx.primary);
  ctx.drawSupineProfileHead(head, shoulders, radius: 13.0);
  ctx.drawLimb(shoulders, elbow, 8.2, ctx.primary);
  ctx.drawLimb(elbow, hand, 7.0, ctx.primary);
}

// -----------------------------------------------------------------------------
// 3. HAMSTRING BRIDGE (Side profile on horizontal mat)
// -----------------------------------------------------------------------------
void _paintHamstringBridge(_PaintContext ctx, double t) {
  ctx.drawFloorMat(y: 0.785);

  // Smooth lift, brief top squeeze, controlled lower
  double lift;
  if (t < 0.36) {
    lift = _easeInOut(t / 0.36);
  } else if (t < 0.56) {
    lift = 1.0;
  } else {
    lift = 1.0 - _easeInOut((t - 0.56) / 0.44);
  }

  final pt = ctx.pt;
  final head = pt(0.19, 0.725);
  final shoulders = pt(0.28, 0.745);
  final foot = pt(0.77, 0.76);
  final knee = _lerp(pt(0.65, 0.49), pt(0.66, 0.46), lift);
  final hips = _lerp(pt(0.51, 0.75), pt(0.49, 0.52), lift);
  final hand = pt(0.53, 0.765);

  // Far leg
  ctx.drawLimb(hips, knee, 12.0, ctx.far);
  ctx.drawLimb(knee, foot, 10.0, ctx.far);

  if (lift > 0.35) {
    ctx.drawGlowBand(hips, knee, 8.0);
  }

  // Spine from hips to anchored shoulders
  ctx.drawCurvedSpine(
    hips,
    _lerp(pt(0.40, 0.75), pt(0.39, 0.635), lift),
    shoulders,
    16.5,
    ctx.primary,
  );

  // Near leg
  ctx.drawLimb(hips, knee, 12.5, ctx.primary);
  ctx.drawLimb(knee, foot, 10.2, ctx.primary);

  // Arm resting on mat
  ctx.drawLimb(shoulders, hand, 8.0, ctx.primary);

  // Neck & head
  ctx.drawLimb(shoulders, head, 8.5, ctx.primary);
  ctx.drawHead(head, radius: 12.5);

  // Upward motion cue
  if (t < 0.50) {
    ctx.drawCurvedArrow(pt(0.49, 0.64), 0.05, 0.08, math.pi * 0.75, -math.pi * 0.5);
  }
}

// -----------------------------------------------------------------------------
// 4. PUSH-UPS (Knees down -> Standard -> Feet elevated)
// -----------------------------------------------------------------------------
void _paintPushUps(_PaintContext ctx, double t, MotionCue cue) {
  ctx.drawFloorMat(y: 0.785);

  final dip = _easePingPong(t);
  final pt = ctx.pt;

  final hand = pt(0.71, 0.76);
  final shoulders = _lerp(pt(0.69, 0.48), pt(0.69, 0.675), dip);
  final elbow = _lerp(pt(0.69, 0.62), pt(0.58, 0.66), dip);
  final head = shoulders + Offset(0.085 * ctx.side, -0.055 * ctx.side);

  late final Offset anchorPivot;
  Offset? lowerShinEnd;

  if (cue == MotionCue.pushupKnees) {
    anchorPivot = pt(0.33, 0.755); // knees on mat
    lowerShinEnd = pt(0.21, 0.64); // calves angled up
  } else if (cue == MotionCue.pushupElevated) {
    // Draw elevated bench/step block at left
    final boxTl = pt(0.09, 0.59);
    final boxBr = pt(0.25, 0.78);
    ctx.canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(boxTl.dx, boxTl.dy, boxBr.dx, boxBr.dy),
        Radius.circular(6 * ctx.s),
      ),
      Paint()..color = ctx.accent.withValues(alpha: 0.25),
    );
    anchorPivot = pt(0.20, 0.575); // feet elevated on step
  } else {
    anchorPivot = pt(0.18, 0.755); // toes on mat
  }

  final hips = _lerp(anchorPivot, shoulders, 0.48);

  // Far arm behind torso
  ctx.drawLimb(shoulders, elbow + Offset(5 * ctx.s, -2 * ctx.s), 7.8, ctx.far);
  ctx.drawLimb(elbow + Offset(5 * ctx.s, -2 * ctx.s), hand, 7.0, ctx.far);

  // Legs + torso straight plank alignment
  if (lowerShinEnd != null) {
    ctx.drawLimb(anchorPivot, lowerShinEnd, 9.5, ctx.far);
    ctx.drawLimb(anchorPivot, lowerShinEnd, 10.0, ctx.primary);
  }
  ctx.drawLimb(anchorPivot, hips, 11.5, ctx.primary);
  ctx.drawLimb(hips, shoulders, 16.0, ctx.primary);

  // Neck & head
  ctx.drawLimb(shoulders, head, 8.2, ctx.primary);
  ctx.drawHead(head, radius: 12.0);

  // Near arm
  ctx.drawLimb(shoulders, elbow, 8.5, ctx.primary);
  ctx.drawLimb(elbow, hand, 7.6, ctx.primary);
}

// -----------------------------------------------------------------------------
// 6. STANDARD PLANK (Side profile on forearms & toes)
// -----------------------------------------------------------------------------
void _paintStandardPlank(_PaintContext ctx, double t) {
  ctx.drawFloorMat(y: 0.785);

  final breath = math.sin(t * math.pi * 4) * 0.008;
  final pt = ctx.pt;

  final toes = pt(0.17, 0.755);
  final knees = pt(0.31, 0.665);
  final hips = pt(0.45, 0.57 + breath * 0.5);
  final shoulders = pt(0.66, 0.55 + breath);
  final elbow = pt(0.66, 0.755);
  final hand = pt(0.78, 0.76);
  final head = pt(0.77, 0.50 + breath);

  // Far leg & arm
  ctx.drawLimb(toes, knees, 9.8, ctx.far);
  ctx.drawLimb(knees, hips, 11.5, ctx.far);
  ctx.drawLimb(shoulders, elbow + Offset(4 * ctx.s, 0), 7.8, ctx.far);

  // Core alignment glow
  ctx.drawGlowBand(hips, shoulders, 10.0);

  // Near leg & torso
  ctx.drawLimb(toes, knees, 10.2, ctx.primary);
  ctx.drawLimb(knees, hips, 12.0, ctx.primary);
  ctx.drawLimb(hips, shoulders, 16.5, ctx.primary);

  // Near forearm
  ctx.drawLimb(shoulders, elbow, 8.6, ctx.primary);
  ctx.drawLimb(elbow, hand, 8.0, ctx.primary);

  // Neck & head looking softly down toward hands
  ctx.drawLimb(shoulders, head, 8.2, ctx.primary);
  ctx.drawHead(head, radius: 12.2);
}

// -----------------------------------------------------------------------------
// 6. KNEELING COBRA TO CHILD'S POSE (Starts lifted in Cobra, slides to Child's Pose)
// -----------------------------------------------------------------------------
void _paintCobraToChildsPose(_PaintContext ctx, double t) {
  ctx.drawFloorMat(y: 0.785);

  final flow = 1.0 - _easePingPong(t); // 1 = Cobra (start/end), 0 = Child's Pose
  final pt = ctx.pt;

  final foot = _lerp(pt(0.17, 0.755), pt(0.12, 0.755), flow);
  final knee = _lerp(pt(0.32, 0.755), pt(0.28, 0.755), flow);
  final hips = _lerp(pt(0.23, 0.60), pt(0.46, 0.735), flow);
  final spineCtrl = _lerp(pt(0.36, 0.59), pt(0.61, 0.655), flow);
  final shoulders = _lerp(pt(0.49, 0.665), pt(0.66, 0.455), flow);
  final head = _lerp(pt(0.55, 0.70), pt(0.71, 0.34), flow);
  final hand = _lerp(pt(0.79, 0.76), pt(0.69, 0.76), flow);
  final elbow = _lerp(pt(0.65, 0.735), pt(0.68, 0.61), flow);

  // Far leg & arm
  ctx.drawLimb(foot, knee, 9.5, ctx.far);
  ctx.drawLimb(knee, hips, 11.2, ctx.far);
  ctx.drawLimb(shoulders, elbow, 7.6, ctx.far);
  ctx.drawLimb(elbow, hand, 7.0, ctx.far);

  // Near leg
  ctx.drawLimb(foot, knee, 10.0, ctx.primary);
  ctx.drawLimb(knee, hips, 11.8, ctx.primary);

  // Flowing spine curve
  ctx.drawCurvedSpine(hips, spineCtrl, shoulders, 16.5, ctx.primary);

  // Near arm
  ctx.drawLimb(shoulders, elbow, 8.4, ctx.primary);
  ctx.drawLimb(elbow, hand, 7.6, ctx.primary);

  // Neck & head
  ctx.drawLimb(shoulders, head, 8.0, ctx.primary);
  ctx.drawHead(head, radius: 12.0);

  if (flow > 0.15 && flow < 0.85) {
    final goingBack = t < 0.5;
    ctx.drawCurvedArrow(
      pt(0.56, 0.52),
      0.16,
      0.14,
      goingBack ? -math.pi * 0.35 : -math.pi * 0.85,
      goingBack ? -math.pi * 0.5 : math.pi * 0.5,
    );
  }
}

// -----------------------------------------------------------------------------
// 7. NECK ROTATIONS (Sculpted front upper-body bust with 3D head kinematics)
// -----------------------------------------------------------------------------
void _paintNeckRotations(_PaintContext ctx, double t, MotionCue cue) {
  final pt = ctx.pt;

  double yaw = 0.0; // -1 left, +1 right
  double tilt = 0.0; // -1 tilt left, +1 tilt right
  double pitch = 0.0; // +1 chin tucked down (front), -1 chin lifted (back)
  double rollShiftX = 0.0;
  double rollDropY = 0.0;
  double rollAngle = 0.0;
  bool showRollHalo = false;
  bool isReverseRoll = false;

  void applyRoll(double angle, {double weight = 1.0}) {
    rollAngle = angle;
    showRollHalo = true;
    tilt = math.sin(angle) * 0.62 * weight;
    pitch = math.cos(angle) * 0.85 * weight;
    // Gentle coupled gaze along the circle rather than an abrupt 75 deg twist
    yaw = math.sin(angle) * 0.24 * weight;
    rollShiftX = math.sin(angle) * 0.028 * weight;
    rollDropY = math.cos(angle) * 0.036 * weight;
  }

  double singleCueCurve(double phase) => ctx.isPreview
      ? _easeHoldPingPong(phase)
      : _easeInOut((phase / 0.25).clamp(0.0, 1.0));

  const maxLateralTilt = 0.88;
  if (cue == MotionCue.neckTurnRight) {
    yaw = singleCueCurve(t) * 0.95;
  } else if (cue == MotionCue.neckTurnLeft) {
    yaw = -singleCueCurve(t) * 0.95;
  } else if (cue == MotionCue.neckTiltRight) {
    tilt = singleCueCurve(t) * maxLateralTilt;
  } else if (cue == MotionCue.neckTiltLeft) {
    tilt = -singleCueCurve(t) * maxLateralTilt;
  } else if (cue == MotionCue.neckRoll) {
    applyRoll(t * math.pi * 2);
  } else if (cue == MotionCue.neckRollReverse) {
    isReverseRoll = true;
    applyRoll(-t * math.pi * 2);
  } else {
    // Seamless 6-stage preview loop matching ExerciseMotionPlayer phase badges
    if (t < 0.12) {
      yaw = _easeHoldPingPong(t / 0.12) * 0.95;
    } else if (t < 0.24) {
      yaw = -_easeHoldPingPong((t - 0.12) / 0.12) * 0.95;
    } else if (t < 0.36) {
      tilt = _easeHoldPingPong((t - 0.24) / 0.12) * maxLateralTilt;
    } else if (t < 0.48) {
      tilt = -_easeHoldPingPong((t - 0.36) / 0.12) * maxLateralTilt;
    } else if (t < 0.74) {
      final rollT = (t - 0.48) / 0.26;
      // Smoothly tuck chin down into Front before rolling so there is no jump
      final entryWeight = rollT < 0.14 ? _easeInOut(rollT / 0.14) : 1.0;
      final angle = rollT < 0.14
          ? 0.0
          : _easeInOut((rollT - 0.14) / 0.86) * math.pi * 2;
      applyRoll(angle, weight: entryWeight);
    } else {
      isReverseRoll = true;
      final rollT = (t - 0.74) / 0.26;
      // Smoothly lift chin back to neutral upright at loop end
      final exitWeight = rollT > 0.86 ? 1.0 - _easeInOut((rollT - 0.86) / 0.14) : 1.0;
      final angle = rollT > 0.86
          ? -math.pi * 2
          : -_easeInOut(rollT / 0.86) * math.pi * 2;
      applyRoll(angle, weight: exitWeight);
    }
  }

  // Smooth anatomical upper bust & relaxed trapezius/shoulders silhouette
  final bustPath = Path()
    ..moveTo(pt(0.24, 0.91).dx, pt(0.24, 0.91).dy)
    ..quadraticBezierTo(
      pt(0.245, 0.71).dx,
      pt(0.245, 0.71).dy,
      pt(0.355, 0.655).dx,
      pt(0.355, 0.655).dy,
    )
    ..quadraticBezierTo(
      pt(0.435, 0.62).dx,
      pt(0.435, 0.62).dy,
      pt(0.452, 0.575).dx,
      pt(0.452, 0.575).dy,
    )
    ..lineTo(pt(0.548, 0.575).dx, pt(0.548, 0.575).dy)
    ..quadraticBezierTo(
      pt(0.565, 0.62).dx,
      pt(0.565, 0.62).dy,
      pt(0.645, 0.655).dx,
      pt(0.645, 0.655).dy,
    )
    ..quadraticBezierTo(
      pt(0.755, 0.71).dx,
      pt(0.755, 0.71).dy,
      pt(0.76, 0.91).dx,
      pt(0.76, 0.91).dy,
    )
    ..close();
  ctx.canvas.drawPath(bustPath, Paint()..color = ctx.primary);

  // Subtle clavicle accent line on chest
  final detailColor = ctx.isDark
      ? const Color(0xFF14131A)
      : Colors.white.withValues(alpha: 0.92);
  ctx.canvas.drawLine(
    pt(0.475, 0.65),
    pt(0.35, 0.678),
    Paint()
      ..color = detailColor.withValues(alpha: 0.24)
      ..strokeWidth = 2.0 * ctx.s
      ..strokeCap = StrokeCap.round,
  );
  ctx.canvas.drawLine(
    pt(0.525, 0.65),
    pt(0.65, 0.678),
    Paint()
      ..color = detailColor.withValues(alpha: 0.24)
      ..strokeWidth = 2.0 * ctx.s
      ..strokeCap = StrokeCap.round,
  );

  // Proportional curved cervical neck pivoting deeper laterally on ear-to-shoulder tilts
  final neckBase = pt(0.50, 0.585);
  final arcX = showRollHalo ? 0.130 : 0.168;
  final pivotY = showRollHalo ? 0.545 : 0.580;
  final arcY = showRollHalo ? 0.142 : 0.177;
  final headCenter = pt(
    0.50 + math.sin(tilt) * arcX + rollShiftX,
    pivotY - math.cos(tilt) * arcY + rollDropY,
  );
  final neckTop = headCenter +
      Offset(-math.sin(tilt) * 14.0 * ctx.s, math.cos(tilt) * 14.0 * ctx.s);
  final neckCtrl = pt(
    0.50 + math.sin(tilt) * (showRollHalo ? 0.040 : 0.058) + rollShiftX * 0.5,
    0.525 + 0.015 * tilt.abs(),
  );
  ctx.drawCurvedSpine(neckBase, neckCtrl, neckTop, 19.5, ctx.primary);

  // Opposite-side cervical stretch highlight during turns & lateral tilts
  if (!showRollHalo && (tilt.abs() > 0.20 || yaw.abs() > 0.35)) {
    final stretchSign = tilt.abs() > 0.20 ? -tilt.sign : -yaw.sign;
    ctx.drawGlowBand(
      pt(0.50 + stretchSign * 0.068, 0.625),
      neckTop + Offset(stretchSign * 11.0 * ctx.s, 0),
      8.5,
    );
  }

  // Sculpted 3D head with tapered jawline, perspective ears, and foreshortened features
  final rx = 21.5 * ctx.s;
  final crownY = -24.5 * ctx.s;
  final chinY = (26.5 + pitch * 3.0) * ctx.s;
  final thetaNose = yaw * 1.05;
  final sinYaw = math.sin(thetaNose);
  final cosYaw = math.cos(thetaNose);
  final jawShiftX = sinYaw * 3.2 * ctx.s;

  ctx.canvas.save();
  ctx.canvas.translate(headCenter.dx, headCenter.dy);
  ctx.canvas.rotate(tilt);

  // Perspective ears: edge ears sit behind the skull, while turned-forward ears overlay the cheek
  final earY = (2.0 - pitch * 3.5) * ctx.s;
  final earRx = 3.8 * ctx.s;
  final earRy = 6.2 * ctx.s;
  final cheekEarColor = Color.lerp(ctx.primary, detailColor, 0.34)!;
  void drawEar(double sideSign, {required bool foregroundPass}) {
    // sideSign: -1 viewer-left, +1 viewer-right
    final earAngle = thetaNose + sideSign * (math.pi / 2);
    final depthCos = math.cos(earAngle); // >0 facing camera
    if (depthCos < -0.35) return;
    final isForeground = depthCos > 0.15;
    if (isForeground != foregroundPass) return;
    final earX = rx * math.sin(earAngle) * (isForeground ? 0.96 : 1.02);
    final widthScale = 0.45 + 0.55 * depthCos.clamp(0.0, 1.0);
    ctx.canvas.drawOval(
      Rect.fromCenter(
        center: Offset(earX, earY),
        width: earRx * 2 * widthScale,
        height: earRy * 2,
      ),
      Paint()..color = isForeground ? cheekEarColor : ctx.far,
    );
  }

  drawEar(-1.0, foregroundPass: false);
  drawEar(1.0, foregroundPass: false);

  // Cranial dome smoothly tapering into chin/jawline
  final headPath = Path()
    ..moveTo(0, crownY)
    ..cubicTo(
      rx * 0.98,
      crownY,
      rx * 1.04,
      -4.0 * ctx.s,
      rx * 0.84 + jawShiftX * 0.4,
      11.5 * ctx.s,
    )
    ..cubicTo(
      rx * 0.62 + jawShiftX * 0.85,
      chinY * 0.88,
      rx * 0.30 + jawShiftX,
      chinY,
      jawShiftX,
      chinY,
    )
    ..cubicTo(
      -rx * 0.30 + jawShiftX,
      chinY,
      -rx * 0.62 + jawShiftX * 0.85,
      chinY * 0.88,
      -rx * 0.84 + jawShiftX * 0.4,
      11.5 * ctx.s,
    )
    ..cubicTo(
      -rx * 1.04,
      -4.0 * ctx.s,
      -rx * 0.98,
      crownY,
      0,
      crownY,
    )
    ..close();
  ctx.canvas.drawPath(headPath, Paint()..color = ctx.primary);
  drawEar(-1.0, foregroundPass: true);
  drawEar(1.0, foregroundPass: true);

  // Facial features projected onto spherical front with natural pitch/yaw foreshortening
  final visibility =
      (1.0 - math.max(0.0, -pitch - 0.32) * 0.82).clamp(0.24, 1.0);
  final featPaint = Paint()..color = detailColor.withValues(alpha: visibility);
  final pitchOffset = pitch * 9.5 * ctx.s;

  // Nose bridge & tip
  final noseX = sinYaw * rx * 0.86;
  final noseTopY = -3.0 * ctx.s + pitchOffset;
  final noseTipY = 4.5 * ctx.s + pitchOffset;
  ctx.canvas.drawLine(
    Offset(noseX * 0.92, noseTopY),
    Offset(noseX, noseTipY),
    Paint()
      ..color = detailColor.withValues(alpha: visibility * 0.85)
      ..strokeWidth = 2.1 * ctx.s
      ..strokeCap = StrokeCap.round,
  );
  ctx.canvas.drawCircle(Offset(noseX, noseTipY), 1.9 * ctx.s, featPaint);

  // Spherical eyes (far eye narrows and tucks naturally near full profile)
  const eyeSpreadAngle = 0.34;
  for (final eyeSign in [-1.0, 1.0]) {
    final eyeAngle = thetaNose + eyeSign * eyeSpreadAngle;
    final facing = math.cos(eyeAngle);
    if (facing <= 0.14) continue;
    final ex = math.sin(eyeAngle) * rx * 0.86;
    final ey = -4.8 * ctx.s + pitchOffset;
    final ew = (2.2 * facing + 1.0) * ctx.s;
    final eh = 2.8 * ctx.s;
    ctx.canvas.drawOval(
      Rect.fromCenter(center: Offset(ex, ey), width: ew, height: eh),
      Paint()
        ..color = detailColor.withValues(
          alpha: visibility * (facing * 1.15).clamp(0.0, 1.0),
        ),
    );
  }

  // Subtle mouth hint below nose that hides gently at steep back extension
  if (cosYaw > 0.20) {
    final mouthX = sinYaw * rx * 0.72;
    final mouthY = 12.2 * ctx.s + pitchOffset * 0.88;
    final mouthW = 4.8 * cosYaw * ctx.s;
    ctx.canvas.drawLine(
      Offset(mouthX - mouthW, mouthY),
      Offset(mouthX + mouthW, mouthY),
      Paint()
        ..color = detailColor.withValues(alpha: visibility * 0.45)
        ..strokeWidth = 1.6 * ctx.s
        ..strokeCap = StrokeCap.round,
    );
  }

  ctx.canvas.restore();

  // Motion guide arcs (kept well clear of facial features)
  if (showRollHalo) {
    ctx.drawCurvedArrow(
      pt(0.50, 0.405),
      0.195,
      0.145,
      isReverseRoll ? math.pi * 0.45 : math.pi * 0.55,
      isReverseRoll ? math.pi * 1.65 : -math.pi * 1.65,
    );
    if (!ctx.compact) {
      final beadPos = pt(
        0.50 + math.sin(rollAngle) * 0.195,
        0.405 + math.cos(rollAngle) * 0.145,
      );
      ctx.canvas.drawCircle(
        beadPos,
        4.2 * ctx.s,
        Paint()..color = ctx.accent,
      );
    }
  } else if (yaw.abs() > 0.22) {
    ctx.drawCurvedArrow(
      pt(0.50, 0.215),
      0.16,
      0.048,
      yaw > 0 ? math.pi * 0.82 : math.pi * 0.18,
      yaw > 0 ? -0.95 : 0.95,
    );
  } else if (tilt.abs() > 0.14) {
    ctx.drawCurvedArrow(
      pt(0.50, 0.43),
      0.21,
      0.195,
      tilt > 0 ? -math.pi * 0.55 : -math.pi * 0.45,
      tilt > 0 ? 1.05 : -1.05,
    );
  }
}

// -----------------------------------------------------------------------------
// 8. BENDING CROSSOVER TOE TOUCH (Wide-stance bent-over windmill swing)
// -----------------------------------------------------------------------------
void _paintCrossoverToeTouch(_PaintContext ctx, double t) {
  ctx.drawFloorShadow(cx: 0.50, y: 0.855, rx: 0.25, ry: 0.022);
  final pt = ctx.pt;

  // swing = +1 -> right hand crosses over to touch left foot while left arm opens up
  // swing = -1 -> left hand crosses over to touch right foot while right arm opens up
  // Cubic linger smooths turnaround at each toe touch while crossing zero cleanly at t=0.25/0.75.
  final raw = math.cos(t * math.pi * 2);
  final swing = 1.35 * raw - 0.35 * raw * raw * raw;
  final theta = swing * 2.15;
  final cosT = math.cos(theta);
  final sinT = math.sin(theta);

  // Wide straddle stance with soft knees & subtle weight shift toward target foot
  final shift = -swing * 0.018;
  final footL = pt(0.26, 0.84);
  final kneeL = pt(0.365 + shift * 0.5, 0.655 + 0.012 * math.max(0.0, swing));
  final footR = pt(0.74, 0.84);
  final kneeR = pt(0.635 + shift * 0.5, 0.655 + 0.012 * math.max(0.0, -swing));
  final pelvis = pt(0.50 + shift, 0.44 + 0.014 * swing.abs());

  ctx.drawLimb(pelvis, kneeL, 11.8, ctx.primary);
  ctx.drawLimb(kneeL, footL, 9.8, ctx.primary);
  ctx.drawLimb(pelvis, kneeR, 11.8, ctx.primary);
  ctx.drawLimb(kneeR, footR, 9.8, ctx.primary);

  // Distinct forward-hinged torso with moderate thoracic rotation (~48 deg)
  final shouldersCenter = pt(0.50 + shift * 1.4, 0.51 + 0.03 * swing.abs());
  final spineCtrl = pt(0.50 + shift * 1.1, 0.465 + 0.01 * swing.abs());
  final head = pt(0.50 + shift * 1.6, 0.57 + 0.02 * swing.abs());

  final chestAngle = theta * 0.42;
  final cosC = math.cos(chestAngle);
  final sinC = math.sin(chestAngle);
  final shoulderL = shouldersCenter +
      Offset(-0.088 * cosC * ctx.side, -0.088 * sinC * 0.72 * ctx.side);
  final shoulderR = shouldersCenter +
      Offset(0.088 * cosC * ctx.side, 0.088 * sinC * 0.72 * ctx.side);

  // Articulated arm helper: softly relaxed mid-sweep, stretching straight as the reach approaches the toes
  final approach = swing.abs().clamp(0.0, 1.0);
  final bendFactor = math.pow(1.0 - approach, 1.35).toDouble();
  final gravityDrop = (1.0 - approach) * 0.055;
  ({Offset elbow, Offset wrist, Offset tip}) buildArm(
    Offset shoulder,
    double sideSign,
  ) {
    final wrist = pt(
      0.50 + shift + sideSign * cosT * 0.355,
      0.525 + sideSign * sinT * 0.345 + gravityDrop,
    );
    final mid = _lerp(shoulder, wrist, 0.5);
    final span = wrist - shoulder;
    final len = span.distance;
    final d = len > 1e-6 ? span / len : Offset(sideSign, 0);
    final isLower = wrist.dy > shoulder.dy;
    final bendAmt = (isLower ? 0.032 : 0.026) * bendFactor * ctx.side;
    // Soft mid-swing elbow curve that lengthens smoothly into a straight reach at each toe touch
    final elbow = mid + Offset(d.dy * sideSign, -d.dx * sideSign) * bendAmt;

    final fore = wrist - elbow;
    final foreLen = fore.distance;
    final u = foreLen > 1e-6 ? fore / foreLen : Offset(sideSign, 0);
    final relaxedRaw = isLower ? Offset(u.dx * 0.72, u.dy + 0.34) : u;
    final relaxedLen = relaxedRaw.distance;
    final relaxedUnit = relaxedLen > 1e-6 ? relaxedRaw / relaxedLen : u;
    final blendedDir = _lerp(relaxedUnit, u, approach);
    final blendedLen = blendedDir.distance;
    final handDir = blendedLen > 1e-6 ? blendedDir / blendedLen : u;
    final tip = wrist + handDir * (0.032 * ctx.side);
    return (elbow: elbow, wrist: wrist, tip: tip);
  }

  final armL = buildArm(shoulderL, -1.0);
  final armR = buildArm(shoulderR, 1.0);

  void drawArticulatedArm(
    Offset shoulder,
    ({Offset elbow, Offset wrist, Offset tip}) arm,
    Color color, {
    required bool foreground,
  }) {
    ctx.drawLimb(shoulder, arm.elbow, foreground ? 8.4 : 7.6, color);
    ctx.drawLimb(arm.elbow, arm.wrist, foreground ? 7.0 : 6.4, color);
    ctx.drawLimb(arm.wrist, arm.tip, foreground ? 5.6 : 5.0, color);
  }

  // Back/opening arm behind torso, crossing/reaching arm clearly in front
  final crossingRight = swing >= 0;
  final backShoulder = crossingRight ? shoulderL : shoulderR;
  final backArm = crossingRight ? armL : armR;
  final frontShoulder = crossingRight ? shoulderR : shoulderL;
  final frontArm = crossingRight ? armR : armL;

  drawArticulatedArm(backShoulder, backArm, ctx.far, foreground: false);
  ctx.drawCurvedSpine(pelvis, spineCtrl, shouldersCenter, 16.5, ctx.primary);
  ctx.drawLimb(shoulderR, shoulderL, 12.0, ctx.primary);
  ctx.drawHead(
    head,
    radius: 11.2,
    yaw: -swing * 0.42,
    tilt: swing * 0.14,
    showDirectionDot: !ctx.compact,
  );
  drawArticulatedArm(frontShoulder, frontArm, ctx.primary, foreground: true);
  ctx.drawJoint(frontArm.tip, 3.8);

  if (swing.abs() < 0.7) {
    final goingRight = math.sin(t * math.pi * 2) > 0;
    ctx.drawCurvedArrow(
      pt(0.50, 0.72),
      0.16,
      0.08,
      goingRight ? math.pi * 0.75 : math.pi * 0.25,
      goingRight ? -math.pi * 0.5 : math.pi * 0.5,
    );
  }
}

// -----------------------------------------------------------------------------
// 9. STANDING REVERSE FLY (Slight hinge forward, bent arms close, pull back)
// -----------------------------------------------------------------------------
void _paintStandingReverseFly(_PaintContext ctx, double t) {
  ctx.drawFloorShadow(cx: 0.48, y: 0.85, rx: 0.14, ry: 0.022);
  final pt = ctx.pt;

  // Pull back with brief scapular squeeze peak, then controlled return
  final double fly;
  if (t < 0.38) {
    fly = _easeInOut(t / 0.38);
  } else if (t < 0.58) {
    fly = 1.0;
  } else {
    fly = 1.0 - _easeInOut((t - 0.58) / 0.42);
  }

  // Stand tall with slight forward hip hinge & soft knees
  final footF = pt(0.51, 0.835);
  final footB = pt(0.45, 0.835);
  final kneeF = pt(0.50, 0.69);
  final kneeB = pt(0.45, 0.69);
  final hips = pt(0.43, 0.54);
  final shoulderN = pt(0.525, 0.345 - fly * 0.008);
  final shoulderF = pt(0.555, 0.34 - fly * 0.008);
  final head = pt(0.585, 0.24 - fly * 0.008);

  // Slightly bent arms kept close to torso: start forward-down -> pull back & squeeze
  final elbowF = _lerp(pt(0.56, 0.47), pt(0.415, 0.375), fly);
  final handF = _lerp(pt(0.59, 0.58), pt(0.37, 0.47), fly);
  final elbowN = _lerp(pt(0.525, 0.485), pt(0.365, 0.425), fly);
  final handN = _lerp(pt(0.555, 0.595), pt(0.315, 0.525), fly);

  // Far leg & far arm behind torso
  ctx.drawLimb(hips, kneeB, 11.5, ctx.far);
  ctx.drawLimb(kneeB, footB, 9.5, ctx.far);
  ctx.drawLimb(shoulderF, elbowF, 8.0, ctx.far);
  ctx.drawLimb(elbowF, handF, 7.0, ctx.far);

  // Upper-back scapular squeeze highlight at pull peak
  if (fly > 0.35) {
    ctx.drawGlowBand(pt(0.46, 0.345), shoulderF, 8.5);
  }

  // Near leg & slightly hinged torso
  ctx.drawLimb(hips, kneeF, 12.0, ctx.primary);
  ctx.drawLimb(kneeF, footF, 10.0, ctx.primary);
  ctx.drawCurvedSpine(
    hips,
    pt(0.485, 0.445),
    shoulderN,
    17.5,
    ctx.primary,
  );

  // Neck & head aligned forward-down along spine
  ctx.drawLimb(shoulderN, head, 8.0, ctx.primary);
  ctx.drawHead(
    head,
    radius: 12.2,
    yaw: 0.75,
    tilt: 0.35,
    showDirectionDot: !ctx.compact,
  );

  // Near slightly-bent arm hugging torso line cleanly back
  ctx.drawLimb(shoulderN, elbowN, 8.6, ctx.primary);
  ctx.drawLimb(elbowN, handN, 7.4, ctx.primary);
  ctx.drawJoint(handN, 4.0);

  if (t < 0.48) {
    ctx.drawCurvedArrow(
      pt(0.45, 0.47),
      0.11,
      0.075,
      math.pi * 0.22,
      math.pi * 0.62,
    );
  }
}

// -----------------------------------------------------------------------------
// 10. LEFT & RIGHT IT BAND STRETCH (Front standing lateral C-curve)
// -----------------------------------------------------------------------------
void _paintItBandStretch(_PaintContext ctx, double t, MotionCue cue) {
  final pt = ctx.pt;

  // dir = +1 -> stretch outer +X side (anatomical left when facing viewer, lean toward -X)
  // dir = -1 -> stretch outer -X side (anatomical right when facing viewer, lean toward +X)
  late final double dir;
  late final double cross;
  late final double lean;

  if (cue == MotionCue.itBandLeft || cue == MotionCue.itBandRight) {
    dir = cue == MotionCue.itBandLeft ? 1.0 : -1.0;
    cross = 1.0;
    lean = _easeHoldPingPong(t);
  } else {
    final isFirst = t < 0.5;
    dir = isFirst ? 1.0 : -1.0;
    final u = isFirst ? t * 2.0 : (t - 0.5) * 2.0;
    if (u < 0.20) {
      cross = _easeInOut(u / 0.20);
    } else if (u <= 0.80) {
      cross = 1.0;
    } else {
      cross = 1.0 - _easeInOut((u - 0.80) / 0.20);
    }
    lean = (u < 0.14 || u > 0.86) ? 0.0 : _easeHoldPingPong((u - 0.14) / 0.72);
  }

  ctx.drawFloorShadow(cx: 0.50 + dir * 0.018 * lean, y: 0.848, rx: 0.16, ry: 0.022);

  // Pelvis pushes laterally toward stretched hip (+dir) with realistic pelvic tilt
  final pelvisX = 0.50 + dir * 0.058 * lean;
  final pelvisY = 0.515 + 0.010 * lean;
  final pelvisCenter = pt(pelvisX, pelvisY);
  final hipFront = pt(pelvisX - dir * 0.042, pelvisY + 0.018 * lean);
  final hipBack = pt(pelvisX + dir * 0.042, pelvisY);

  // Front standing leg anchored flat; back leg steps behind and across to the lean side
  final frontAnkle = _lerp(
    pt(0.50 - dir * 0.045, 0.835),
    pt(0.50 - dir * 0.015, 0.838),
    cross,
  );
  final frontKnee = _lerp(
    pt(0.50 - dir * 0.045, 0.675),
    pt(0.50 - dir * (0.018 - 0.010 * lean), 0.680 + 0.004 * lean),
    cross,
  );
  final frontToe = frontAnkle + Offset(-dir * 0.028 * ctx.side, 0.010 * ctx.side);

  final backAnkle = _lerp(
    pt(0.50 + dir * 0.045, 0.835),
    pt(0.50 - dir * 0.095, 0.815),
    cross,
  );
  final backKnee = _lerp(
    pt(0.50 + dir * 0.045, 0.675),
    pt(0.50 - dir * 0.030, 0.670 + 0.006 * lean),
    cross,
  );
  final backToe = _lerp(
    backAnkle + Offset(dir * 0.028 * ctx.side, 0.010 * ctx.side),
    backAnkle + Offset(-dir * 0.020 * ctx.side, 0.018 * ctx.side),
    cross,
  );

  // Lateral C-curve torso, tilted shoulder axis, and aligned head
  final spineCtrl = pt(0.50 + dir * 0.048 * lean, 0.415 + 0.010 * lean);
  final shoulders = pt(0.50 - dir * 0.095 * lean, 0.325 + 0.028 * lean);
  final head = pt(0.50 - dir * 0.135 * lean, 0.225 + 0.036 * lean);

  final tiltAngle = 0.40 * lean;
  final shoulderDelta =
      Offset(dir * math.cos(tiltAngle), -math.sin(tiltAngle)) * (0.054 * ctx.side);
  final reachShoulder = shoulders + shoulderDelta;
  final restShoulder = shoulders - shoulderDelta;

  // Back crossed leg (drawn behind standing leg) + outer IT band highlight
  ctx.drawLimb(hipBack, backKnee, 11.4, ctx.far);
  ctx.drawLimb(backKnee, backAnkle, 9.4, ctx.far);
  ctx.drawLimb(backAnkle, backToe, 7.6, ctx.far);
  if (lean > 0.30) {
    ctx.drawGlowBand(
      hipBack + Offset(dir * 5.0 * ctx.s, 0),
      backKnee + Offset(dir * 4.0 * ctx.s, 0),
      9.0,
    );
  }

  // Front weight-bearing leg + pelvis bar
  ctx.drawLimb(hipFront, frontKnee, 12.0, ctx.primary);
  ctx.drawLimb(frontKnee, frontAnkle, 9.8, ctx.primary);
  ctx.drawLimb(frontAnkle, frontToe, 8.0, ctx.primary);
  ctx.drawLimb(hipFront, hipBack, 13.5, ctx.primary);

  // Curved torso + shoulder line
  ctx.drawCurvedSpine(pelvisCenter, spineCtrl, shoulders, 16.5, ctx.primary);
  ctx.drawLimb(restShoulder, reachShoulder, 12.0, ctx.primary);

  // Overhead reaching arm (+dir side): sweeps via side into an arch cleanly above the head
  final upperReachAngle =
      math.pi * 0.44 - cross * math.pi * 0.78 - lean * math.pi * 0.18;
  final foreReachAngle =
      math.pi * 0.48 - cross * math.pi * 1.22 - lean * math.pi * 0.14;
  final reachElbow = reachShoulder +
      Offset(dir * math.cos(upperReachAngle), math.sin(upperReachAngle)) *
          (0.112 * ctx.side);
  final reachWrist = reachElbow +
      Offset(dir * math.cos(foreReachAngle), math.sin(foreReachAngle)) *
          (0.102 * ctx.side);
  final reachHandDir = Offset(
    dir * math.cos(foreReachAngle),
    math.sin(foreReachAngle),
  );
  final reachTip = reachWrist + reachHandDir * (0.024 * ctx.side);

  // Resting arm (-dir side): bent elbow sliding hand down outer hip/thigh
  final restElbow = _lerp(
    restShoulder + Offset(-dir * 0.032 * ctx.side, 0.098 * ctx.side),
    pt(0.50 - dir * (0.140 + 0.006 * lean), 0.425 + 0.055 * lean),
    cross,
  );
  final restWrist = _lerp(
    restShoulder + Offset(-dir * 0.036 * ctx.side, 0.195 * ctx.side),
    pt(0.50 - dir * (0.042 + 0.018 * lean), 0.525 + 0.060 * lean),
    cross,
  );

  ctx.drawLimb(reachShoulder, reachElbow, 8.2, ctx.primary);
  ctx.drawLimb(reachElbow, reachWrist, 7.2, ctx.primary);
  ctx.drawLimb(reachWrist, reachTip, 5.8, ctx.primary);
  ctx.drawJoint(reachTip, 3.6);

  ctx.drawLimb(restShoulder, restElbow, 8.0, ctx.primary);
  ctx.drawLimb(restElbow, restWrist, 7.0, ctx.primary);

  // Neck & tilted head
  ctx.drawLimb(shoulders, head, 8.0, ctx.primary);
  ctx.drawHead(
    head,
    radius: 11.8,
    tilt: -dir * 0.36 * lean,
    showDirectionDot: !ctx.compact,
  );

  if (lean > 0.20) {
    ctx.drawCurvedArrow(
      pt(0.50 - dir * 0.04, 0.26),
      0.17,
      0.13,
      dir > 0 ? -math.pi * 0.42 : -math.pi * 0.58,
      dir > 0 ? -math.pi * 0.38 : math.pi * 0.38,
    );
  }
}

// -----------------------------------------------------------------------------
// 11. SKIPPING SCISSORS (Lively rhythmic front-back scissor hops)
// -----------------------------------------------------------------------------
void _paintSkippingScissors(_PaintContext ctx, double t) {
  final phase = t * math.pi * 2;
  final hop = math.sin(phase * 2).abs() * 0.055;
  final stride = math.sin(phase); // -1..+1 alternating leg scissor

  ctx.drawFloorShadow(
    cx: 0.50,
    y: 0.84,
    rx: 0.14 - hop * 0.5,
    ry: 0.020,
  );

  final pt = ctx.pt;
  final pelvis = pt(0.50, 0.49 - hop);
  final shoulders = pt(0.51, 0.29 - hop);
  final head = pt(0.52, 0.19 - hop);

  // Scissoring legs
  final nearKnee = pt(0.50 + stride * 0.11, 0.65 - hop - stride.abs() * 0.015);
  final nearFoot = pt(0.50 + stride * 0.16, 0.81 - hop - math.max(0.0, stride) * 0.03);

  final farKnee = pt(0.50 - stride * 0.11, 0.65 - hop - stride.abs() * 0.015);
  final farFoot = pt(0.50 - stride * 0.16, 0.81 - hop - math.max(0.0, -stride) * 0.03);

  // Far arm swings opposite to far leg
  final farElbow = pt(0.49 + stride * 0.08, 0.40 - hop);
  final farHand = pt(0.53 + stride * 0.13, 0.37 - hop);

  final nearElbow = pt(0.49 - stride * 0.08, 0.40 - hop);
  final nearHand = pt(0.53 - stride * 0.13, 0.37 - hop);

  // Far limbs
  ctx.drawLimb(pelvis, farKnee, 11.5, ctx.far);
  ctx.drawLimb(farKnee, farFoot, 9.5, ctx.far);
  ctx.drawLimb(shoulders, farElbow, 7.6, ctx.far);
  ctx.drawLimb(farElbow, farHand, 6.8, ctx.far);

  // Torso
  ctx.drawLimb(pelvis, shoulders, 16.0, ctx.primary);

  // Near leg & arm
  ctx.drawLimb(pelvis, nearKnee, 12.0, ctx.primary);
  ctx.drawLimb(nearKnee, nearFoot, 9.8, ctx.primary);
  ctx.drawLimb(shoulders, nearElbow, 8.2, ctx.primary);
  ctx.drawLimb(nearElbow, nearHand, 7.2, ctx.primary);

  // Head
  ctx.drawLimb(shoulders, head, 8.0, ctx.primary);
  ctx.drawHead(head, radius: 12.0);
}

// -----------------------------------------------------------------------------
// 12. SQUATS (Side-3/4 standing squat with forward counterbalance arms)
// -----------------------------------------------------------------------------
void _paintSquats(_PaintContext ctx, double t) {
  ctx.drawFloorShadow(cx: 0.50, y: 0.84, rx: 0.16, ry: 0.024);

  // Smooth descent, crisp bottom beat, strong stand-up
  double d;
  if (t < 0.42) {
    d = _easeInOut(t / 0.42);
  } else if (t < 0.56) {
    d = 1.0;
  } else {
    d = 1.0 - _easeInOut((t - 0.56) / 0.44);
  }

  final pt = ctx.pt;
  final farFoot = pt(0.54, 0.805);
  final nearFoot = pt(0.47, 0.835);

  final farKnee = _lerp(pt(0.53, 0.65), pt(0.61, 0.65), d);
  final nearKnee = _lerp(pt(0.48, 0.66), pt(0.56, 0.665), d);

  final hips = _lerp(pt(0.47, 0.49), pt(0.36, 0.655), d);
  final shoulders = _lerp(pt(0.48, 0.29), pt(0.47, 0.445), d);
  final head = _lerp(pt(0.49, 0.19), pt(0.49, 0.34), d);

  final farHand = _lerp(pt(0.52, 0.48), pt(0.69, 0.42), d);
  final nearHand = _lerp(pt(0.46, 0.49), pt(0.64, 0.44), d);

  // Far leg & arm
  ctx.drawLimb(hips, farKnee, 11.8, ctx.far);
  ctx.drawLimb(farKnee, farFoot, 9.6, ctx.far);
  ctx.drawLimb(shoulders, farHand, 7.8, ctx.far);

  // Proud upright-angled torso
  ctx.drawLimb(hips, shoulders, 16.8, ctx.primary);

  // Near leg
  ctx.drawLimb(hips, nearKnee, 12.2, ctx.primary);
  ctx.drawLimb(nearKnee, nearFoot, 10.0, ctx.primary);

  // Neck & head
  ctx.drawLimb(shoulders, head, 8.2, ctx.primary);
  ctx.drawHead(head, radius: 12.2);

  // Near arm
  ctx.drawLimb(shoulders, nearHand, 8.2, ctx.primary);
}
