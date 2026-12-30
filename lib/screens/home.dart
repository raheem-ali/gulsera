import '../pic.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../design.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';
import 'seller.dart';
import 'shop.dart';
import 'search.dart';
import 'wishlist.dart';

const websiteUrl = 'https://gulsera.vercel.app';

typedef HeroSlide = ({String kicker, String title, String copy, String image, String cat, String? sub});

/// Home: light header, search, sliding category tabs, and a feed that slides in from
/// the side when the tab changes (tap a tab or swipe the feed).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  /// (label, kind): kind is 'all', 'sale' or a category slug.
  late final List<(String, String)> _tabs = [
    ('All', 'all'),
    for (final (label, cat) in mainNav)
      if (cat == null) (label, 'sale') else if (categoryShown(cat)) (label, cat),
  ];
  late final TabController _tc = TabController(length: _tabs.length, vsync: this);
  int _cur = 0;
  int _dir = 1;

  @override
  void initState() {
    super.initState();
    _tc.addListener(() {
      if (_tc.index != _cur) {
        HapticFeedback.selectionClick();
        setState(() {
          _dir = _tc.index > _cur ? 1 : -1;
          _cur = _tc.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  void _pick(String kind) {
    final i = _tabs.indexWhere((t) => t.$2 == kind);
    if (i >= 0) {
      _tc.animateTo(i);
    } else {
      push(context, ExploreScreen(category: kind));
    }
  }

  void _swipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 300) return;
    final i = (_cur + (v < 0 ? 1 : -1)).clamp(0, _tabs.length - 1);
    if (i != _cur) _tc.animateTo(i);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: GColors.bg,
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(children: [
                    SizedBox(
                      width: 88,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: BadgeIcon(Icons.menu_rounded, light: false, onTap: () => MainShell.goTab(1)),
                      ),
                    ),
                    const Expanded(child: Center(child: GulseraLogo(height: 24, white: false))),
                    BadgeIcon(Icons.favorite_border_rounded, light: false, count: s.wishlist.length, onTap: () => push(context, const WishlistScreen())),
                    const SizedBox(width: 8),
                    BadgeIcon(Icons.shopping_bag_outlined, light: false, count: s.bagCount, onTap: () => MainShell.goTab(2)),
                  ]),
                ).reveal(0),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Row(children: [
                    Expanded(child: SearchBox(hint: 'Search kurtis, lawn, abayas', readOnly: true, onTap: () => push(context, const SearchScreen()))),
                    const SizedBox(width: 10),
                    Pressable(
                      onTap: () => push(context, const ExploreScreen()),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(color: GColors.burgundy, borderRadius: BorderRadius.circular(kMinimal ? 16 : 10)),
                        child: const Icon(Icons.tune_rounded, color: Colors.white, size: 21),
                      ),
                    ),
                  ]),
                ).reveal(1),
              ),
              SliverToBoxAdapter(child: _SlidingTabs(controller: _tc, labels: [for (final t in _tabs) t.$1]).reveal(2)),
              SliverToBoxAdapter(
                child: GestureDetector(
                  onHorizontalDragEnd: _swipe,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: Curves.easeOutCubic,
                    layoutBuilder: (cur, _) => cur ?? const SizedBox(),
                    transitionBuilder: (c, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(position: Tween(begin: Offset(.1 * _dir, 0), end: Offset.zero).animate(a), child: c),
                    ),
                    child: _Feed(key: ValueKey(_cur), kind: _tabs[_cur].$2, label: _tabs[_cur].$1, onPick: _pick),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: kMinimal ? 24 : 8)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Category tabs. Minimal: black pill slides behind the label. Classic: burgundy underline slides.
class _SlidingTabs extends StatelessWidget {
  final TabController controller;
  final List<String> labels;
  const _SlidingTabs({required this.controller, required this.labels});

  @override
  Widget build(BuildContext context) {
    final bar = TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerColor: Colors.transparent,
      indicatorSize: kMinimal ? TabBarIndicatorSize.tab : TabBarIndicatorSize.label,
      indicatorAnimation: TabIndicatorAnimation.elastic,
      indicator: kMinimal
          ? BoxDecoration(color: GColors.burgundy, borderRadius: BorderRadius.circular(30))
          : const UnderlineTabIndicator(borderSide: BorderSide(width: 3, color: GColors.burgundy), borderRadius: BorderRadius.vertical(top: Radius.circular(3))),
      labelColor: kMinimal ? Colors.white : GColors.burgundy,
      unselectedLabelColor: GColors.muted,
      labelStyle: GoogleFonts.getFont(kFont, fontSize: 13.5, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.getFont(kFont, fontSize: 13.5, fontWeight: FontWeight.w500),
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      padding: EdgeInsets.zero,
      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
      tabs: [for (final l in labels) Tab(height: kMinimal ? 38 : 44, text: l)],
    );
    if (kMinimal) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), border: Border.all(color: GColors.border)),
        child: bar,
      );
    }
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: GColors.border))),
      child: bar,
    );
  }
}

