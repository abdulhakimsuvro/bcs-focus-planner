import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A minimalist retro flip-clock card modeled directly after the user's layout reference.
/// Displays a split-card with horizontal center hinge line, smooth flip animation,
/// and subtle corner metadata (date, day, AM/PM, or seconds/round).
class FlipClockCard extends StatelessWidget {
  final String value;
  final String? topLabel;
  final String? bottomLeftLabel;
  final String? bottomRightLabel;
  final FlipPalette palette;
  final Color? accentIndicator;
  final VoidCallback? onTap;

  const FlipClockCard({
    super.key,
    required this.value,
    required this.palette,
    this.topLabel,
    this.bottomLeftLabel,
    this.bottomRightLabel,
    this.accentIndicator,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minSide = math.min(constraints.maxWidth, constraints.maxHeight);
          final radius = (minSide * 0.14).clamp(20.0, 38.0);
          final topSize = (minSide * 0.085).clamp(13.0, 22.0);
          final cornerSize = (minSide * 0.095).clamp(14.0, 24.0);
          final pad = (minSide * 0.08).clamp(12.0, 28.0);

          return Container(
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: palette.brightness == Brightness.dark ? 0.28 : 0.06,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                children: [
                  // Main animated flip digits
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: pad * 0.65,
                        vertical: pad * 1.15,
                      ),
                      child: _AnimatedFlipDigits(
                        value: value,
                        color: palette.digit,
                      ),
                    ),
                  ),

                  // Signature horizontal split hinge line
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          height: (minSide * 0.012).clamp(2.0, 3.5),
                          color: palette.hingeLine,
                        ),
                      ),
                    ),
                  ),

                  // Optional subtle accent bar at top when timer is running
                  if (accentIndicator != null)
                    Positioned(
                      top: 0,
                      left: radius,
                      right: radius,
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: accentIndicator,
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),

                  // Top-center label (date / weekday / phase)
                  if (topLabel != null)
                    Positioned(
                      top: pad * 0.72,
                      left: pad,
                      right: pad,
                      child: Text(
                        topLabel!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: topSize,
                          fontWeight: FontWeight.w700,
                          color: palette.digit.withValues(alpha: 0.85),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),

                  // Bottom-left label (AM/PM or mode)
                  if (bottomLeftLabel != null)
                    Positioned(
                      bottom: pad * 0.7,
                      left: pad * 0.9,
                      child: Text(
                        bottomLeftLabel!,
                        style: TextStyle(
                          fontSize: cornerSize,
                          fontWeight: FontWeight.w800,
                          color: palette.digit.withValues(alpha: 0.88),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),

                  // Bottom-right label (seconds or round counter)
                  if (bottomRightLabel != null)
                    Positioned(
                      bottom: pad * 0.7,
                      right: pad * 0.9,
                      child: Text(
                        bottomRightLabel!,
                        style: TextStyle(
                          fontSize: cornerSize,
                          fontWeight: FontWeight.w800,
                          color: palette.digit.withValues(alpha: 0.88),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedFlipDigits extends StatelessWidget {
  final String value;
  final Color color;

  const _AnimatedFlipDigits({
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final tilt = Tween<double>(begin: 0.32, end: 0.0).animate(animation);
        return AnimatedBuilder(
          animation: tilt,
          child: child,
          builder: (context, innerChild) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(tilt.value),
              child: FadeTransition(
                opacity: animation,
                child: innerChild,
              ),
            );
          },
        );
      },
      child: FittedBox(
        key: ValueKey<String>(value),
        fit: BoxFit.contain,
        child: Text(
          value,
          maxLines: 1,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 220,
            height: 0.95,
            letterSpacing: -6,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
