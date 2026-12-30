import '../pic.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../design.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Three full-screen photo slides shown on first launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static final _slides = [
    (img('hero-lawn.jpg'), 'Wear your\nown story', 'Kurtis, lawn and abayas from independent Pakistani boutiques.'),
    (img('camp-festive.jpg'), 'Made for\nevery occasion', 'Festive, wedding and everyday pieces, all in one place.'),
    (img('women-banner.jpg'), 'Delivered to\nyour city', 'Each boutique ships to you. Pay cash on delivery.'),
  ];
  final _pc = PageController();
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 4200), (_) {
      if (_i < _slides.length - 1) _go(_i + 1);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _go(int i) => _pc.animateToPage(i, duration: const Duration(milliseconds: 650), curve: Curves.easeOutCubic);

  void _done() {
    _t?.cancel();
    HapticFeedback.lightImpact();
    context.read<Store>().finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    const base = Color(kMinimal ? 0xFF0E0E0E : 0xFF2B0815);
    final last = _i == _slides.length - 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: base,
        body: Stack(fit: StackFit.expand, children: [
          PageView.builder(
            controller: _pc,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (_, i) => TweenAnimationBuilder<double>(
              key: ValueKey('kb$i$_i'),
              tween: Tween(begin: i == _i ? 1.15 : 1.0, end: 1.0),
              duration: const Duration(seconds: 6),
              curve: Curves.easeOut,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: gImage(_slides[i].$1, fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [base.withValues(alpha: .35), base.withValues(alpha: 0), base.withValues(alpha: .6), base],
                  stops: const [0, .3, .58, .92],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const GulseraLogo(height: 24),
                  const Spacer(),
                  TextButton(onPressed: _done, child: const Text('Skip', style: TextStyle(color: Colors.white70, fontSize: 14))),
                ]),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(position: Tween(begin: const Offset(0, .15), end: Offset.zero).animate(a), child: c),
                  ),
                  layoutBuilder: (cur, _) => cur ?? const SizedBox(),
                  child: Column(
                    key: ValueKey(_i),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_slides[_i].$2, style: serif(38)),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 290,
                        child: Text(_slides[_i].$3, style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 14.5, height: 1.45)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Row(children: [
                  for (var k = 0; k < _slides.length; k++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutBack,
                      margin: const EdgeInsets.only(right: 6),
                      width: k == _i ? 24 : 7,
                      height: 7,
                      decoration: BoxDecoration(color: k == _i ? Colors.white : Colors.white38, borderRadius: BorderRadius.circular(4)),
                    ),
                  const Spacer(),
                  Pressable(
                    onTap: last ? _done : () => _go(_i + 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: EdgeInsets.symmetric(horizontal: last ? 24 : 20, vertical: 14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kMinimal ? 30 : 8)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(last ? 'Get started' : 'Next', style: const TextStyle(color: GColors.burgundy, fontWeight: FontWeight.w700, fontSize: 14.5)),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 18, color: GColors.burgundy),
                      ]),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    ).animate().fadeIn(duration: 500.ms);
  }
}
