import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/account.dart';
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
        0 => const HomeScreen(),
        1 => const CategoriesScreen(),
        2 => const BagScreen(),
        _ => const AccountScreen(),
      };

  void _select(int i, {bool fromOutside = false}) {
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
          body: IndexedStack(index: _i, children: [
            for (var i = 0; i < 4; i++)
              Navigator(
                key: _navs[i],
                observers: [HeroController()],
                onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => _root(i)),
              ),
          ]),
          bottomNavigationBar: _FooterNav(index: _i, onTap: _select),
        ),
      );
}

/// White floating footer, icon with label under it, soft blush circle behind the active icon.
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

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final bag = context.watch<Store>().bagCount;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottom > 0 ? bottom : 12),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 28, offset: const Offset(0, 8))],
        ),
        child: Row(children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap(i);
                },
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Stack(clipBehavior: Clip.none, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      width: i == index ? 52 : 40,
                      height: 34,
                      decoration: BoxDecoration(color: i == index ? GColors.blush : Colors.transparent, borderRadius: BorderRadius.circular(17)),
                      child: Icon(i == index ? _items[i].$2 : _items[i].$1, size: 23, color: i == index ? GColors.burgundy : GColors.muted),
                    ),
                    if (i == 2 && bag > 0)
                      Positioned(
                        right: i == index ? 4 : -2,
                        top: -3,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 18),
                          height: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white, width: 1.5)),
                          alignment: Alignment.center,
                          child: Text('$bag', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 3),
                  Text(_items[i].$3,
                      style: TextStyle(fontSize: 11.5, fontWeight: i == index ? FontWeight.w800 : FontWeight.w500, color: i == index ? GColors.ink : GColors.muted)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
