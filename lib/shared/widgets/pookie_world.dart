import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/utils/pet_health.dart';
import 'pip_mascot.dart';

enum PookiePlayAction {
  runAndCatch,
  ringaRoses,
  rollAndLaugh,
  hopAndPlay,
  talkToUser,
}

/// Full-bleed, edge-to-edge animated botanical world where Pookie physically
/// runs, chases fireflies, spins in ringa-ringa-roses, rolls & laughs on fall,
/// and talks to the user when healthy — or shivers & begs when unhealthy.
class PookieWorld extends StatefulWidget {
  const PookieWorld({
    super.key,
    required this.scrollController,
    required this.mood,
    required this.age,
    required this.stage,
    required this.playAction,
    required this.isActive,
    required this.vitality,
    required this.statusLabel,
    this.lifeStage = PookieLifeStage.camp,
    this.familyLost = false,
    this.villageTier = 0,
    this.legacyTier = 0,
    this.biome = PookieBiome.meadow,
    this.speechBubble,
    required this.onTap,
  });

  final ScrollController scrollController;
  final PipMood mood;
  final PetAge age;
  final PetStage stage;
  final PookiePlayAction playAction;
  final bool isActive;
  final int vitality;
  final String statusLabel;
  final PookieLifeStage lifeStage;
  final bool familyLost;
  final int villageTier;
  final int legacyTier;
  final PookieBiome biome;
  final String? speechBubble;
  final VoidCallback onTap;

  @override
  State<PookieWorld> createState() => _PookieWorldState();
}

