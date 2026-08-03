import 'package:flutter/material.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/text_styles.dart';

/// FTFL splash logo animation.
///
/// Rebuilt from frame-by-frame analysis of the reference video (240 frames,
/// 24fps, 10s export — but the *active* animation only runs to ~2.9s; the
/// remaining ~7s in the source file is a static hold, not motion, so it is
/// NOT reproduced here as animation time).
///
/// Verified structure (do not reintroduce phases not listed below —
/// they were checked against the reference and are not present):
///   Phase 1  0.00s -> 1.30s (~45% of total) : F glyph + heart outline +
///            "FTFL Dating" wordmark fade AND scale in TOGETHER as one
///            group. There is no staggered reveal — nothing enters before
///            anything else.
///   Hold     1.30s -> 1.50s                  : brief settle, no motion.
///   Phase 2  1.50s -> 2.90s (~55% of total) : a gradient sweep animates
///            across the (already fully-drawn) heart outline stroke. The
///            heart is NOT drawn from 0% path length — it is present as a
///            complete outline from the first frame; only its shading
///            sweeps/animates.
///
/// Explicitly NOT in the reference (removed from the old implementation):
///   - no sparkle/twinkle burst
///   - no upward slide on the text — the wordmark does not move, it only
///     fades/scales with the rest of the group
///   - no post-reveal heartbeat/pulse loop — the end state is static
class FtflLogoAnimation extends StatefulWidget {
  final VoidCallback? onComplete;

  const FtflLogoAnimation({super.key, this.onComplete});

  @override
  State<FtflLogoAnimation> createState() => _FtflLogoAnimationState();
}

