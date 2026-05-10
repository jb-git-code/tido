import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared purple hero + optional credential block + social buttons for login and sign-up.
class AuthSocialLayout extends StatelessWidget {
  const AuthSocialLayout({
    super.key,
    required this.headline,
    required this.googleLabel,
    required this.onGoogle,
    this.credentialSection,
    this.dividerText = 'Or continue with',
    this.footer,
  });

  final String headline;
  final String googleLabel;
  final VoidCallback onGoogle;
  final Widget? credentialSection;
  final String dividerText;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: ClipRect(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(painter: _DoodlePainter()),
                            ),
                            const _HeroFigure(),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                      child: Text(
                        headline,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                      ),
                    ),
                    if (credentialSection != null) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: credentialSection!,
                      ),
                      
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          if (footer != null) ...[
                            const SizedBox(height: 20),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroFigure extends StatelessWidget {
  const _HeroFigure();

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            alignment: Alignment.center,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  bottom: 40,
                  left: 40,
                  right: 40,
                  child: Container(
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                ),
                Positioned(
                  top: 24,
                  left: 56,
                  child: Transform.rotate(
                    angle: -0.35,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFB7D5),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 100,
                  left: 52,
                  child: Container(
                    width: 96,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.lime,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                Positioned(
                  top: 154,
                  left: 58,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(12),
                            bottom: Radius.circular(18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 36,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(12),
                            bottom: Radius.circular(18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 68,
                  right: 36,
                  child: Icon(
                    Icons.star_rounded,
                    color: AppColors.lime,
                    size: 28,
                  ),
                ),
                Positioned(
                  top: 120,
                  left: 28,
                  child: Icon(
                    Icons.music_note_rounded,
                    color: Colors.white70,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoodlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(4);
    for (var i = 0; i < 14; i++) {
      final o = Offset(
        rnd.nextDouble() * size.width,
        rnd.nextDouble() * size.height * 0.85,
      );
      final p = Paint()
        ..color = Colors.white.withValues(alpha: 0.12 + rnd.nextDouble() * 0.08)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(o, 3 + rnd.nextDouble() * 4, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
