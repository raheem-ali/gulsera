import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'design.dart';

import 'screens/account.dart';
import 'screens/arobix.dart';
import 'screens/zyra.dart';
import 'screens/hollin.dart';
import 'screens/wishlist.dart';
import 'screens/bag.dart';
import 'screens/categories.dart';
import 'screens/home.dart';
import 'store.dart';
import 'theme.dart';

/// The shop opens straight away, no login. Tabs: Home, Categories, Bag, Account.
/// Each tab has its own navigator so pages opened inside it keep the footer.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Switch to tab [i] (0 Home, 1 Categories, 2 Bag, 3 Account).
  static void goTab(int i) => _MainShellState._live?._select(i, fromOutside: true);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;
  static _MainShellState? _live;
  final _navs = List.generate(4, (_) => GlobalKey<NavigatorState>());

  @override
  void initState() {
    super.initState();
    _live = this;
  }

  @override
  void dispose() {
    if (_live == this) _live = null;
    super.dispose();
  }

  Widget _root(int i) => switch (i) {
        0 => kArobix ? const ArobixHome() : (kZyra ? const ZyraHome() : (kHollin ? const HollinHome() : const HomeScreen())),
        1 => kZyra ? const ZyraExplore() : (kHollin ? const HollinMenu() : const CategoriesScreen()),
        2 => const BagScreen(),
        _ => kArobix ? const ArobixAccount() : const AccountScreen(),
      };

  void _select(int i, {bool fromOutside = false}) {
    if (i == 4) {
      // Hollin footer: Saved opens on top of the current tab.
      _navs[_i].currentState?.push(MaterialPageRoute(builder: (_) => const WishlistScreen()));
      return;
    }
    if (i == _i) {
      _navs[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      if (fromOutside) _navs[i].currentState?.popUntil((r) => r.isFirst);
      setState(() => _i = i);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          final nav = _navs[_i].currentState;
          if (nav != null && nav.canPop()) {
            nav.pop();
          } else if (_i != 0) {
            setState(() => _i = 0);
          } else {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
          backgroundColor: GColors.bg,
          extendBody: kHollin, // Hollin footer is frosted glass over the page
          body: IndexedStack(index: _i, children: [
            for (var i = 0; i < 4; i++)
              Navigator(
                key: _navs[i],
                observers: [HeroController()],
                onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => _root(i)),
              ),
          ]),
          bottomNavigationBar: kHollin
              ? HollinNav(index: _i, onTap: _select)
              : kArobix
              ? ArobixNav(index: _i, onTap: _select)
              : (kZyra ? ZyraNav(index: _i, onTap: _select) : _FooterNav(index: _i, onTap: _select)),
        ),
      );
}

/// Footer with a sliding highlight.
/// Minimal: black floating pill, white bubble slides under the active icon.
/// Classic: flat white bar with labels, a burgundy line slides along the top.
class _FooterNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _FooterNav({required this.index, required this.onTap});

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Categories'),
    (Icons.shopping_bag_outlined, Icons.shopping_bag_rounded, 'Bag'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Account'),
  ];

  Widget _badge(int n) => Container(
        constraints: const BoxConstraints(minWidth: 18),
        height: 18,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: const Color(0xFFB3184F), borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white, width: 1.5)),
        alignment: Alignment.center,
        child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
      ).animate(key: ValueKey(n)).scale(begin: const Offset(1.5, 1.5), duration: 350.ms, curve: Curves.easeOutBack);

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final bag = context.watch<Store>().bagCount;
    const slide = Duration(milliseconds: 480);
    const curve = Curves.easeOutBack;

    Widget tab(int i, Color on, Color off, {required bool label}) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap(i);
            },
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Stack(clipBehavior: Clip.none, children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Icon(i == index ? _items[i].$2 : _items[i].$1, key: ValueKey(i == index), size: 24, color: i == index ? on : off),
                ),
                if (i == 2 && bag > 0) Positioned(right: -10, top: -6, child: _badge(bag)),
              ]),
              if (label) ...[
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: GoogleFonts.getFont(kFont, fontSize: 11, fontWeight: i == index ? FontWeight.w700 : FontWeight.w500, color: i == index ? on : off),
                  child: Text(_items[i].$3),
                ),
              ],
            ]),
          ),
        );

    if (kMinimal) {
      return Padding(
        padding: EdgeInsets.fromLTRB(48, 0, 48, bottom > 0 ? bottom : 14),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: LayoutBuilder(builder: (_, c) {
            final w = c.maxWidth / 4;
            return Stack(children: [
              AnimatedPositioned(
                duration: slide,
                curve: curve,
                left: index * w + 7,
                top: 7,
                width: w - 14,
                height: 50,
                child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25))),
              ),
              Row(children: [for (var i = 0; i < 4; i++) tab(i, const Color(0xFF111111), Colors.white.withValues(alpha: .6), label: false)]),
            ]);
          }),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: GColors.border)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 20, offset: const Offset(0, -6))],
      ),
      child: SizedBox(
        height: 68,
        child: LayoutBuilder(builder: (_, c) {
          final w = c.maxWidth / 4;
          return Stack(children: [
            AnimatedPositioned(
              duration: slide,
              curve: curve,
              left: index * w + 22,
              top: 0,
              width: w - 44,
              height: 3,
              child: Container(decoration: const BoxDecoration(color: GColors.burgundy, borderRadius: BorderRadius.vertical(bottom: Radius.circular(3)))),
            ),
            Row(children: [for (var i = 0; i < 4; i++) tab(i, GColors.burgundy, const Color(0xFF9A8D92), label: true)]),
          ]);
        }),
      ),
    );
  }
}