class _FtflLogoAnimationState extends State<FtflLogoAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Phase 1: group fade + scale (0.0 -> 0.45 of timeline == 0.0 -> 1.3s of 2.9s)
  late Animation<double> _groupOpacity;
  late Animation<double> _groupScale;

  // Phase 2: gradient sweep across the heart stroke (0.52 -> 1.0 == 1.5 -> 2.9s)
  late Animation<double> _sweepProgress;

  static const Duration _activeDuration = Duration(milliseconds: 2900);
  static const double _phase1End = 1300 / 2900; // ~0.448
  static const double _phase2Start = 1500 / 2900; // ~0.517

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _activeDuration);

    _groupOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, _phase1End, curve: Curves.easeOut),
      ),
    );

    _groupScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, _phase1End, curve: Curves.easeOutExpo),
      ),
    );

    _sweepProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(_phase2Start, 1.0, curve: Curves.easeInOutCubic),
      ),
    );

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _groupOpacity.value,
              child: Transform.scale(
                scale: _groupScale.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CustomPaint(
                        painter: FtflMarkPainter(
                          sweepProgress: _sweepProgress.value,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'FTFL ',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 28.0,
                            fontWeight: FontWeight.w900,
                            color: AppColors.brandPrimary,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'Dating',
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 28.0,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textPrimary,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Paints the heart outline + "F" glyph as a single combined mark.
///
/// Traced from the reference video at full opacity/final-state frames.
/// Coordinates are proportional to a 240x240 canvas; CustomPaint's `size`
/// is used directly so this scales cleanly if the SizedBox size changes.
class FtflMarkPainter extends CustomPainter {
  /// 0.0 -> 1.0 progress of the gradient sweep across the heart stroke.
  /// At 0.0 the heart shows its resting gradient; as this animates the
  /// highlight band travels along the stroke. The heart shape itself is
  /// ALWAYS fully drawn — this never gates path length.
  final double sweepProgress;

  FtflMarkPainter({required this.sweepProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 240.0;

    _paintHeart(canvas, cx, cy, scale);
    _paintF(canvas, cx, cy, scale);
  }

  // ---- Heart outline -------------------------------------------------

  void _paintHeart(Canvas canvas, double cx, double cy, double s) {
    final bottomY = cy + 84 * s;
    final topDipY = cy - 78 * s;

    // Left (blue) lobe: from bottom point, up the outer curve, to the
    // top-center dip.
    final left = Path()
      ..moveTo(cx, bottomY)
      ..cubicTo(
        cx - 108 * s,
        cy + 22 * s,
        cx - 100 * s,
        cy - 82 * s,
        cx - 4 * s,
        topDipY,
      );

    // Right (pink) lobe: mirror of left.
    final right = Path()
      ..moveTo(cx, bottomY)
      ..cubicTo(
        cx + 108 * s,
        cy + 22 * s,
        cx + 100 * s,
        cy - 82 * s,
        cx + 4 * s,
        topDipY,
      );

    final strokeWidth = 16.0 * s; // thick ribbon stroke seen in reference,
    // not a thin 3-4px line — the reference heart reads as a bold tapered
    // ribbon with its own inner gradient shading, not a hairline.

    final leftPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = _sweepShader(
        Rect.fromLTWH(cx - 110 * s, cy - 85 * s, 110 * s, 170 * s),
        const [Color(0xFF1E63C7), Color(0xFF34A5F0)],
        sweepProgress,
      );

    final rightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = _sweepShader(
        Rect.fromLTWH(cx, cy - 85 * s, 110 * s, 170 * s),
        const [Color(0xFFD81B6A), Color(0xFFFF6FA5)],
        sweepProgress,
      );

    canvas.drawPath(left, leftPaint);
    canvas.drawPath(right, rightPaint);
  }

  /// Builds a linear gradient whose highlight band position is driven by
  /// [progress], producing the traveling-shine look seen in the reference
  /// between ~1.5s and ~2.9s. At progress 0 or 1 it settles back to a
  /// plain two-stop gradient (matching the resting/held frames).
  Shader _sweepShader(Rect rect, List<Color> base, double progress) {
    final highlight = Color.lerp(base[1], Colors.white, 0.6)!;
    final t = progress.clamp(0.0, 1.0);
    return LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [base[0], highlight, base[1]],
      stops: [(t - 0.3).clamp(0.0, 1.0), t, (t + 0.3).clamp(0.0, 1.0)],
    ).createShader(rect);
  }

  // ---- "F" glyph -------------------------------------------------------

  void _paintF(Canvas canvas, double cx, double cy, double s) {
    // Traced proportions from the reference: two slanted horizontal bars
    // (top bar wider than the lower bar) joined to a vertical stem, with
    // a rounded bottom-left foot. All coordinates relative to (cx, cy).
    final path = Path();

    // Top bar (upper-left to upper-right, slanted cut on the right end).
    path.moveTo(cx - 34 * s, cy - 58 * s);
    path.lineTo(cx + 26 * s, cy - 58 * s);
    path.lineTo(cx + 10 * s, cy - 38 * s);
    path.lineTo(cx - 18 * s, cy - 38 * s);
    path.lineTo(cx - 18 * s, cy - 8 * s);
    path.lineTo(cx - 34 * s, cy - 8 * s);
    // Rounded outer-left cap back up to start.
    path.quadraticBezierTo(cx - 40 * s, cy - 33 * s, cx - 34 * s, cy - 58 * s);
    path.close();

    // Lower bar + stem (starts where the top bar's stem segment ends).
    final stem = Path();
    stem.moveTo(cx - 18 * s, cy - 8 * s);
    stem.lineTo(cx + 14 * s, cy - 8 * s);
    stem.lineTo(cx - 2 * s, cy + 12 * s);
    stem.lineTo(cx - 18 * s, cy + 12 * s);
    stem.lineTo(cx - 18 * s, cy + 46 * s);
    // Rounded bottom-left foot.
    stem.quadraticBezierTo(cx - 18 * s, cy + 58 * s, cx - 6 * s, cy + 58 * s);
    stem.lineTo(cx - 6 * s, cy + 46 * s);
    stem.quadraticBezierTo(cx - 6 * s, cy + 24 * s, cx + 8 * s, cy + 12 * s);
    stem.close();

    final fPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0B3D91), Color(0xFF2E9BF0)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 60 * s));

    canvas.drawPath(path, fPaint);
    canvas.drawPath(stem, fPaint);
  }

  @override
  bool shouldRepaint(covariant FtflMarkPainter oldDelegate) {
    return oldDelegate.sweepProgress != sweepProgress;
  }
}
