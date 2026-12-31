// "Hollin" look (DESIGN=hollin): white pages, pastel product tiles, a big pink promo card,
// a floating pill footer with a separate round bag button, and products that fly into the bag.
// Uses the live catalogue from api.gulsera.com (see api.dart), in Gulsera colours.

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../data.dart';
import '../pic.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';
import 'search.dart';

const _ink = Color(0xFF141414);
const _soft = Color(0xFFF3F3F3);
const _grey = Color(0xFF8A8A8A);

/// Pastel backgrounds for tiles. Gulsera palette: no yellow or orange.
const _pastels = [Color(0xFFFCE4EC), Color(0xFFE3EFE6), Color(0xFFEDE7F6), Color(0xFFE3F0F8), Color(0xFFF3E5EC), Color(0xFFE8EEF0)];
Color _pastel(int i) => _pastels[i % _pastels.length];

TextStyle _t(double size, {FontWeight w = FontWeight.w600, Color c = _ink, double h = 1.15, double ls = -.2, FontStyle? style}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: h, letterSpacing: ls, fontStyle: style);

void _quickAdd(BuildContext context, Product p) =>
    context.read<Store>().addToBag(p, p.sizes.first, p.colors.isEmpty ? '' : p.colors.first.name);

// ---------------------------------------------------------------------------
// Fly to bag

/// Sends a small copy of [image] from the widget at [from] to the round bag button, then adds the item.
void flyToBag(BuildContext context, GlobalKey from, Product p, {VoidCallback? onLanded}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final fromBox = from.currentContext?.findRenderObject() as RenderBox?;
  final toBox = HollinNav.bagKey.currentContext?.findRenderObject() as RenderBox?;
  if (fromBox == null || toBox == null || !fromBox.attached || !toBox.attached) {
    _quickAdd(context, p);
    onLanded?.call();
    return;
  }
  final start = fromBox.localToGlobal(Offset.zero) & fromBox.size;
  final end = toBox.localToGlobal(toBox.size.center(Offset.zero));
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Flyer(
      start: start,
      end: end,
      image: p.images.first,
      onDone: () {
        entry.remove();
        if (context.mounted) _quickAdd(context, p);
        onLanded?.call();
      },
    ),
  );
  overlay.insert(entry);
}

class _Flyer extends StatefulWidget {
  final Rect start;
  final Offset end;
  final String image;
  final VoidCallback onDone;
  const _Flyer({required this.start, required this.end, required this.image, required this.onDone});
  @override
  State<_Flyer> createState() => _FlyerState();
}

class _FlyerState extends State<_Flyer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Genie: the photo lifts out of its tile, narrows into a ribbon and pours into the bag.
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final v = _c.value;
            final r = widget.start, b = widget.end;
            final lift = Curves.easeOut.transform((v / .22).clamp(0, 1)); // 0..1 during the lift
            final t = Curves.easeInCubic.transform(((v - .18) / .82).clamp(0, 1)); // 0..1 during the pour
            final grow = 1 + .06 * lift * (1 - t);
            // Width collapses quickly, height stretches then drains into the bag.
            final w = (r.width * grow) * (1 - Curves.easeOutCubic.transform(t)) + 14 * t;
            final h = (r.height * grow) * (1 + .25 * math.sin(math.pi * t)) * (1 - t * t) + 14 * t * t;
            final cx = r.center.dx + (b.dx - r.center.dx) * Curves.easeInOut.transform(t);
            final bottom = (r.bottom - 10 * lift) + (b.dy - r.bottom) * Curves.easeInQuad.transform(t);
            final tilt = -.10 * lift * (1 - t) + (b.dx > r.center.dx ? .2 : -.2) * math.sin(math.pi * t) * .5;
            return Stack(children: [
              Positioned(
                left: cx - w / 2,
                top: bottom - h,
                width: w,
                height: h,
                child: Opacity(
                  opacity: t > .9 ? (1 - t) / .1 : 1,
                  child: Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, .0015)
                      ..rotateX(tilt),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20 * (1 - t) + 7 * t),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18 * lift), blurRadius: 18, offset: const Offset(0, 10))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20 * (1 - t) + 7 * t),
                        child: gImage(widget.image, fit: BoxFit.fill, alignment: Alignment.topCenter),
                      ),
                    ),
                  ),
                ),
              ),
            ]);
          },
        ),
      );
}