class _Feed extends StatelessWidget {
  final String kind, label;
  final ValueChanged<String> onPick;
  const _Feed({super.key, required this.kind, required this.label, required this.onPick});

  List<Product> get _items {
    final l = products.where((p) => kind == 'all' || (kind == 'sale' ? p.onSale : inCategory(p, kind))).toList();
    l.sort((a, b) {
      if (a.inStock != b.inStock) return a.inStock ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return l;
  }

  void _seeAll(BuildContext context, {bool newOnly = false}) => push(
        context,
        kind == 'all'
            ? ExploreScreen(newOnly: newOnly)
            : kind == 'sale'
                ? const ExploreScreen(sale: true)
                : ExploreScreen(category: kind),
      );

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final fresh = items.where((p) => p.newArrival && p.inStock).toList();
    final rail = (fresh.length > 2 ? fresh : items.where((p) => p.inStock).toList()).take(10).toList();
    final cat = categoryBySlug(kind);
    final List<HeroSlide> slides = kind == 'all'
        ? heroSlides
        : [
            (
              kicker: kind == 'sale' ? 'ON SALE' : 'COLLECTION',
              title: kind == 'sale' ? 'Up to ${items.map((p) => p.discount).fold(0, (a, b) => a > b ? a : b)}%\noff' : label,
              copy: '${items.length} pieces',
              image: cat?.image ?? img('p3.jpg'),
              cat: kind,
              sub: null,
            ),
          ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Hero(slides: slides, onOpen: (s) => s.cat == 'sale' ? push(context, const ExploreScreen(sale: true)) : push(context, ExploreScreen(category: s.cat, sub: s.sub))).reveal(0),
      if (kClassic && kind == 'all') const _DealStrip().reveal(1),
      if (kind == 'all') ...[
        const SectionHeader('Shop by category').reveal(1),
        if (kClassic)
          SizedBox(
            height: 176,
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 6, crossAxisSpacing: 6, mainAxisExtent: 66),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final c = categories[i];
                return InkWell(
                  onTap: () => onPick(c.slug),
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: _pastel[i % _pastel.length], borderRadius: BorderRadius.circular(12)),
                      child: ClipRRect(borderRadius: BorderRadius.circular(9), child: gImage(c.image, width: 50, height: 50, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                    ),
                    const SizedBox(height: 3),
                    Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                  ]),
                );
              },
            ),
          )
        else
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final c = categories[i];
              return Pressable(
                onTap: () => onPick(c.slug),
                child: Column(children: [
                  Container(
                    width: 66,
                    height: 66,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: kMinimal ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: kMinimal ? null : BorderRadius.circular(16),
                      gradient: kMinimal ? null : const LinearGradient(colors: [Color(0xFFD81B60), GColors.burgundy]),
                      color: kMinimal ? GColors.burgundy : null,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: kMinimal ? BoxShape.circle : BoxShape.rectangle,
                        borderRadius: kMinimal ? null : BorderRadius.circular(14),
                        border: Border.all(color: GColors.bg, width: 2),
                        image: DecorationImage(image: gProvider(c.image), fit: BoxFit.cover, alignment: Alignment.topCenter),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(c.name.split(' ').first, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                ]),
              ).animate().fadeIn(delay: (60 * i).ms, duration: 400.ms).scale(begin: const Offset(.85, .85), delay: (60 * i).ms, duration: 450.ms, curve: Curves.easeOutBack);
            },
          ),
        ),
        SectionHeader('Shop by boutique', subtitle: '${sellers.length} boutiques, each with its own delivery').reveal(2),
        SizedBox(
          height: kMinimal ? 196 : 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: sellers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => BoutiqueCard(sellers[i]).animate().fadeIn(delay: (80 * i).ms, duration: 400.ms).slideX(begin: .2, delay: (80 * i).ms, duration: 500.ms, curve: Curves.easeOutCubic),
          ),
        ),
      ],
      if (rail.isNotEmpty) ...[
        SectionHeader(kind == 'sale' ? 'On sale now' : 'New arrivals', onViewAll: () => _seeAll(context, newOnly: true)).reveal(2),
        _Rail(rail, tag: 'rail-$kind').reveal(3),
      ],
      SectionHeader('Popular', subtitle: '${items.length} pieces', onViewAll: () => _seeAll(context)).reveal(4),
      LayoutBuilder(builder: (ctx, c) {
        final w = kMinimal ? (c.maxWidth - 32 - 12) / 2 : (c.maxWidth - 16 - 6) / 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: kMinimal ? 16 : 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: kMinimal ? 14 : 6, crossAxisSpacing: kMinimal ? 12 : 6, mainAxisExtent: ProductCard.heightFor(ctx, w)),
          itemCount: items.length,
          itemBuilder: (_, i) => ProductCard(items[i], tag: 'grid-$kind').reveal(5 + i % 6, .06),
        );
      }),
      if (kind == 'all')
        Padding(
          padding: kMinimal ? const EdgeInsets.fromLTRB(16, 24, 16, 0) : const EdgeInsets.fromLTRB(8, 12, 8, 0),
          child: Pressable(
            onTap: () => push(context, const SellerHubScreen()),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(gradient: GColors.header, borderRadius: BorderRadius.circular(kMinimal ? 26 : 14)),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Own a boutique?', style: serif(22)),
                    const SizedBox(height: 6),
                    Text('Sell on Gulsera. Set your own prices and delivery charges.', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13, height: 1.4)),
                    const SizedBox(height: 14),
                    ArrowButton('Start selling', white: true, onTap: () => push(context, const SellerHubScreen())),
                  ]),
                ),
                const Icon(Icons.storefront_rounded, size: 68, color: Colors.white24),
              ]),
            ),
          ),
        ),
    ]);
  }
}

