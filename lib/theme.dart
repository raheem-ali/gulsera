import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import 'design.dart';

/// Gulsera brand board (same as the website's tailwind colours).
class GColors {
  static const burgundy = Color(kMinimal ? 0xFF111111 : 0xFF790D36); // logo, headers, brand panels
  static const burgundy2 = Color(kMinimal ? 0xFF2B2B2B : 0xFF9E1A4E);
  static const pink = Color(kMinimal ? 0xFF111111 : (kNewLook ? 0xFFD81B60 : 0xFF790D36)); // shopping actions: Add to Bag, Checkout, offers
  static const pinkDark = Color(kMinimal ? 0xFF000000 : (kNewLook ? 0xFFC2185B : 0xFF5E0828));
  static const blush = Color(kMinimal ? 0xFFEDE9E3 : 0xFFFCE4EC); // discount backgrounds, soft tints
  static const rose = Color(kMinimal ? 0xFFD9D3CB : 0xFFF8BBD0);
  static const ink = Color(0xFF111111);
  static const body = Color(0xFF4B4B4B);
  static const muted = Color(0xFF777777);
  static const border = Color(kMinimal ? 0xFFE4E0DA : 0xFFECE6E8);
  static const bg = Color(kMinimal ? 0xFFF3F1EE : 0xFFFFFFFF);
  static const ivory = Color(0xFFF5F5F5);
  static const green = Color(0xFF15803D);
  static const amber = Color(0xFFD97706);
  static const red = Color(0xFFDC2626);
  static const gold = Color(0xFFF3C77B);

  static const header = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(kMinimal ? 0xFF000000 : 0xFF5E0828), burgundy, burgundy2]);
  static const pinkGradient = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [pink, burgundy]);

  static List<BoxShadow> softShadow([double o = .06]) => [
        BoxShadow(color: const Color(0xFF3A0A1C).withValues(alpha: o), blurRadius: 24, offset: const Offset(0, 8)),
      ];
}

class _SmoothTransitions extends PageTransitionsBuilder {
  const _SmoothTransitions();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(position: Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero).animate(curved), child: child),
    );
  }
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: GColors.burgundy, primary: GColors.burgundy, secondary: GColors.pink, surface: Colors.white),
  );
  final text = GoogleFonts.getTextTheme(kFont, base.textTheme).apply(bodyColor: GColors.ink, displayColor: GColors.ink);
  OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
  return base.copyWith(
    scaffoldBackgroundColor: GColors.bg,
    textTheme: text,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _SmoothTransitions(),
      TargetPlatform.iOS: _SmoothTransitions(),
      TargetPlatform.windows: _SmoothTransitions(),
    }),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: GColors.ink,
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 18, color: GColors.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: const TextStyle(color: GColors.muted, fontSize: 14),
      border: ob(GColors.border),
      enabledBorder: ob(GColors.border),
      focusedBorder: ob(GColors.burgundy, 1.6),
      errorBorder: ob(GColors.red),
      focusedErrorBorder: ob(GColors.red, 1.6),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: GColors.ink,
      contentTextStyle: GoogleFonts.getFont(kFont, color: Colors.white, fontSize: 13.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
    dividerTheme: const DividerThemeData(color: GColors.border, space: 1),
  );
}

/// Display style for promo titles (banner headings).
TextStyle serif(double size, {Color color = Colors.white, FontWeight weight = FontWeight.w700}) =>
    GoogleFonts.getFont(kFont, fontSize: size, color: color, fontWeight: weight, height: 1.05, letterSpacing: -.4);

extension RevealX on Widget {
  Widget reveal([int i = 0, double dy = .08]) => animate()
      .fadeIn(duration: 450.ms, delay: (55 * i).ms, curve: Curves.easeOut)
      .slideY(begin: dy, end: 0, duration: 500.ms, delay: (55 * i).ms, curve: Curves.easeOutCubic);
}