// ---------------------------------------------------------------------------
// Footer: floating pill (Home, Menu, Saved, Account) + round bag button

class HollinNav extends StatelessWidget {
  /// 0 Home, 1 Menu, 2 Bag, 3 Account, 4 Saved.
  final int index;
  final ValueChanged<int> onTap;
  const HollinNav({super.key, required this.index, required this.onTap});

  static final bagKey = GlobalKey(debugLabel: 'hollin-bag');

  static const _items = [
    (0, Icons.home_outlined, Icons.home_rounded, 'Home'),
    (1, Icons.storefront_outlined, Icons.storefront_rounded, 'Menu'),
    (4, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
    (3, Icons.person_outline_rounded, Icons.person_rounded, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final count = context.select<Store, int>((s) => s.bagCount);
    // Frosted glass pill: the page scrolls underneath it (Scaffold.extendBody in shell.dart).
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottom + 10),
      child: Row(children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 8))]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withValues(alpha: .9)),
                  ),
                  child: Row(children: [
                    for (final it in _items)
                      _PillItem(active: index == it.$1, icon: index == it.$1 ? it.$3 : it.$2, label: it.$4, onTap: () => onTap(it.$1)),
                  ]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => onTap(2),
          child: Stack(clipBehavior: Clip.none, children: [
            AnimatedContainer(
              key: bagKey,
              duration: const Duration(milliseconds: 250),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: GColors.pink,
                shape: BoxShape.circle,
                border: Border.all(color: index == 2 ? _ink : Colors.transparent, width: 2),
                boxShadow: [BoxShadow(color: GColors.pink.withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 25),
            ).animate(key: ValueKey('bag$count')).scaleXY(begin: count > 0 ? 1.15 : 1, end: 1, duration: 380.ms, curve: Curves.easeOutBack),
            if (count > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(11), border: Border.all(color: Colors.white, width: 2)),
                  alignment: Alignment.center,
                  child: Text('$count', style: _t(10.5, w: FontWeight.w800, c: Colors.white, h: 1)),
                ).animate(key: ValueKey(count)).scale(begin: const Offset(1.6, 1.6), duration: 360.ms, curve: Curves.easeOutBack),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _PillItem extends StatelessWidget {
  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PillItem({required this.active, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        flex: active ? 2 : 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(color: active ? _ink : Colors.transparent, borderRadius: BorderRadius.circular(24)),
            alignment: Alignment.center,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 21, color: active ? Colors.white : _ink),
              Flexible(child: AnimatedSize(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: active
                    ? Padding(padding: const EdgeInsets.only(left: 6), child: Text(label, maxLines: 1, style: _t(13.5, w: FontWeight.w700, c: Colors.white)))
                    : const SizedBox.shrink(),
              )),
            ]),
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// Home

/// Pull down to reload the live catalogue.
Future<void> _refresh(State s) => loadLiveCatalogue();

class HollinHome extends StatefulWidget {
  const HollinHome({super.key});
  @override
  State<HollinHome> createState() => _HollinHomeState();
}

/// Rebuilds a Hollin screen when the live catalogue arrives or changes.
mixin _LiveCatalogue<T extends StatefulWidget> on State<T> {
  late final _live = Listenable.merge([catalogue, catalogueVersion]);
  void _changed() => mounted ? setState(() {}) : null;
  @override
  void initState() {
    super.initState();
    _live.addListener(_changed);
  }

  @override
  void dispose() {
    _live.removeListener(_changed);
    super.dispose();
  }

  /// Loading or error screen while there is no real catalogue yet, else null.
  Widget? get _waiting => switch (catalogue.value) {
        CatalogueState.live => null,
        CatalogueState.loading => const _CatalogueLoading(),
        CatalogueState.failed => const _CatalogueError(),
      };
}

class _CatalogueLoading extends StatelessWidget {
  const _CatalogueLoading();
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    Widget box(double h, {double? w, double r = 22}) => Container(width: w, height: h, decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(r)));
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.fromLTRB(20, top + 12, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const GulseraLogo(height: 30, white: false), const Spacer(), box(42, w: 42, r: 21)]),
          const SizedBox(height: 14),
          box(48, r: 24),
          const SizedBox(height: 16),
          box(300, r: 28),
          const SizedBox(height: 22),
          box(18, w: 120, r: 6),
          const SizedBox(height: 14),
          Row(children: [Expanded(child: box(150)), const SizedBox(width: 14), Expanded(child: box(150))]),
        ]).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: 1, end: .45, duration: 800.ms),
      ),
    );
  }
}