/// Photo hero with a slow zoom, kicker, big title and a Discover button. Auto-slides when it has more than one slide.
class _Hero extends StatefulWidget {
  final List<HeroSlide> slides;
  final ValueChanged<HeroSlide> onOpen;
  const _Hero({required this.slides, required this.onOpen});
  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  final _pc = PageController();
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    if (widget.slides.length > 1) {
      _t = Timer.periodic(const Duration(milliseconds: 3800), (_) {
        if (_pc.hasClients) _pc.animateToPage((_i + 1) % widget.slides.length, duration: const Duration(milliseconds: 650), curve: Curves.easeOutCubic);
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: kMinimal ? const EdgeInsets.fromLTRB(16, 16, 16, 0) : const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(kMinimal ? 24 : 8),
          child: SizedBox(
            height: kMinimal ? 210 : 150,
            child: Stack(children: [
              PageView.builder(
                controller: _pc,
                itemCount: widget.slides.length,
                onPageChanged: (i) => setState(() => _i = i),
                itemBuilder: (_, i) {
                  final s = widget.slides[i];
                  return GestureDetector(
                    onTap: () => widget.onOpen(s),
                    child: Stack(fit: StackFit.expand, children: [
                      gImage(s.image, fit: BoxFit.cover, alignment: Alignment.topCenter)
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 9.seconds, curve: Curves.easeInOut),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            Color(kMinimal ? 0xC0000000 : 0xD92B0815),
                            Color(kMinimal ? 0x40000000 : 0x592B0815),
                            Color(0x00000000),
                          ], stops: [0, .55, 1]),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(s.kicker, style: const TextStyle(color: Color(kMinimal ? 0xFFE8E2DA : 0xFFFFC7DA), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .6)),
                          const SizedBox(height: 6),
                          Text(s.title, style: serif(28)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kMinimal ? 10 : 6)),
                            child: const Row(mainAxisSize: MainAxisSize.min, children: [
                              Text('Discover', style: TextStyle(color: GColors.burgundy, fontWeight: FontWeight.w700, fontSize: 12.5)),
                              SizedBox(width: 6),
                              Icon(Icons.north_east_rounded, size: 15, color: GColors.burgundy),
                            ]),
                          ),
                        ]),
                      ),
                    ]),
                  );
                },
              ),
              if (widget.slides.length > 1)
                Positioned(
                  right: 18,
                  bottom: 20,
                  child: Row(children: [
                    for (var k = 0; k < widget.slides.length; k++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutBack,
                        margin: const EdgeInsets.only(left: 5),
                        width: k == _i ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(color: k == _i ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(4)),
                      ),
                  ]),
                ),
            ]),
          ),
        ),
      );
}

