import 'package:flutter/material.dart';

import '../app_state.dart';
import '../routes.dart';
import '../theme/app_theme.dart';

/// 三段式引导页，完成后写入 onboarding_done。
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pc = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.app.completeOnboarding();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  void _next() {
    if (_index >= 2) {
      _finish();
    } else {
      _pc.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;

    final slides = <_Slide>[
      _Slide(
        title: s.onboard1Title,
        desc: s.onboard1Desc,
        colors: const [Color(0xFFFFF2C2), Color(0xFFDBE9FF), Color(0xFFD9F0E4)],
      ),
      _Slide(
        title: s.onboard2Title,
        desc: s.onboard2Desc,
        colors: const [Color(0xFFDBE9FF), Color(0xFFFFE1E8), Color(0xFFE9E2FF)],
      ),
      _Slide(
        title: s.onboard3Title,
        desc: s.onboard3Desc,
        colors: const [Color(0xFFD9F0E4), Color(0xFFE9E2FF), Color(0xFFFFF2C2)],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(s.skip,
                      style: TextStyle(color: sub, fontSize: 14)),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (i) => setState(() => _index = i),
                children: slides.map((slide) => _buildSlide(slide)).toList(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.accent
                        : AppColors.ink3.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _index >= 2 ? s.start : s.next,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(_Slide slide) {
    final dark = context.isDark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Spacer(flex: 2),
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft
                        .withValues(alpha: dark ? 0.16 : 1),
                    borderRadius: BorderRadius.circular(48),
                  ),
                ),
                Transform.rotate(
                  angle: -0.12,
                  child: _noteShape(slide.colors[0], -46, -34),
                ),
                Transform.rotate(
                  angle: 0.08,
                  child: _noteShape(slide.colors[1], 22, 26),
                ),
                Transform.rotate(
                  angle: -0.03,
                  child: _noteShape(slide.colors[2], -8, -4),
                ),
                Icon(
                  _index == 2 ? Icons.auto_awesome : Icons.edit_note,
                  size: 46,
                  color: AppColors.accent.withValues(alpha: 0.9),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  height: 1.3,
                ),
          ),
          const SizedBox(height: 14),
          Text(
            slide.desc,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.7, color: sub),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }

  Widget _noteShape(Color color, double dx, double dy) {
    return Positioned(
      left: 120 + dx,
      top: 120 + dy,
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide {
  final String title;
  final String desc;
  final List<Color> colors;

  const _Slide({
    required this.title,
    required this.desc,
    required this.colors,
  });
}