class _CatalogueError extends StatelessWidget {
  const _CatalogueError();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 90, height: 90, decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(28)), child: Icon(Icons.wifi_off_rounded, size: 38, color: GColors.pink.withValues(alpha: .8))),
              const SizedBox(height: 16),
              Text('Could not reach Gulsera', style: _t(18, w: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Check your internet connection and try again.', textAlign: TextAlign.center, style: _t(13, w: FontWeight.w400, c: _grey, h: 1.4)),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () => loadLiveCatalogue(),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(23)),
                  alignment: Alignment.center,
                  child: Text('Try again', style: _t(14, w: FontWeight.w700, c: Colors.white)),
                ),
              ),
            ]),
          ),
        ),
      );
}

class _HollinHomeState extends State<HollinHome> with _LiveCatalogue {
  @override
  Widget build(BuildContext context) {
    final waiting = _waiting;
    if (waiting != null) return waiting;
    final top = MediaQuery.paddingOf(context).top;
    final byNew = [...products]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final newIn = byNew.take(10).toList();
    final under = (products.where((p) => p.price <= 5000).toList()..sort((a, b) => a.price.compareTo(b.price))).take(10).toList();
    final feature = products.where((p) => p.onSale).firstOrNull ?? byNew.firstOrNull;
    final best = products.where((p) => p != feature).take(8).toList();
    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        color: GColors.pink,
        onRefresh: () => _refresh(this),
        child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()), slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 12, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const GulseraLogo(height: 30, white: false),
                const Spacer(),
                _RoundIcon(Icons.notifications_none_rounded, onTap: () {}),
              ]),
              const SizedBox(height: 14),
              _SearchPill(onTap: () => push(context, const SearchScreen())),
              const SizedBox(height: 16),
              const _PromoCard(),
            ]),
          ).animate().fadeIn(duration: 420.ms).moveY(begin: 12, end: 0, curve: Curves.easeOutCubic),
        ),
        if (categories.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Header('Shop by category', label: 'View all', onAll: () => MainShell.goTab(1))),
          const SliverToBoxAdapter(child: _CategoryStrip()),
        ],
        if (newIn.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Header('New in', onAll: () => push(context, HollinProducts(title: 'New in', items: byNew)))),
          SliverToBoxAdapter(child: _Rail(newIn, tag: 'hn')),
        ],
        if (under.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Header('Under PKR 5,000', onAll: () => push(context, HollinProducts(title: 'Under PKR 5,000', items: products.where((p) => p.price <= 5000).toList())))),
          SliverList.separated(
            itemCount: math.min(4, under.length),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _GiftRow(under[i], color: _pastel(i + 2))
                .animate()
                .fadeIn(delay: (70 * i).ms, duration: 380.ms)
                .moveY(begin: 10, end: 0, curve: Curves.easeOutCubic),
          ),
        ],
        if (feature != null) ...[
          SliverToBoxAdapter(child: _Header('For the festive season', onAll: () => push(context, HollinProducts(title: 'On sale', items: products.where((p) => p.onSale).toList())))),
          SliverToBoxAdapter(child: _FeatureCard(feature)),
        ],
        if (best.isNotEmpty) ...[
          SliverToBoxAdapter(child: _Header('Best sellers', onAll: () => push(context, HollinProducts(title: 'Best sellers', items: [...products])))),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 18, crossAxisSpacing: 14, childAspectRatio: .66),
              delegate: SliverChildBuilderDelegate((_, i) => _Tile(best[i], tag: 'hb', color: _pastel(i + 3), grid: true), childCount: best.length),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ]),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIcon(this.icon, {required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(width: 42, height: 42, decoration: const BoxDecoration(color: _soft, shape: BoxShape.circle), child: Icon(icon, size: 21, color: _ink)),
      );
}