void toast(BuildContext context, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    backgroundColor: error ? GColors.red : GColors.ink,
    content: Row(children: [
      Icon(error ? Icons.error_outline_rounded : Icons.check_circle_rounded, color: Colors.white, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text(msg)),
    ]),
  ));
}

/// Card that shrinks slightly when pressed.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable({super.key, required this.child, this.onTap, this.scale = .97});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(scale: _down ? widget.scale : 1, duration: const Duration(milliseconds: 120), curve: Curves.easeOut, child: widget.child),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final bool solid;
  const Pill(this.text, this.color, {super.key, this.solid = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: solid ? color : color.withValues(alpha: .12), borderRadius: BorderRadius.circular(kMinimal ? 20 : 4)),
        child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: solid ? Colors.white : color)),
      );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;
  final EdgeInsets padding;
  const SectionHeader(this.title, {super.key, this.subtitle, this.onViewAll, this.padding = kMinimal ? const EdgeInsets.fromLTRB(20, 24, 20, 12) : const EdgeInsets.fromLTRB(12, 14, 12, 8)});
  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 20, fontWeight: kMinimal ? FontWeight.w600 : FontWeight.w700, letterSpacing: -.4)),
              if (kClassic)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Transform(
                    transform: Matrix4.skewX(-.4),
                    child: Container(width: 26, height: 3, decoration: BoxDecoration(color: const Color(0xFFD81B60), borderRadius: BorderRadius.circular(2))),
                  ),
                ),
              if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(subtitle!, style: const TextStyle(fontSize: 12.5, color: GColors.muted))),
            ]),
          ),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Text('See all',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: GColors.burgundy,
                    decoration: kMinimal ? TextDecoration.underline : null,
                  )),
            ),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: GColors.blush, shape: BoxShape.circle),
              child: Icon(icon, size: 38, color: GColors.burgundy),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: GColors.muted, height: 1.4)),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 18),
              AppButton(actionLabel!, onTap: onAction, expand: false),
            ],
          ]),
        ),
      );
}

/// Main pink action button (Add to Bag, Checkout ...).
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool outline;
  final bool expand;
  final Color color;
  const AppButton(this.text, {super.key, this.onTap, this.icon, this.outline = false, this.expand = true, this.color = GColors.pink});
  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    final fg = outline ? color : Colors.white;
    final child = Container(
      height: 52,
      width: expand ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: outline ? Colors.white : (off ? const Color(0xFFCFC4C8) : color),
        borderRadius: BorderRadius.circular(kMinimal ? 14 : 8),
        border: outline ? Border.all(color: color, width: 1.4) : null,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
        if (icon != null) ...[Icon(icon, color: fg, size: 20), const SizedBox(width: 8)],
        Flexible(child: Text(kClassic ? text.toUpperCase() : text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: kClassic ? 13.5 : 15, letterSpacing: kClassic ? .6 : 0))),
      ]),
    );
    return Pressable(onTap: onTap, child: child);
  }
}

class SearchBox extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly, autofocus;
  final Widget? trailing;
  const SearchBox({super.key, this.controller, this.hint = 'Search', this.onChanged, this.onSubmitted, this.onTap, this.readOnly = false, this.autofocus = false, this.trailing});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.04)),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onTap: onTap,
          readOnly: readOnly,
          autofocus: autofocus,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 14.5),
          decoration: InputDecoration(
            hintText: hint,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            prefixIcon: const Icon(Icons.search_rounded, color: GColors.muted),
            suffixIcon: trailing,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      );
}

/// Round white icon with an optional count badge (bag, heart).
class BadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  final VoidCallback onTap;
  final bool light;
  const BadgeIcon(this.icon, {super.key, this.count = 0, required this.onTap, this.light = true});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: light ? Colors.white.withValues(alpha: .14) : Colors.white, shape: BoxShape.circle, border: light ? null : Border.all(color: GColors.border)),
              child: Icon(icon, size: 20, color: light ? Colors.white : GColors.ink),
            ),
            if (count > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white, width: 1.5)),
                  alignment: Alignment.center,
                  child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ),
          ]),
        ),
      );
}
