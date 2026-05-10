import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/semi_circle_progress.dart';
import '../widgets/section_header.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    this.progress = 0.65,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    final remaining = (100 - pct).clamp(0, 100);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Text(
                    'Great Work! Your Daily Challenge Almost Done 🔥',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: SemiCircleProgress(
                      progress: progress,
                      centerLabel: '$pct% Progress',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.lime,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        const Text('👍', style: TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$remaining% more to finish it',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SectionHeader(title: 'Today Stats'),
                  const SizedBox(height: 8),
                  const _TodayStatsRow(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayStatsRow extends StatelessWidget {
  const _TodayStatsRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              color: AppColors.mint,
              icon: Icons.directions_walk_rounded,
              label: '900 Steps',
              child: CustomPaint(
                size: const Size(double.infinity, 40),
                painter: _MiniLineChartPainter(color: AppColors.primaryPurple),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _StatCard(
              color: AppColors.skyBlue,
              icon: Icons.local_fire_department_rounded,
              label: '150 kkal',
              child: CustomPaint(
                size: const Size(double.infinity, 40),
                painter: _MiniBarChartPainter(color: AppColors.primaryPurple),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.color,
    required this.icon,
    required this.label,
    required this.child,
  });

  final Color color;
  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 36, child: child),
          const Spacer(),
          Row(
            children: [
              Icon(icon, color: AppColors.textDark, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniLineChartPainter extends CustomPainter {
  _MiniLineChartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.9, size.width * 0.45, size.height * 0.35)
      ..quadraticBezierTo(size.width * 0.65, size.height * 0.05, size.width, size.height * 0.55);

    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniBarChartPainter extends CustomPainter {
  _MiniBarChartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final bars = [0.45, 0.7, 0.55, 0.85, 0.6];
    final w = size.width / (bars.length * 1.6);
    for (var i = 0; i < bars.length; i++) {
      final h = size.height * bars[i];
      final left = i * w * 1.6 + w * 0.3;
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, size.height - h, w * 0.7, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