class _SearchPill extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchPill({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(24)),
          child: Row(children: [
            const Icon(Icons.search_rounded, size: 21, color: _ink),
            const SizedBox(width: 10),
            Expanded(child: Text('Search kurtis, lawn, abayas…', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(14, w: FontWeight.w400, c: _grey))),
          ]),
        ),
      );
}

class _PromoCard extends StatelessWidget {
  const _PromoCard();

  @override
  Widget build(BuildContext context) {
    final sale = products.where((p) => p.onSale).toList();
    final maxOff = sale.isEmpty ? 0 : sale.map((p) => p.discount).reduce(math.max);
    final hero = (sale.isNotEmpty ? sale : products).firstOrNull;
    final winter = categories.where((c) => c.slug.contains('winter')).firstOrNull;
    void open() => push(context, winter != null ? HollinProducts(category: winter) : HollinProducts(title: 'On sale', items: products.where((p) => p.onSale).toList()));
    return GestureDetector(
      onTap: open,
      child: Container(
        height: 340,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(26)),
        child: Stack(children: [
          // Big word behind the product photo.
          Positioned(
            left: 0,
            right: 0,
            top: 6,
            child: FittedBox(
              fit: BoxFit.fitWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('WINTER', style: _t(120, w: FontWeight.w900, c: Colors.white, h: 1, ls: -4)),
              ),
            ),
          ),
          if (hero != null)
            Positioned(
              left: 70,
              right: 70,
              top: 74,
              bottom: 70,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: gImage(hero.images.first, fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            ).animate().fadeIn(delay: 150.ms, duration: 500.ms).scaleXY(begin: .94, end: 1, curve: Curves.easeOutCubic),
          // Round discount sticker.
          Positioned(
            right: 22,
            top: 170,
            child: Transform.rotate(
              angle: -.18,
              child: Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))]),
                alignment: Alignment.center,
                child: maxOff > 0
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('UP TO', style: _t(9, w: FontWeight.w800, c: GColors.pink, ls: .3)),
                        Text('$maxOff%', style: _t(25, w: FontWeight.w900, c: GColors.pink, h: 1, ls: -1)),
                        Text('OFF', style: _t(9, w: FontWeight.w800, c: GColors.pink, ls: .3)),
                      ])
                    : Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('NEW', style: _t(18, w: FontWeight.w900, c: GColors.pink, h: 1)),
                        Text('SEASON', style: _t(9, w: FontWeight.w800, c: GColors.pink, ls: .3)),
                      ]),
              ),
            ),
          ).animate().scale(delay: 380.ms, duration: 450.ms, curve: Curves.easeOutBack, begin: const Offset(.4, .4)),
          Positioned(
            left: 20,
            right: 16,
            bottom: 18,
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(winter?.name ?? 'Winter edit', style: _t(18, w: FontWeight.w700, c: Colors.white)),
                  const SizedBox(height: 3),
                  Text('Until 15 January', style: _t(12, w: FontWeight.w400, c: Colors.white.withValues(alpha: .85))),
                ]),
              ),
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Text('Shop now', style: _t(13.5, w: FontWeight.w700)),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 17, color: _ink),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title, label;
  final VoidCallback onAll;
  const _Header(this.title, {required this.onAll, this.label = 'See all'});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
        child: Row(children: [
          Expanded(child: Text(title, style: _t(19, w: FontWeight.w700))),
          GestureDetector(onTap: onAll, child: Text(label, style: _t(13, w: FontWeight.w600, c: GColors.pink))),
        ]),
      );
}

class _Rail extends StatelessWidget {
  final List<Product> items;
  final String tag;
  final int offset;
  const _Rail(this.items, {required this.tag, this.offset = 0});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 250,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (_, i) => SizedBox(width: 150, child: _Tile(items[i], tag: tag, color: _pastel(i + offset)))
              .animate()
              .fadeIn(delay: (60 * math.min(i, 5)).ms, duration: 380.ms)
              .moveX(begin: 16, end: 0, curve: Curves.easeOutCubic),
        ),
      );
}