class _PookieWorldState extends State<PookieWorld>
    with TickerProviderStateMixin {
  late final AnimationController _worldController;
  late final AnimationController _playController;

  @override
  void initState() {
    super.initState();
    _worldController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    _playController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant PookieWorld oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playAction != widget.playAction) {
      _playController.forward(from: 0);
      _playController.repeat();
    }
  }

  @override
  void dispose() {
    _worldController.dispose();
    _playController.dispose();
    super.dispose();
  }

  (double dx, double dy, double angle, double depthScale, bool showDust)
      _computePlayTransform(double p) {
    final isHealthy = widget.stage == PetStage.healthy ||
        widget.stage == PetStage.cured;
    if (!isHealthy || !widget.isActive) {
      return (0.0, 0.0, 0.0, 1.0, false);
    }

    switch (widget.playAction) {
      case PookiePlayAction.runAndCatch:
        // Sprints within center meadow lane without colliding with house or family
        final sweep = math.sin(p * math.pi * 2);
        final dx = sweep * 36.0;
        final steps = math.sin(p * math.pi * 12).abs() * 10.0;
        final leap = p > 0.42 && p < 0.58 ? 14.0 : 0.0;
        final tilt = math.cos(p * math.pi * 2) * 0.12;
        return (dx, -(steps + leap), tilt, 1.0, steps > 8);

      case PookiePlayAction.ringaRoses:
        // Circles joyfully around the center meadow
        final theta = p * math.pi * 2;
        final dx = math.cos(theta) * 32.0;
        final dy = math.sin(theta) * 10.0 - math.sin(theta * 4).abs() * 6.0;
        final depth = 1.0 + math.sin(theta) * 0.08;
        final sway = math.sin(theta * 3) * 0.10;
        return (dx, dy, sway, depth, false);

      case PookiePlayAction.rollAndLaugh:
        // 0.0..0.45: Rolls across center meadow; 0.45..0.65: Flops/falls; 0.65..1.0: Laughs!
        if (p < 0.45) {
          final rp = p / 0.45;
          final dx = -30.0 + rp * 62.0;
          final rot = rp * math.pi * 2;
          return (dx, -math.sin(rp * math.pi) * 8.0, rot, 1.0, true);
        } else if (p < 0.62) {
          // Trip & flop onto side
          final fp = (p - 0.45) / 0.17;
          final fallAngle = fp * 0.42;
          return (32.0, fp * 6.0, fallAngle, 1.0, true);
        } else {
          // Laughing shake on the grass!
          final lp = (p - 0.62) / 0.38;
          final laughShake = math.sin(lp * math.pi * 10) * 5.0;
          return (32.0, 6.0 - laughShake.abs(), 0.25, 1.02, false);
        }

      case PookiePlayAction.hopAndPlay:
        // Three joyful hops across the center clearing
        final hop = math.sin(p * math.pi * 6).abs();
        final dx = math.sin(p * math.pi * 2) * 30.0;
        final dy = -hop * 20.0;
        return (dx, dy, math.sin(p * math.pi * 4) * 0.1, 1.0, hop < 0.12);

      case PookiePlayAction.talkToUser:
        // Trots forward close to the user and sways warmly
        final comeForward = math.sin(p * math.pi).clamp(0.0, 1.0);
        final scale = 1.0 + comeForward * 0.15;
        final sway = math.sin(p * math.pi * 4) * 0.06;
        return (0.0, -comeForward * 4.0, sway, scale, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MotionTokens.isReduced(context);

    return SizedBox.expand(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.onTap,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_worldController, _playController]),
              builder: (context, _) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                final isHealthy = widget.stage == PetStage.healthy ||
                    widget.stage == PetStage.cured;
                return CustomPaint(
                  painter: _PookieWorldPainter(
                    progress: reduced ? 0.25 : _worldController.value,
                    playProgress: reduced ? 0.0 : _playController.value,
                    playAction: widget.playAction,
                    isHealthy: isHealthy,
                    isDark: isDark,
                    colors: c,
                    age: widget.age,
                    stage: widget.stage,
                    isActive: widget.isActive,
                    lifeStage: widget.lifeStage,
                    familyLost: widget.familyLost,
                    villageTier: widget.villageTier,
                    legacyTier: widget.legacyTier,
                    biome: widget.biome,
                  ),
                );
              },
            ),
          ),
          // Moving Pookie + Thin Vitality Bar (pure visual storytelling, zero text clutter)
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation:
                      Listenable.merge([widget.scrollController, _playController]),
                  builder: (context, child) {
                    final offset = widget.scrollController.hasClients
                        ? widget.scrollController.offset
                        : 0.0;
                    final pull =
                        offset < 0 ? (-offset).clamp(0.0, 120.0) : 0.0;
                    final pullScale = 1.0 + (pull / 120.0) * 0.14;

                    final p = reduced ? 0.0 : _playController.value;
                    final (dx, dy, angle, depthScale, showDust) =
                        _computePlayTransform(p);

                    return Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        if (showDust)
                          Transform.translate(
                            offset: Offset(dx - 16, 4),
                            child: Container(
                              width: 24,
                              height: 8,
                              decoration: BoxDecoration(
                                color: c.surface.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        Transform.translate(
                          offset: Offset(dx, dy),
                          child: Transform.rotate(
                            angle: angle,
                            child: Transform.scale(
                              scale: pullScale * depthScale,
                              alignment: Alignment.bottomCenter,
                              child: child,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  child: PipMascot(
                    mood: widget.mood,
                    age: widget.age,
                    size: 124,
                    isActive: widget.isActive,
                    onTap: widget.onTap,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 176,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: widget.vitality / 100.0,
                      minHeight: 7,
                      backgroundColor: c.surface.withValues(alpha: 0.75),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.vitality <= 0
                            ? c.textMuted
                            : widget.vitality < 40
                                ? c.terracotta
                                : widget.vitality < 75
                                    ? c.amber
                                    : c.primaryBright,
                      ),
                    ),
                  ),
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

class _PookieWorldPainter extends CustomPainter {
  const _PookieWorldPainter({
    required this.progress,
    required this.playProgress,
    required this.playAction,
    required this.isHealthy,
    required this.isDark,
    required this.colors,
    required this.age,
    required this.stage,
    required this.isActive,
    required this.lifeStage,
    required this.familyLost,
    required this.villageTier,
    required this.legacyTier,
    required this.biome,
  });

  final double progress;
  final double playProgress;
  final PookiePlayAction playAction;
  final bool isHealthy;
  final bool isDark;
  final NoDoomColors colors;
  final PetAge age;
  final PetStage stage;
  final bool isActive;
  final PookieLifeStage lifeStage;
  final bool familyLost;
  final int villageTier;
  final int legacyTier;
  final PookieBiome biome;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final isDead = stage == PetStage.dead;
    final isElder = age == PetAge.elder && !isDead;

    final skyTop = isDead
        ? colors.surfaceElevated
        : isElder
            ? (isDark ? colors.terracottaSoft : const Color(0xFFFFEDD5))
            : stage == PetStage.wilting
                ? (isDark ? colors.amberSoft : const Color(0xFFFEF3C7))
                : switch (biome) {
                    PookieBiome.meadow => colors.primarySoft,
                    PookieBiome.springBlossom =>
                      isDark ? const Color(0xFF281B29) : const Color(0xFFFCE7F3),
                    PookieBiome.goldenAutumn =>
                      isDark ? const Color(0xFF2B2114) : const Color(0xFFFEF3C7),
                    PookieBiome.starryNight =>
                      isDark ? const Color(0xFF151C36) : const Color(0xFFDCEAFE),
                  };
    final skyMid = isDead
        ? colors.outerBezel
        : isElder
            ? (isDark ? colors.amberSoft : const Color(0xFFFFF7ED))
            : stage == PetStage.wilting
                ? (isDark ? colors.surfaceElevated : const Color(0xFFFFFBEB))
                : switch (biome) {
                    PookieBiome.meadow => colors.primarySoft.withValues(alpha: 0.45),
                    PookieBiome.springBlossom =>
                      isDark ? const Color(0xFF1F1824) : const Color(0xFFFDF2F8),
                    PookieBiome.goldenAutumn =>
                      isDark ? const Color(0xFF211A12) : const Color(0xFFFFFBEB),
                    PookieBiome.starryNight =>
                      isDark ? const Color(0xFF1E2949) : const Color(0xFFEFF6FF),
                  };

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.55, 1.0],
          colors: [skyTop, skyMid, colors.background],
        ).createShader(Offset.zero & size),
    );

    // Twinkling stars (night) or sunlit sky-motes (daylight) for Starry Night biome
    if (!isDead && biome == PookieBiome.starryNight) {
      for (var i = 0; i < 12; i++) {
        final twinkle =
            0.35 + 0.65 * math.sin((progress * 6 + i * 0.41) * math.pi * 2).abs();
        final sx = w * (0.08 + ((i * 19) % 85) / 100.0);
        final sy = h * (0.14 + ((i * 13) % 34) / 100.0);
        canvas.drawCircle(
          Offset(sx, sy),
          isDark ? 1.7 : 2.1,
          Paint()
            ..color = (isDark
                    ? const Color(0xFFFEF08A)
                    : const Color(0xFF93C5FD))
                .withValues(alpha: twinkle * (isDark ? 1.0 : 0.7)),
        );
      }
    }

    // Multi-year Sky Spectacles: Aurora (Day 365+), Sky Lanterns (Day 180+), Celestial Island (Day 1000+)
    if (!isDead && !familyLost) {
      if (legacyTier >= 4) {
        _drawAurora(canvas, size, doubleAurora: legacyTier >= 6);
      }
      if (legacyTier >= 3) {
        _drawSkyLanterns(canvas, size);
      }
      if (legacyTier >= 7) {
        _drawCelestialIsland(canvas, Offset(w * 0.54, h * 0.22));
      }
    }

    final sunCenter = Offset(w * 0.80, h * 0.30);
    final sunColor = isDead
        ? colors.textMuted.withValues(alpha: 0.35)
        : isElder
            ? colors.terracotta.withValues(alpha: 0.5)
            : colors.amber.withValues(alpha: 0.55);
    final pulse = math.sin(progress * math.pi * 2);
    canvas.drawCircle(
      sunCenter,
      44 + pulse * 4,
      Paint()..color = sunColor.withValues(alpha: 0.10),
    );
    canvas.drawCircle(
      sunCenter,
      28 + pulse * 2,
      Paint()..color = sunColor.withValues(alpha: 0.20),
    );
    canvas.drawCircle(sunCenter, 17, Paint()..color = sunColor);

    final cloudPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: isDead ? 0.06 : 0.12)
          : colors.surface.withValues(alpha: isDead ? 0.40 : 0.82);
    final cloud1X = ((progress * (w + 160)) - 80) % (w + 160) - 80;
    final cloud2X =
        (((progress + 0.48) * (w + 160)) - 80) % (w + 160) - 80;
    _drawCloud(canvas, Offset(cloud1X, h * 0.28), 1.15, cloudPaint);
    _drawCloud(canvas, Offset(cloud2X, h * 0.39), 0.78, cloudPaint);

    final farHillColor = isDead
        ? colors.hairline.withValues(alpha: 0.45)
        : isElder
            ? colors.amberSoft
            : colors.primary.withValues(alpha: 0.10);
    final farHill = Path()
      ..moveTo(0, h * 0.62)
      ..quadraticBezierTo(w * 0.22, h * 0.48, w * 0.48, h * 0.58)
      ..quadraticBezierTo(w * 0.76, h * 0.68, w, h * 0.52)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farHill, Paint()..color = farHillColor);

    final midHillColor = isDead
        ? colors.outerBezel
        : isElder
            ? colors.terracottaSoft.withValues(alpha: 0.9)
            : colors.primaryBright.withValues(alpha: 0.18);
    final midHill = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.35, h * 0.58, w * 0.68, h * 0.69)
      ..quadraticBezierTo(w * 0.88, h * 0.75, w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(midHill, Paint()..color = midHillColor);

    final treeColor = isDead
        ? colors.textMuted.withValues(alpha: 0.28)
        : isElder
            ? colors.terracotta.withValues(alpha: 0.32)
            : colors.primary.withValues(alpha: 0.24);
    final treePaint = Paint()..color = treeColor;
    canvas.drawCircle(Offset(w * 0.04, h * 0.64), 34, treePaint);
    canvas.drawCircle(Offset(w * 0.12, h * 0.69), 24, treePaint);
    canvas.drawCircle(Offset(w * 0.95, h * 0.63), 38, treePaint);
    canvas.drawCircle(Offset(w * 0.87, h * 0.69), 22, treePaint);

    final frontHillColor = isDead
        ? colors.surfaceElevated
        : isElder
            ? colors.amberSoft.withValues(alpha: 0.75)
            : colors.primarySoft;
    final frontHill = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.5, h * 0.70, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frontHill, Paint()..color = frontHillColor);

    // Draw Pookie's Life Simulation (Camp -> House -> Marriage -> Cooking -> Children)
    _drawLifeSimulation(
      canvas,
      size: size,
      isDead: isDead,
      isWorried: stage == PetStage.wilting || stage == PetStage.dying,
    );

    final sway = math.sin(progress * math.pi * 2) * 4.0;
    final grassPaint = Paint()
      ..color = isDead
          ? colors.textMuted.withValues(alpha: 0.45)
          : isElder
              ? colors.amber
              : colors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (final gx in [w * 0.09, w * 0.18, w * 0.81, w * 0.90]) {
      final gy = h * 0.81;
      canvas.drawLine(Offset(gx, gy), Offset(gx - 3 + sway, gy - 12), grassPaint);
      canvas.drawLine(Offset(gx + 5, gy), Offset(gx + 7 + sway, gy - 9), grassPaint);
    }

    if (!isDead) {
      final flowerColor = isElder ? colors.terracotta : colors.amber;
      for (final fx in [w * 0.14, w * 0.24, w * 0.76, w * 0.86]) {
        canvas.drawCircle(
          Offset(fx + sway * 0.5, h * 0.77),
          3.4,
          Paint()..color = flowerColor,
        );
      }
    }

    for (var i = 0; i < 6; i++) {
      final phase = (progress + i * 0.17) % 1.0;
      final px = w * (0.10 + i * 0.16) + math.sin(phase * math.pi * 2) * 12;
      final py = isElder
          ? h * (0.24 + phase * 0.50)
          : h * (0.64 - phase * 0.34);
      final alpha = math.sin(phase * math.pi).clamp(0.0, 1.0);
      final dotColor = isDead
          ? colors.textMuted
          : isElder
              ? colors.terracotta
              : switch (biome) {
                  PookieBiome.meadow => colors.amber,
                  PookieBiome.springBlossom => const Color(0xFFF472B6),
                  PookieBiome.goldenAutumn => const Color(0xFFEA580C),
                  PookieBiome.starryNight => const Color(0xFFFDE047),
                };
      canvas.drawCircle(
        Offset(px, py),
        isElder ? 3.5 : 2.8,
        Paint()..color = dotColor.withValues(alpha: alpha * 0.8),
      );
    }

    final fadeRect = Rect.fromLTWH(0, h * 0.84, w, h * 0.16);
    canvas.drawRect(
      fadeRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.background.withValues(alpha: 0.0),
            colors.background,
          ],
        ).createShader(fadeRect),
    );

    // Draw actual Dragonfly (day) or glowing Firefly (night) for Pookie to chase!
    if (!isDead) {
      final isChasing =
          isHealthy && isActive && playAction == PookiePlayAction.runAndCatch;
      final dir = math.cos(playProgress * math.pi * 2) >= 0 ? 1.0 : -1.0;
      final bugCx = isChasing
          ? (w * 0.5) + math.sin(playProgress * math.pi * 2) * 88.0 + (dir * 56.0)
          : (w * 0.5) + math.sin(progress * math.pi * 2) * (w * 0.28);
      final bugCy = isChasing
          ? (h - 115.0) + math.sin(playProgress * math.pi * 10) * 12.0
          : (h * 0.44) + math.cos(progress * math.pi * 4) * 16.0;

      if (isDark) {
        _drawFirefly(canvas, Offset(bugCx, bugCy), progress, dir);
      } else {
        _drawDragonfly(canvas, Offset(bugCx, bugCy), progress, dir);
      }
    }
  }

  void _drawDragonfly(
    Canvas canvas,
    Offset pos,
    double t,
    double dir,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(dir, 1.0);

    final flutter = math.sin(t * math.pi * 40) * 0.35;
    final wingPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    final wingOutline = Paint()
      ..color = const Color(0xFF0E7490).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Upper & lower fluttering wings
    for (final wingY in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(-2, -3);
      canvas.rotate(flutter * wingY - 0.35);
      final wRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, -5, 18, 7),
        const Radius.circular(4),
      );
      canvas.drawRRect(wRect, wingPaint);
      canvas.drawRRect(wRect, wingOutline);
      canvas.restore();
    }

    // Slender segmented tail + thorax
    final tailPaint = Paint()
      ..color = const Color(0xFF0E7490)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-20, 2), const Offset(2, 0), tailPaint);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(4, 0), width: 10, height: 7),
      Paint()..color = const Color(0xFF1B6B4A),
    );
    // Cute head & eyes
    canvas.drawCircle(
      const Offset(10, -1),
      4.2,
      Paint()..color = const Color(0xFF22A06B),
    );
    canvas.drawCircle(
      const Offset(11.5, -2.2),
      1.3,
      Paint()..color = const Color(0xFF12211A),
    );
    canvas.restore();
  }

  void _drawFirefly(
    Canvas canvas,
    Offset pos,
    double t,
    double dir,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(dir, 1.0);

    final glowPulse = 0.65 + 0.35 * math.sin(t * math.pi * 12);
    // Warm golden lantern halo
    canvas.drawCircle(
      const Offset(-8, 1),
      20 * glowPulse,
      Paint()..color = const Color(0xFFF2B44E).withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      const Offset(-8, 1),
      11 * glowPulse,
      Paint()..color = const Color(0xFFF2B44E).withValues(alpha: 0.45),
    );

    // Fluttering wings
    final flutter = math.sin(t * math.pi * 36) * 0.3;
    canvas.save();
    canvas.translate(0, -3);
    canvas.rotate(flutter - 0.4);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-4, -5), width: 14, height: 6),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
    canvas.restore();

    // Glowing abdomen + dark head
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-7, 1), width: 11, height: 8),
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.drawCircle(
      const Offset(3, 0),
      4.5,
      Paint()..color = const Color(0xFF3B2A1E),
    );
    canvas.restore();
  }

  void _drawLifeSimulation(
    Canvas canvas, {
    required Size size,
    required bool isDead,
    required bool isWorried,
  }) {
    final w = size.width;
    final h = size.height;

    if (familyLost) {
      // Empty weathered stone foundation after losing family/assets
      final stoneRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.11, h * 0.71, 64, 12),
        const Radius.circular(4),
      );
      canvas.drawRRect(
        stoneRect,
        Paint()..color = colors.textMuted.withValues(alpha: 0.30),
      );
      return;
    }

    // 1. Midground Home (NEVER disappears once built): Camp (Day 0-2) -> Cottage (Day 3+)
    if (lifeStage == PookieLifeStage.camp) {
      _drawCamp(canvas, Offset(w * 0.16, h * 0.72), isDead: isDead);
    } else {
      _drawHouse(
        canvas,
        Offset(w * 0.16, h * 0.72),
        isDead: isDead,
        isWorried: isWorried,
      );
    }

    // 2. Far-Ridge Horizon Landmark (Day 28+): sits on upper ridge so House & Family stay clean
    final ridgeOrigin = Offset(w * 0.35, h * 0.59);
    if (legacyTier >= 6) {
      _drawCrystalFountain(canvas, ridgeOrigin, isDead: isDead);
    } else if (legacyTier == 5) {
      _drawAncientOak(canvas, ridgeOrigin, isDead: isDead);
    } else if (legacyTier == 2) {
      _drawGoldenMonument(canvas, ridgeOrigin, isDead: isDead);
    } else if (legacyTier == 1) {
      _drawObservatory(canvas, ridgeOrigin, isDead: isDead);
    } else if (villageTier == 4) {
      _drawLanternBridge(canvas, ridgeOrigin, isDead: isDead);
    } else if (villageTier == 3) {
      _drawGreenhouse(canvas, ridgeOrigin, isDead: isDead);
    } else if (villageTier == 2) {
      _drawWindmill(canvas, ridgeOrigin, isDead: isDead);
    } else if (villageTier == 1) {
      _drawTreehouse(canvas, ridgeOrigin, isDead: isDead);
    }

    // 3. Cozy Cooking Hearth stays visible from Day 14+ on the far right
    if (lifeStage == PookieLifeStage.cooking ||
        lifeStage == PookieLifeStage.children) {
      _drawKitchen(
        canvas,
        Offset(w * 0.90, h * 0.72),
        isDead: isDead,
        isWorried: isWorried,
      );
    }

    // 4. Intimate Family Positioning: gather close to comfort Pookie when worried/dead
    final gatherClose = isWorried || isDead;
    final partnerX = gatherClose ? w * 0.64 : w * 0.70;
    final isSleepingAtNight = isDark && !isDead && !isWorried;

    if (lifeStage == PookieLifeStage.married ||
        lifeStage == PookieLifeStage.cooking ||
        lifeStage == PookieLifeStage.children) {
      _drawFamilyMember(
        canvas,
        origin: Offset(partnerX, h * 0.72),
        scale: 0.92,
        isPartner: true,
        isDead: isDead,
        isWorried: isWorried,
        isSleeping: isSleepingAtNight,
        phaseOffset: 0.0,
      );

      // Gentle floating heart when healthy & awake
      if (!isDead && !isWorried && !isSleepingAtNight) {
        final floatY = math.sin(progress * math.pi * 6) * 4.0;
        final heartCenter = Offset(w * 0.61, h * 0.60 + floatY);
        canvas.drawCircle(
          heartCenter + const Offset(-2.5, 0),
          3.2,
          Paint()..color = colors.terracotta.withValues(alpha: 0.75),
        );
        canvas.drawCircle(
          heartCenter + const Offset(2.5, 0),
          3.2,
          Paint()..color = colors.terracotta.withValues(alpha: 0.75),
        );
      }
    }

    // 5. Two Tiny Baby Pookies (Children) (Day 21+)
    if (lifeStage == PookieLifeStage.children) {
      _drawFamilyMember(
        canvas,
        origin: Offset(gatherClose ? w * 0.73 : w * 0.79, h * 0.75),
        scale: 0.56,
        isPartner: false,
        isDead: isDead,
        isWorried: isWorried,
        isSleeping: isSleepingAtNight,
        phaseOffset: 0.25,
      );
      _drawFamilyMember(
        canvas,
        origin: Offset(gatherClose ? w * 0.81 : w * 0.86, h * 0.75),
        scale: 0.52,
        isPartner: false,
        isDead: isDead,
        isWorried: isWorried,
        isSleeping: isSleepingAtNight,
        phaseOffset: 0.62,
      );
    }
  }

  void _drawCamp(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    // Wooden logs
    final logPaint = Paint()..color = const Color(0xFF7C5338);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, 2), width: 26, height: 6),
        const Radius.circular(3),
      ),
      logPaint,
    );
    // Warm campfire flame
    if (!isDead) {
      final flicker = math.sin(progress * math.pi * 16) * 1.8;
      final flame = Path()
        ..moveTo(-7, 0)
        ..quadraticBezierTo(-4, -14 - flicker, 0, -18 - flicker)
        ..quadraticBezierTo(4, -14 + flicker, 7, 0)
        ..close();
      canvas.drawPath(flame, Paint()..color = const Color(0xFFF59E0B));
      final inner = Path()
        ..moveTo(-3.5, 0)
        ..quadraticBezierTo(0, -10 - flicker * 0.5, 3.5, 0)
        ..close();
      canvas.drawPath(inner, Paint()..color = const Color(0xFFFEF08A));
    }
    // Lantern post
    canvas.drawLine(
      const Offset(-22, 4),
      const Offset(-22, -26),
      Paint()
        ..color = const Color(0xFF6B4F3B)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(-22, -26),
      const Offset(-14, -26),
      Paint()
        ..color = const Color(0xFF6B4F3B)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      const Offset(-14, -21),
      4.5,
      Paint()
        ..color = isDead
            ? colors.textMuted.withValues(alpha: 0.4)
            : const Color(0xFFFBBF24),
    );
    canvas.restore();
  }

  void _drawHouse(
    Canvas canvas,
    Offset base, {
    required bool isDead,
    required bool isWorried,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);

    // Chimney + smoke
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, -64, 11, 22),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF9C7A63),
    );
    if (!isDead) {
      for (var i = 0; i < 3; i++) {
        final t = (progress * 3 + i * 0.33) % 1.0;
        final sy = -68 - t * 24;
        final sx = 21 + math.sin(t * math.pi * 2) * 4;
        canvas.drawCircle(
          Offset(sx, sy),
          3.2 + t * 3.5,
          Paint()..color = Colors.white.withValues(alpha: (1 - t) * 0.45),
        );
      }
    }

    // Cottage walls
    final wallRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-36, -40, 72, 42),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      wallRect,
      Paint()..color = isDead ? colors.surfaceElevated : const Color(0xFFF6EFE2),
    );
    canvas.drawRRect(
      wallRect,
      Paint()
        ..color = const Color(0xFF8C6D53).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Sage pitched roof
    final roof = Path()
      ..moveTo(-44, -38)
      ..lineTo(0, -68)
      ..lineTo(44, -38)
      ..close();
    canvas.drawPath(
      roof,
      Paint()
        ..color = isDead
            ? colors.textMuted.withValues(alpha: 0.5)
            : isWorried
                ? colors.terracotta.withValues(alpha: 0.78)
                : colors.primary,
    );

    // Arched wooden door
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-18, -24, 18, 26),
        topLeft: const Radius.circular(9),
        topRight: const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFF8C5A3C),
    );

    // Glowing window
    final winColor = isDead
        ? colors.textMuted.withValues(alpha: 0.35)
        : isWorried
            ? const Color(0xFFF59E0B).withValues(alpha: 0.55)
            : const Color(0xFFFDE68A);
    final winRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, -26, 18, 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(winRect, Paint()..color = winColor);
    canvas.drawRRect(
      winRect,
      Paint()
        ..color = const Color(0xFF7C5338)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    canvas.restore();
  }

  void _drawKitchen(
    Canvas canvas,
    Offset base, {
    required bool isDead,
    required bool isWorried,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);

    // Stone hearth base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, -16, 36, 18),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF9E9286),
    );
    // Simmering cooking pot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -28, 24, 13),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF4B5563),
    );
    // Wooden spoon sticking out
    canvas.drawLine(
      const Offset(4, -26),
      const Offset(11, -37),
      Paint()
        ..color = const Color(0xFFB47B4C)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Aromatic steam curls when alive
    if (!isDead) {
      final steamPaint = Paint()
        ..color = Colors.white.withValues(alpha: isWorried ? 0.25 : 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 2; i++) {
        final t = (progress * 4 + i * 0.5) % 1.0;
        final sy = -32 - t * 18;
        final sx = -5 + i * 9 + math.sin(t * math.pi * 2) * 3;
        canvas.drawCircle(Offset(sx, sy), 2.5, steamPaint);
      }
    }
    canvas.restore();
  }

  void _drawFamilyMember(
    Canvas canvas, {
    required Offset origin,
    required double scale,
    required bool isPartner,
    required bool isDead,
    required bool isWorried,
    bool isSleeping = false,
    required double phaseOffset,
  }) {
    canvas.save();
    final hop = (!isDead && !isWorried && !isSleeping)
        ? math.sin((progress * 6 + phaseOffset) * math.pi * 2).abs() * -5.0
        : (isDead || isSleeping)
            ? 0.0
            : math.sin(progress * math.pi * 40) * 0.8; // nervous tremble
    canvas.translate(origin.dx, origin.dy + hop);
    canvas.scale(scale);

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 2), width: 32, height: 8),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    // Pebble body (soft blush-sage for partner, mint-cream for children)
    final bodyColor = isDead
        ? const Color(0xFFB8B5AE)
        : isPartner
            ? const Color(0xFF74B49B)
            : const Color(0xFF93C5A8);
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-16, -34, 32, 34),
      const Radius.circular(16),
    );
    canvas.drawRRect(bodyRect, Paint()..color = bodyColor);

    // Sprout leaf + flower bow for Mrs. Pookie
    canvas.drawLine(
      const Offset(0, -34),
      const Offset(0, -43),
      Paint()
        ..color = const Color(0xFF2D6A4F)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(5, -43), width: 10, height: 6),
      Paint()..color = const Color(0xFF52B788),
    );
    if (isPartner) {
      canvas.drawCircle(
        const Offset(-4, -41),
        3.6,
        Paint()..color = colors.terracotta,
      );
    }

    // Facial expressions: crying (dead), worried (health degraded), happy (healthy)
    final eyePaint = Paint()
      ..color = const Color(0xFF1F2933)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    if (isDead) {
      // Crying curved eyes + animated falling teardrops
      canvas.drawArc(
        const Rect.fromLTWH(-10, -22, 7, 5),
        0,
        math.pi,
        false,
        eyePaint,
      );
      canvas.drawArc(
        const Rect.fromLTWH(3, -22, 7, 5),
        0,
        math.pi,
        false,
        eyePaint,
      );
      // Sad quivering mouth
      canvas.drawArc(
        const Rect.fromLTWH(-4, -12, 8, 5),
        math.pi,
        math.pi,
        false,
        eyePaint,
      );
      // Falling teardrops
      final tearT = (progress * 5 + phaseOffset) % 1.0;
      final tearY = -16 + tearT * 14;
      final tearPaint = Paint()
        ..color = const Color(0xFF60A5FA).withValues(alpha: 1.0 - tearT * 0.7);
      canvas.drawCircle(Offset(-7, tearY), 2.3, tearPaint);
      canvas.drawCircle(Offset(7, tearY), 2.3, tearPaint);
    } else if (isWorried) {
      // Worried eyebrows + round eyes + sweat drop
      canvas.drawCircle(const Offset(-6, -19), 2.1, Paint()..color = const Color(0xFF1F2933));
      canvas.drawCircle(const Offset(6, -19), 2.1, Paint()..color = const Color(0xFF1F2933));
      canvas.drawLine(const Offset(-10, -23), const Offset(-4, -25), eyePaint);
      canvas.drawLine(const Offset(10, -23), const Offset(4, -25), eyePaint);
      canvas.drawArc(
        const Rect.fromLTWH(-4, -12, 8, 4),
        math.pi,
        math.pi,
        false,
        eyePaint,
      );
      // Worry sweat drop
      canvas.drawCircle(
        const Offset(12, -26),
        2.3,
        Paint()..color = const Color(0xFF60A5FA),
      );
    } else if (isSleeping) {
      // Peaceful sleeping closed eyes
      canvas.drawArc(
        const Rect.fromLTWH(-10, -20, 7, 5),
        0.1,
        math.pi - 0.2,
        false,
        eyePaint,
      );
      canvas.drawArc(
        const Rect.fromLTWH(3, -20, 7, 5),
        0.1,
        math.pi - 0.2,
        false,
        eyePaint,
      );
      canvas.drawCircle(
        const Offset(0, -13),
        1.6,
        Paint()..color = const Color(0xFF1F2933).withValues(alpha: 0.55),
      );
    } else {
      // Happy eyes + rosy cheeks + smile
      canvas.drawCircle(const Offset(-6, -19), 2.1, Paint()..color = const Color(0xFF1F2933));
      canvas.drawCircle(const Offset(6, -19), 2.1, Paint()..color = const Color(0xFF1F2933));
      canvas.drawCircle(
        const Offset(-9, -15),
        2.6,
        Paint()..color = colors.terracotta.withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        const Offset(9, -15),
        2.6,
        Paint()..color = colors.terracotta.withValues(alpha: 0.35),
      );
      canvas.drawArc(
        const Rect.fromLTWH(-4, -16, 8, 5),
        0.15,
        math.pi - 0.3,
        false,
        eyePaint,
      );
    }

    canvas.restore();
  }

  void _drawTreehouse(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    // Trunk
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6, -24, 12, 34),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF7C5338),
    );
    // Canopy
    final leafColor =
        isDead ? colors.textMuted.withValues(alpha: 0.45) : colors.primary;
    canvas.drawCircle(const Offset(0, -34), 22, Paint()..color = leafColor);
    // Wooden treehouse cabin
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -40, 24, 16),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFD6B88D),
    );
    final roof = Path()
      ..moveTo(-15, -40)
      ..lineTo(0, -51)
      ..lineTo(15, -40)
      ..close();
    canvas.drawPath(roof, Paint()..color = colors.terracotta);
    if (!isDead) {
      canvas.drawCircle(
        const Offset(0, -32),
        3.5,
        Paint()..color = const Color(0xFFFDE68A),
      );
    }
    canvas.restore();
  }

  void _drawWindmill(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    // Tapered tower
    final tower = Path()
      ..moveTo(-12, 6)
      ..lineTo(-7, -34)
      ..lineTo(7, -34)
      ..lineTo(12, 6)
      ..close();
    canvas.drawPath(
      tower,
      Paint()..color = isDead ? colors.surfaceElevated : const Color(0xFFF3EAD8),
    );
    // Roof cap
    final cap = Path()
      ..moveTo(-10, -34)
      ..lineTo(0, -45)
      ..lineTo(10, -34)
      ..close();
    canvas.drawPath(cap, Paint()..color = colors.terracotta);

    // Rotating 4-blade sails
    canvas.save();
    canvas.translate(0, -28);
    if (!isDead) {
      canvas.rotate(progress * math.pi * 2);
    }
    final bladePaint = Paint()
      ..color = const Color(0xFF8C5A3C)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final sailPaint = Paint()..color = Colors.white.withValues(alpha: 0.82);
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 2);
      canvas.drawLine(Offset.zero, const Offset(0, -22), bladePaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(1.5, -21, 6, 14),
          const Radius.circular(2),
        ),
        sailPaint,
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, 3, Paint()..color = const Color(0xFF6B4F3B));
    canvas.restore();
    canvas.restore();
  }

  void _drawGreenhouse(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    // Glass dome house (bright sunlit conservatory in daylight, cozy emerald glow at night)
    final glassRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(-22, -26, 44, 28),
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
    );
    canvas.drawRRect(
      glassRect,
      Paint()
        ..color = isDead
            ? colors.textMuted.withValues(alpha: 0.25)
            : (isDark
                ? const Color(0xFFA7F3D0).withValues(alpha: 0.38)
                : const Color(0xFFE0F2FE).withValues(alpha: 0.85)),
    );
    // Sunlit diagonal glass highlight in daylight
    if (!isDark && !isDead) {
      canvas.drawLine(
        const Offset(-14, -18),
        const Offset(-6, -8),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        const Offset(2, -20),
        const Offset(10, -10),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawRRect(
      glassRect,
      Paint()
        ..color = isDark ? colors.primary : const Color(0xFF0F766E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    // Botanical arch rib & base planter
    canvas.drawLine(
      const Offset(0, -26),
      const Offset(0, 2),
      Paint()
        ..color = (isDark ? colors.primary : const Color(0xFF0F766E))
            .withValues(alpha: 0.45)
        ..strokeWidth = 1.2,
    );
    // Lush plants inside
    if (!isDead) {
      canvas.drawCircle(
        const Offset(-9, -7),
        5.2,
        Paint()..color = const Color(0xFF059669),
      );
      canvas.drawCircle(
        const Offset(9, -8),
        5.8,
        Paint()..color = const Color(0xFF10B981),
      );
      canvas.drawCircle(
        const Offset(0, -12),
        4.2,
        Paint()..color = const Color(0xFFF59E0B),
      );
    }
    canvas.restore();
  }

  void _drawLanternBridge(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    // Gentle sunlit stream shimmer beneath the bridge in daylight
    if (!isDead) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-28, 3, 56, 5),
          const Radius.circular(3),
        ),
        Paint()
          ..color = (isDark
                  ? const Color(0xFF38BDF8)
                  : const Color(0xFF7DD3FC))
              .withValues(alpha: isDark ? 0.25 : 0.65),
      );
    }
    // Arched bridge deck
    final arch = Path()
      ..moveTo(-26, 4)
      ..quadraticBezierTo(0, -10, 26, 4);
    canvas.drawPath(
      arch,
      Paint()
        ..color = isDark ? const Color(0xFF8C5A3C) : const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.8
        ..strokeCap = StrokeCap.round,
    );
    // Lantern posts + daylight-crisp warm lanterns
    for (final lx in [-16.0, 16.0]) {
      canvas.drawLine(
        Offset(lx, -1),
        Offset(lx, -18),
        Paint()
          ..color = isDark ? const Color(0xFF6B4F3B) : const Color(0xFF78350F)
          ..strokeWidth = 2.2,
      );
      canvas.drawCircle(
        Offset(lx, -18),
        4.4,
        Paint()
          ..color = isDead
              ? colors.textMuted.withValues(alpha: 0.4)
              : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFEA580C)),
      );
      if (!isDead && !isDark) {
        canvas.drawCircle(
          Offset(lx, -18),
          2.2,
          Paint()..color = const Color(0xFFFEF08A),
        );
      }
    }
    canvas.restore();
  }

  void _drawObservatory(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -16, 24, 18),
        const Radius.circular(4),
      ),
      Paint()..color = isDead ? colors.surfaceElevated : const Color(0xFFE5E7EB),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-13, -29, 26, 24),
      math.pi,
      math.pi,
      true,
      Paint()..color = isDead ? colors.textMuted : const Color(0xFF3B82F6),
    );
    canvas.drawLine(
      const Offset(4, -22),
      const Offset(16, -31),
      Paint()
        ..color = const Color(0xFF1E3A8A)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _drawGoldenMonument(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    final gold = isDead ? colors.textMuted : const Color(0xFFF59E0B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -6, 18, 8),
        const Radius.circular(2),
      ),
      Paint()..color = gold.withValues(alpha: 0.7),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -26, 8, 20),
        const Radius.circular(3),
      ),
      Paint()..color = gold,
    );
    canvas.drawCircle(
      const Offset(0, -31),
      5.5,
      Paint()..color = const Color(0xFFFEF08A),
    );
    canvas.restore();
  }

  void _drawAncientOak(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-5, -22, 10, 26),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF6B4F3B),
    );
    final leaf = isDead
        ? colors.textMuted.withValues(alpha: 0.4)
        : const Color(0xFF34D399);
    canvas.drawCircle(const Offset(0, -32), 18, Paint()..color = leaf);
    canvas.drawCircle(
      const Offset(-11, -26),
      12,
      Paint()..color = leaf.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      const Offset(11, -26),
      12,
      Paint()..color = leaf.withValues(alpha: 0.85),
    );
    canvas.restore();
  }

  void _drawCrystalFountain(Canvas canvas, Offset base, {required bool isDead}) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 28, height: 10),
      Paint()..color = isDead ? colors.textMuted : const Color(0xFF93C5FD),
    );
    if (!isDead) {
      final splash = math.sin(progress * math.pi * 10) * 2.5;
      canvas.drawCircle(
        Offset(-5, -10 - splash),
        2.5,
        Paint()..color = const Color(0xFF60A5FA),
      );
      canvas.drawCircle(
        Offset(5, -10 + splash),
        2.5,
        Paint()..color = const Color(0xFF60A5FA),
      );
    }
    canvas.restore();
  }

  void _drawAurora(Canvas canvas, Size size, {required bool doubleAurora}) {
    final w = size.width;
    final h = size.height;
    final wave = math.sin(progress * math.pi * 2) * 14.0;
    final path = Path()
      ..moveTo(0, h * 0.22 + wave)
      ..quadraticBezierTo(w * 0.35, h * 0.10 - wave, w * 0.70, h * 0.20 + wave)
      ..quadraticBezierTo(w * 0.88, h * 0.25, w, h * 0.16 - wave);
    canvas.drawPath(
      path,
      Paint()
        ..color = (isDark
                ? const Color(0xFF34D399)
                : const Color(0xFF0EA5E9))
            .withValues(alpha: isDark ? 0.28 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round,
    );
    if (doubleAurora) {
      canvas.drawPath(
        path.shift(const Offset(0, 14)),
        Paint()
          ..color = (isDark
                  ? const Color(0xFFA78BFA)
                  : const Color(0xFF10B981))
              .withValues(alpha: isDark ? 0.22 : 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawSkyLanterns(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 4; i++) {
      final t = (progress * 1.5 + i * 0.25) % 1.0;
      final lx = w * (0.18 + i * 0.21) + math.sin(t * math.pi * 2) * 8;
      final ly = h * (0.48 - t * 0.32);
      final alpha = math.sin(t * math.pi).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(lx, ly), width: 10, height: 13),
          const Radius.circular(3),
        ),
        Paint()
          ..color = (isDark
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFFEA580C))
              .withValues(alpha: alpha * (isDark ? 0.85 : 0.72)),
      );
    }
  }

  void _drawCelestialIsland(Canvas canvas, Offset center) {
    canvas.save();
    final bob = math.sin(progress * math.pi * 2) * 4.0;
    canvas.translate(center.dx, center.dy + bob);
    // Sunlit cloud cushion beneath floating island in daylight
    if (!isDark) {
      canvas.drawCircle(
        const Offset(-16, 12),
        9,
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
      canvas.drawCircle(
        const Offset(14, 13),
        8,
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
    }
    // Floating rock base
    final rock = Path()
      ..moveTo(-26, 0)
      ..lineTo(26, 0)
      ..lineTo(8, 18)
      ..lineTo(-10, 16)
      ..close();
    canvas.drawPath(
      rock,
      Paint()
        ..color = isDark ? const Color(0xFF7C5338) : const Color(0xFFB07D4F),
    );
    // Lush island top
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, -5, 56, 8),
        const Radius.circular(4),
      ),
      Paint()
        ..color = isDark ? const Color(0xFF34D399) : const Color(0xFF10B981),
    );
    // Mythic spire
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -22, 16, 18),
        const Radius.circular(4),
      ),
      Paint()
        ..color = isDark ? const Color(0xFFFEF3C7) : Colors.white,
    );
    canvas.drawCircle(
      const Offset(0, -28),
      5,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.restore();
  }

  void _drawCloud(Canvas canvas, Offset origin, double scale, Paint paint) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-26, -9, 52, 18),
        const Radius.circular(9),
      ),
      paint,
    );
    canvas.drawCircle(const Offset(-9, -9), 11, paint);
    canvas.drawCircle(const Offset(7, -11), 13, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PookieWorldPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.playProgress != playProgress ||
        oldDelegate.playAction != playAction ||
        oldDelegate.isHealthy != isHealthy ||
        oldDelegate.isDark != isDark ||
        oldDelegate.age != age ||
        oldDelegate.stage != stage ||
        oldDelegate.isActive != isActive ||
        oldDelegate.lifeStage != lifeStage ||
        oldDelegate.familyLost != familyLost ||
        oldDelegate.villageTier != villageTier ||
        oldDelegate.legacyTier != legacyTier ||
        oldDelegate.biome != biome ||
        oldDelegate.colors != colors;
  }
}