/// Horizontal product row with a small progress bar under it.
class _Rail extends StatefulWidget {
  final List<Product> items;
  final String tag;
  const _Rail(this.items, {required this.tag});
  @override
  State<_Rail> createState() => _RailState();
}

class _RailState extends State<_Rail> {
  final _sc = ScrollController();

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const w = 156.0;
    return Column(children: [
      SizedBox(
        height: ProductCard.heightFor(context, w),
        child: ListView.separated(
          controller: _sc,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: widget.items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => ProductCard(widget.items[i], tag: widget.tag, width: w),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: 90,
        height: 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: ColoredBox(
            color: GColors.border,
            child: AnimatedBuilder(
              animation: _sc,
              builder: (_, _) {
                var frac = .4, pos = 0.0;
                if (_sc.hasClients && _sc.position.hasContentDimensions) {
                  final p = _sc.position;
                  final total = p.maxScrollExtent + p.viewportDimension;
                  frac = (p.viewportDimension / total).clamp(.15, 1.0);
                  pos = p.maxScrollExtent <= 0 ? 0 : (p.pixels / p.maxScrollExtent).clamp(0.0, 1.0);
                }
                return Align(
                  alignment: Alignment(pos * 2 - 1, 0),
                  child: FractionallySizedBox(widthFactor: frac, heightFactor: 1, child: const ColoredBox(color: GColors.burgundy)),
                );
              },
            ),
          ),
        ),
      ),
    ]);
  }
}


const _pastel = [Color(0xFFFFD6E0), Color(0xFFFFE8C2), Color(0xFFD9F2E3), Color(0xFFDCE7FF), Color(0xFFEBDDFF), Color(0xFFFFF3B0)];

/// Classic home: bright deal strip built from the real sale items.
class _DealStrip extends StatelessWidget {
  const _DealStrip();

  @override
  Widget build(BuildContext context) {
    final sale = products.where((p) => p.onSale && p.inStock).toList();
    if (sale.isEmpty) return const SizedBox.shrink();
    final top = sale.map((p) => p.discount).reduce((a, b) => a > b ? a : b);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Pressable(
        onTap: () => push(context, const ExploreScreen(sale: true)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFE11D48), Color(0xFFFF6A00)]),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(children: [
            const Icon(Icons.bolt_rounded, color: Color(0xFFFFE066), size: 22)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(begin: .85, end: 1.15, duration: 600.ms),
            const SizedBox(width: 4),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('MEGA DEALS', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: .4)),
                Text('${sale.length} pieces on sale', style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFFFE066), borderRadius: BorderRadius.circular(4)),
              child: Text('UP TO $top% OFF', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF7A0A2A))),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}