/// Pastel product tile with a round add button. Tap the button: the photo flies into the bag.
class _Tile extends StatefulWidget {
  final Product p;
  final String tag;
  final Color color;
  final bool grid;
  const _Tile(this.p, {required this.tag, required this.color, this.grid = false});
  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  final _pic = GlobalKey();
  bool _added = false;
  bool _away = false; // photo is flying to the bag, tile shows only its colour

  void _add() {
    if (!widget.p.inStock || _added) return;
    setState(() {
      _added = true;
      _away = true;
    });
    flyToBag(context, _pic, widget.p, onLanded: () async {
      await Future.delayed(const Duration(milliseconds: 350));
      if (mounted) setState(() => _away = false);
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return GestureDetector(
      onTap: () => openProduct(context, p, tag: widget.tag),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Container(
            key: _pic,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(20)),
            child: Stack(fit: StackFit.expand, children: [
              AnimatedOpacity(
                opacity: _away ? 0 : 1,
                duration: Duration(milliseconds: _away ? 60 : 420),
                curve: Curves.easeOut,
                child: AnimatedScale(
                  scale: _away ? .92 : 1,
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  child: Hero(tag: '${widget.tag}-${p.id}', child: gImage(p.images.first, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                ),
              ),
              if (p.onSale)
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(8)),
                    child: Text('-${p.discount}%', style: _t(10.5, w: FontWeight.w800, c: Colors.white, h: 1.1)),
                  ),
                ),
              if (!p.inStock)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(color: Colors.black54, padding: const EdgeInsets.symmetric(vertical: 5), alignment: Alignment.center, child: Text('Sold out', style: _t(11, c: Colors.white))),
                ),
              Positioned(
                right: 8,
                top: 8,
                child: GestureDetector(
                  onTap: _add,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _added ? _ink : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 2))],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                      child: Icon(_added ? Icons.check_rounded : Icons.add_rounded, key: ValueKey(_added), size: 19, color: _added ? Colors.white : _ink),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 9),
        Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13.5, w: FontWeight.w600)),
        const SizedBox(height: 3),
        Row(children: [
          Text(money(p.price), style: _t(12.5, w: FontWeight.w500, c: _grey)),
          if (p.onSale) ...[
            const SizedBox(width: 6),
            Flexible(child: Text(money(p.compareAt!), maxLines: 1, style: _t(11, w: FontWeight.w400, c: _grey).copyWith(decoration: TextDecoration.lineThrough))),
          ],
        ]),
      ]),
    );
  }
}

/// Row with a small pastel photo, name, fabric and price (video: "Gifts under \$50").
class _GiftRow extends StatelessWidget {
  final Product p;
  final Color color;
  const _GiftRow(this.p, {required this.color});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => openProduct(context, p, tag: 'hg'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Container(
              width: 64,
              height: 64,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
              child: Hero(tag: 'hg-${p.id}', child: gImage(p.images.first, fit: BoxFit.cover, alignment: Alignment.topCenter)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(14.5, w: FontWeight.w600, style: FontStyle.italic)),
                const SizedBox(height: 2),
                Text(p.fabric.isEmpty ? p.shop.name : p.fabric, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12, w: FontWeight.w400, c: _grey)),
                const SizedBox(height: 2),
                Text(money(p.price), style: _t(12.5, w: FontWeight.w600, c: _grey)),
              ]),
            ),
          ]),
        ),
      );
}

/// Large photo card for one product, name bottom-left and price bottom-right.
class _FeatureCard extends StatelessWidget {
  final Product p;
  const _FeatureCard(this.p);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: GestureDetector(
          onTap: () => openProduct(context, p, tag: 'hf'),
          child: Container(
            height: 380,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: _pastel(1), borderRadius: BorderRadius.circular(26)),
            child: Stack(fit: StackFit.expand, children: [
              Hero(tag: 'hf-${p.id}', child: gImage(p.images.first, fit: BoxFit.cover, alignment: Alignment.topCenter)),
              const DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [.55, 1], colors: [Colors.transparent, Color(0xAA000000)])),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(child: Text(p.name, maxLines: 2, style: _t(17, w: FontWeight.w600, c: Colors.white, style: FontStyle.italic))),
                  const SizedBox(width: 12),
                  Text(money(p.price), style: _t(15, w: FontWeight.w600, c: Colors.white)),
                ]),
              ),
            ]),
          ),
        ),
      ).animate().fadeIn(duration: 450.ms);
}

// ---------------------------------------------------------------------------
// Menu: every category as a pastel tile with its picture and item count

int _count(Category c, [String? sub]) => products.where((p) => inCategory(p, c.slug, sub)).length;

/// Category picture, or the first letter on a pastel tile when it has no photo (same as the website).
Widget _catPic(Category c, Color bg, {double letter = 54}) => Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
      child: c.image.isNotEmpty
          ? gImage(c.image, fit: BoxFit.cover, alignment: Alignment.topCenter, width: double.infinity, height: double.infinity)
          : Center(child: Text(c.name.characters.first, style: _t(letter, w: FontWeight.w800, c: GColors.pink.withValues(alpha: .55)))),
    );

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: math.min(categories.length, 10) + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            if (i == math.min(categories.length, 10)) {
              return GestureDetector(
                onTap: () => MainShell.goTab(1),
                child: SizedBox(
                  width: 74,
                  child: Column(children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.pink, width: 1.4)),
                      alignment: Alignment.center,
                      child: Text('${categories.length}', style: _t(22, w: FontWeight.w800, c: GColors.pink)),
                    ),
                    const SizedBox(height: 7),
                    Text('View all', style: _t(12, w: FontWeight.w600, c: GColors.pink)),
                  ]),
                ),
              );
            }
            final c = categories[i];
            return GestureDetector(
              onTap: () => push(context, HollinProducts(category: c)),
              child: SizedBox(
                width: 74,
                child: Column(children: [
                  SizedBox(width: 74, height: 74, child: _catPic(c, _pastel(i), letter: 30)),
                  const SizedBox(height: 7),
                  Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12, w: FontWeight.w600)),
                ]),
              ),
            ).animate().fadeIn(delay: (40 * math.min(i, 6)).ms, duration: 320.ms).moveX(begin: 12, end: 0, curve: Curves.easeOutCubic);
          },
        ),
      );
}

// ---------------------------------------------------------------------------
// Menu: every website category, in the website's order, with its picture and item count

class HollinMenu extends StatefulWidget {
  const HollinMenu({super.key});
  @override
  State<HollinMenu> createState() => _HollinMenuState();
}

class _HollinMenuState extends State<HollinMenu> with _LiveCatalogue {
  @override
  Widget build(BuildContext context) {
    final waiting = _waiting;
    if (waiting != null) return waiting;
    final top = MediaQuery.paddingOf(context).top;
    final list = categories;
    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        color: GColors.pink,
        onRefresh: () => _refresh(this),
        child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()), slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 12, 20, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('Menu', style: _t(30, w: FontWeight.w800, ls: -.8))),
                  Text('${list.length} categories · ${products.length} items', style: _t(12.5, w: FontWeight.w500, c: _grey)),
                ]),
                const SizedBox(height: 14),
                _SearchPill(onTap: () => push(context, const SearchScreen())),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 18, crossAxisSpacing: 14, childAspectRatio: 1.0),
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final c = list[i];
                  final n = _count(c);
                  return GestureDetector(
                    onTap: () => push(context, HollinProducts(category: c)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Hero(tag: 'cat-${c.slug}', child: _catPic(c, _pastel(i)))),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(14.5, w: FontWeight.w700))),
                        Text('$n', style: _t(13, w: FontWeight.w500, c: _grey)),
                      ]),
                    ]),
                  ).animate().fadeIn(delay: (40 * math.min(i, 8)).ms, duration: 360.ms).moveY(begin: 14, end: 0, curve: Curves.easeOutCubic);
                },
                childCount: list.length,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Product list: one category (with sub-category chips, like the website) or any list of products

class HollinProducts extends StatefulWidget {
  final Category? category;
  final String? title;
  final List<Product>? items;
  const HollinProducts({super.key, this.category, this.title, this.items});
  @override
  State<HollinProducts> createState() => _HollinProductsState();
}

class _HollinProductsState extends State<HollinProducts> {
  String? _sub;
  String _sort = 'new';

  List<Product> get _list {
    final c = widget.category;
    final base = c != null ? products.where((p) => inCategory(p, c.slug, _sub)).toList() : [...?widget.items];
    switch (_sort) {
      case 'low':
        base.sort((a, b) => a.price.compareTo(b.price));
      case 'high':
        base.sort((a, b) => b.price.compareTo(a.price));
      default:
        base.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final c = widget.category;
    final list = _list;
    final subs = c?.subs ?? const <SubCategory>[];
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 10, 20, 0),
            child: Row(children: [
              _RoundIcon(Icons.arrow_back_rounded, onTap: () => Navigator.of(context).maybePop()),
              const SizedBox(width: 12),
              if (c != null) SizedBox(width: 42, height: 42, child: Hero(tag: 'cat-${c.slug}', child: _catPic(c, _pastel(categories.indexOf(c)), letter: 18))),
              if (c != null) const SizedBox(width: 10),
              Expanded(child: Text(c?.name ?? widget.title ?? 'Products', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(22, w: FontWeight.w800, ls: -.5))),
              PopupMenuButton<String>(
                initialValue: _sort,
                onSelected: (v) => setState(() => _sort = v),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'new', child: Text('Newest')),
                  PopupMenuItem(value: 'low', child: Text('Price: low to high')),
                  PopupMenuItem(value: 'high', child: Text('Price: high to low')),
                ],
                child: Container(width: 42, height: 42, decoration: const BoxDecoration(color: _soft, shape: BoxShape.circle), child: const Icon(Icons.tune_rounded, size: 20, color: _ink)),
              ),
            ]),
          ),
        ),
        if (subs.isNotEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                children: [
                  _Chip('All', _count(c!), _sub == null, () => setState(() => _sub = null)),
                  for (final x in subs) _Chip(x.name, _count(c, x.slug), _sub == x.slug, () => setState(() => _sub = x.slug)),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Text('${list.length} ${list.length == 1 ? 'item' : 'items'}', style: _t(13, w: FontWeight.w500, c: _grey)),
          ),
        ),
        if (list.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 40, 40, 0),
              child: Column(children: [
                Container(width: 90, height: 90, decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(28)), child: Icon(Icons.checkroom_rounded, size: 40, color: GColors.pink.withValues(alpha: .7))),
                const SizedBox(height: 16),
                Text('No items here yet', style: _t(17, w: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Shops are adding new pieces. Check back soon.', textAlign: TextAlign.center, style: _t(13, w: FontWeight.w400, c: _grey, h: 1.4)),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: () => _sub != null ? setState(() => _sub = null) : Navigator.of(context).maybePop(),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(22)),
                    alignment: Alignment.center,
                    child: Text(_sub != null ? 'Show all in ${c!.name}' : 'Back', style: _t(13.5, w: FontWeight.w700, c: Colors.white)),
                  ),
                ),
              ]),
            ).animate().fadeIn(duration: 300.ms),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 18, crossAxisSpacing: 14, childAspectRatio: .66),
              delegate: SliverChildBuilderDelegate(
                (_, i) => _Tile(list[i], tag: 'hl$_sub$_sort', color: _pastel(i), grid: true)
                    .animate(key: ValueKey('${list[i].id}$_sub$_sort'))
                    .fadeIn(delay: (35 * math.min(i, 8)).ms, duration: 300.ms)
                    .moveY(begin: 10, end: 0, curve: Curves.easeOutCubic),
                childCount: list.length,
              ),
            ),
          ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool on;
  final VoidCallback onTap;
  const _Chip(this.label, this.count, this.on, this.onTap);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? _ink : Colors.white,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: on ? _ink : const Color(0xFFE6E6E6)),
            ),
            child: Text('$label  $count', style: _t(13, w: FontWeight.w600, c: on ? Colors.white : _ink)),
          ),
        ),
      );
}
