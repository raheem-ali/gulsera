// "Zyra" look (DESIGN=zyra): dark pages, burgundy glow on top, category bubbles on a curved arc,
// round product carousel, photo mosaic explore, pink bottom bar. Gulsera colours, Inter font.
import '../pic.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'categories.dart';
import 'explore.dart';
import 'search.dart';
import 'shop.dart';

const zBg = Color(0xFF0B0809);
const _card = Color(0xFF1D1A1B);
const _line = Color(0xFF2E2A2C);

/// Light pink for text and outlines on black (the client pink #D81B60 is too dark to read on black).
const zAccent = Color(0xFFF48FB1);

TextStyle zHead(double size, {Color color = Colors.white, FontWeight w = FontWeight.w800}) =>
    GoogleFonts.inter(fontSize: size, fontWeight: w, color: color, letterSpacing: .2, height: 1.1);

class _RingBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool dot;
  final double size;
  const _RingBtn(this.icon, this.onTap, {this.dot = false, this.size = 48});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .28))),
          child: Container(
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .06), border: Border.all(color: Colors.white.withValues(alpha: .14))),
            child: Stack(alignment: Alignment.center, children: [
              Icon(icon, color: Colors.white, size: size * .42),
              if (dot) Positioned(top: size * .2, right: size * .2, child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: zAccent, shape: BoxShape.circle))),
            ]),
          ),
        ),
      );
}

/// Endless sliding strip: star icon, TEXT, star icon, TEXT ...
class ZMarquee extends StatefulWidget {
  final String text;
  final double height;
  const ZMarquee(this.text, {super.key, this.height = 46});
  @override
  State<ZMarquee> createState() => _ZMarqueeState();
}

class _ZMarqueeState extends State<ZMarquee> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 3; i++) ...[
        const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: Icon(Icons.auto_awesome, color: Colors.white, size: 18)),
        Text(widget.text, style: zHead(15, w: FontWeight.w900)),
      ],
    ]);
    return Container(
      height: widget.height,
      color: GColors.pink,
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerLeft,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) => FractionalTranslation(translation: Offset(-_c.value / 2, 0), child: child),
            child: Row(mainAxisSize: MainAxisSize.min, children: [unit, unit]),
          ),
        ),
      ),
    );
  }
}

int get _maxSale => products.where((p) => p.onSale).fold(0, (m, p) => p.discount > m ? p.discount : m);
String get saleLine => _maxSale > 0 ? 'UP TO $_maxSale% OFF ON SALE PIECES' : 'NEW PIECES EVERY WEEK';

// ---------------------------------------------------------------------------
// Onboarding

class ZyraOnboarding extends StatefulWidget {
  const ZyraOnboarding({super.key});
  @override
  State<ZyraOnboarding> createState() => _ZyraOnboardingState();
}

class _ZyraOnboardingState extends State<ZyraOnboarding> {
  static final _pics = [img('hero-lawn.jpg'), img('camp-festive.jpg'), img('col-modest.jpg')];
  final _pc = PageController();
  Timer? _t;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 3600), (_) {
      if (_pc.hasClients) _pc.animateToPage((_i + 1) % _pics.length, duration: const Duration(milliseconds: 800), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void done() => context.read<Store>().finishOnboarding();
    return Scaffold(
      backgroundColor: zBg,
      body: Stack(fit: StackFit.expand, children: [
        PageView.builder(
          controller: _pc,
          itemCount: _pics.length,
          onPageChanged: (i) => setState(() => _i = i),
          itemBuilder: (_, i) => gImage(_pics[i], fit: BoxFit.cover, alignment: Alignment.topCenter),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [GColors.burgundy.withValues(alpha: .55), Colors.transparent, zBg.withValues(alpha: .75), zBg],
                stops: const [0, .35, .7, 1],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 14, 26, 26),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const GulseraLogo(height: 22),
                const Spacer(),
                GestureDetector(onTap: done, child: const Text('Skip', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600))),
              ]),
              const Spacer(),
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'NEW\nARRIVALS\nTODAY '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: const Icon(Icons.auto_awesome, color: zAccent, size: 44).animate(onPlay: (c) => c.repeat()).rotate(duration: 6.seconds),
                  ),
                ]),
                style: zHead(50, w: FontWeight.w900).copyWith(height: 1.02, letterSpacing: -.5),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: .15, end: 0),
              const SizedBox(height: 12),
              const Text('Kurtis, lawn, formal and modest wear from independent Pakistani boutiques.',
                  style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45)),
              const SizedBox(height: 26),
              Pressable(
                onTap: done,
                child: Row(children: [
                  Text('GET STARTED', style: zHead(16)),
                  const Spacer(),
                  Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white38)),
                    child: Container(
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: GColors.pink),
                      child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Home: tabs, arc of category bubbles, round product carousel

class _ArcClipper extends CustomClipper<Path> {
  final double rise;
  const _ArcClipper(this.rise);
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, rise)
    ..quadraticBezierTo(s.width / 2, -rise, s.width, rise)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();
  @override
  bool shouldReclip(_ArcClipper o) => o.rise != rise;
}

/// Short pink highlight on the arc edge, under the active tab.
class _ArcGlow extends CustomPainter {
  final double rise, from, to;
  const _ArcGlow(this.rise, this.from, this.to);
  @override
  void paint(Canvas c, Size s) {
    final p = Path();
    for (var i = 0; i <= 30; i++) {
      final t = from + (to - from) * i / 30;
      final y = (1 - t) * (1 - t) * rise + 2 * (1 - t) * t * -rise + t * t * rise;
      i == 0 ? p.moveTo(s.width * t, y) : p.lineTo(s.width * t, y);
    }
    c.drawPath(p, Paint()
      ..color = zAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_ArcGlow o) => o.from != from || o.to != to;
}

double _arcY(double t, double rise) => (1 - t) * (1 - t) * rise + 2 * (1 - t) * t * -rise + t * t * rise;

class ZyraHome extends StatefulWidget {
  const ZyraHome({super.key});
  @override
  State<ZyraHome> createState() => _ZyraHomeState();
}

class _ZyraHomeState extends State<ZyraHome> {
  int _tab = 0;
  final _pc = PageController(viewportFraction: .58);
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  List<(String, String?)> get _tabs => [
        for (final n in mainNav)
          if (n.$2 == null ? products.any((p) => p.onSale) : products.any((p) => inCategory(p, n.$2!))) n,
      ];

  List<Product> _items((String, String?) t) {
    final l = t.$2 == null ? products.where((p) => p.onSale).toList() : products.where((p) => inCategory(p, t.$2!)).toList();
    return l.isEmpty ? products : l;
  }

  /// Bubbles on the arc: sub categories of the active tab (or categories with sale pieces on the Sale tab).
  List<(String, String, VoidCallback)> _bubbles((String, String?) t) {
    if (t.$2 == null) {
      return [
        for (final c in categories)
          if (products.any((p) => p.onSale && inCategory(p, c.slug)))
            (c.name, products.firstWhere((p) => p.onSale && inCategory(p, c.slug)).images.first, () => push(context, ExploreScreen(category: c.slug, sale: true))),
      ].take(4).toList();
    }
    final cat = categoryBySlug(t.$2!) ?? allCategories.firstWhere((c) => c.slug == t.$2);
    final out = <(String, String, VoidCallback)>[];
    for (final sub in cat.subs) {
      final ps = products.where((p) => inCategory(p, cat.slug, sub.slug)).toList();
      out.add((sub.name, ps.isNotEmpty ? ps.first.images.first : cat.image, () => push(context, ExploreScreen(category: cat.slug, sub: sub.slug))));
    }
    return out.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final tabs = _tabs;
    final t = tabs[_tab.clamp(0, tabs.length - 1)];
    final items = _items(t);
    final bubbles = _bubbles(t);
    final w = MediaQuery.sizeOf(context).width;
    final cur = items[_page.round().clamp(0, items.length - 1)];
    const rise = 46.0;
    final fresh = products.where((p) => p.newArrival).toList();
    final xs = bubbles.length == 1 ? [.5] : [for (var k = 0; k < bubbles.length; k++) .12 + .76 * k / (bubbles.length - 1)];

    return Scaffold(
      backgroundColor: zBg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GColors.burgundy, Color(0xFF4A0A22), Color(0xFF2A1219)]),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 20, 0),
                  child: Row(children: [
                    const GulseraLogo(height: 28),
                    const Spacer(),
                    _RingBtn(Icons.search_rounded, () => push(context, const SearchScreen())),
                    const SizedBox(width: 10),
                    _RingBtn(Icons.shopping_bag_outlined, () => MainShell.goTab(2), dot: s.bagCount > 0),
                  ]),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    itemCount: tabs.length,
                    itemBuilder: (_, i) => GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _tab = i;
                          _page = 0;
                        });
                        if (_pc.hasClients) _pc.jumpToPage(0);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 24),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: i == _tab ? FontWeight.w800 : FontWeight.w500, color: i == _tab ? zAccent : Colors.white70, letterSpacing: .4),
                          child: Text(tabs[i].$1.toUpperCase()),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Arc with category bubbles
                SizedBox(
                  height: 164,
                  child: Stack(children: [
                    Positioned.fill(top: 20, child: ClipPath(clipper: const _ArcClipper(rise), child: Container(color: const Color(0xFF231C1F)))),
                    Positioned.fill(top: 20, child: CustomPaint(painter: _ArcGlow(rise, .36, .58))),
                    for (var k = 0; k < bubbles.length; k++)
                      Positioned(
                        left: w * xs[k] - 38,
                        top: 20 + _arcY(xs[k], rise) + 12,
                        width: 76,
                        child: Pressable(
                          onTap: bubbles[k].$3,
                          child: Column(children: [
                            Container(
                              width: 62,
                              height: 62,
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: zBg),
                              child: ClipOval(child: gImage(bubbles[k].$2, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                            ),
                            const SizedBox(height: 6),
                            Text(bubbles[k].$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
                          ]),
                        ).animate(key: ValueKey('${t.$1}$k')).fadeIn(delay: (60 * k).ms).scale(begin: const Offset(.7, .7), curve: Curves.easeOutBack),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        // Round carousel on a second, black arc
        SliverToBoxAdapter(
          child: Container(
            color: const Color(0xFF231C1F),
            child: ClipPath(
              clipper: const _ArcClipper(rise),
              child: Container(
                color: zBg,
                padding: const EdgeInsets.only(top: 26),
                child: Column(children: [
                  SizedBox(
                    height: 214,
                    child: PageView.builder(
                      key: ValueKey(t.$1),
                      controller: _pc,
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final d = (i - _page).abs().clamp(0.0, 1.0);
                        final size = 196 - 60 * d;
                        return Pressable(
                          onTap: () => openProduct(context, items[i], tag: 'zh'),
                          child: Align(
                            alignment: Alignment(0, -.4 + .9 * d),
                            child: Container(
                              width: size,
                              height: size,
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: _card),
                              child: Hero(
                                tag: 'zh-${items[i].id}',
                                child: ClipOval(child: gImage(items[i].images.first, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Padding(
                      key: ValueKey(cur.id),
                      padding: const EdgeInsets.fromLTRB(40, 8, 40, 0),
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(money(cur.price), style: zHead(19, color: zAccent)),
                          if (cur.onSale) ...[
                            const SizedBox(width: 8),
                            Text(money(cur.compareAt!), style: const TextStyle(color: Colors.white38, fontSize: 12.5, decoration: TextDecoration.lineThrough, decorationColor: Colors.white38)),
                          ],
                        ]),
                        const SizedBox(height: 6),
                        Text(cur.name.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, style: zHead(14.5)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => openProduct(context, cur, tag: 'zt'),
                          child: Container(
                            padding: const EdgeInsets.only(bottom: 3),
                            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: zAccent, width: 1.2))),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.shopping_bag_outlined, color: zAccent, size: 16),
                              const SizedBox(width: 6),
                              Text('ADD TO BAG', style: zHead(12.5, color: zAccent, w: FontWeight.w700)),
                            ]),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: GestureDetector(onTap: () => push(context, const ExploreScreen(sale: true)), child: ZMarquee(saleLine))),
        const SliverToBoxAdapter(child: _ZCatGrid()),
        SliverToBoxAdapter(child: _ZRow('HOT DEALS', products.where((p) => p.onSale).toList(), tag: 'zd', onAll: () => push(context, const ExploreScreen(sale: true)))),
        SliverToBoxAdapter(child: _ZRow('ALMOST GONE', products.where((p) => p.inStock && p.stock <= 6).toList(), tag: 'zg', onAll: () => push(context, const ExploreScreen()))),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(children: [
              Text('NEW IN', style: zHead(20, w: FontWeight.w900)),
              const Spacer(),
              GestureDetector(
                onTap: () => push(context, const ExploreScreen(newOnly: true)),
                child: Text('SEE ALL', style: zHead(12.5, color: zAccent, w: FontWeight.w700)),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: fresh.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _DarkCard(fresh[i], tag: 'zn'),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('BOUTIQUES', style: zHead(20, w: FontWeight.w900)),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: sellers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final sh = sellers[i];
                return Pressable(
                  onTap: () => push(context, ShopScreen(sh)),
                  child: Container(
                    width: 190,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(22), border: Border.all(color: _line)),
                    child: Row(children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(gradient: GColors.header, shape: BoxShape.circle),
                        child: Text(sh.name[0], style: zHead(20)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(sh.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: zHead(13.5, w: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text('${sh.city} · ${sh.delivery.days}', maxLines: 1, style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('TRENDING NOW', style: zHead(18, w: FontWeight.w900)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 6, crossAxisSpacing: 6, childAspectRatio: .58),
            itemCount: products.length,
            itemBuilder: (_, i) => _DarkCard(products[i], tag: 'zt$i', width: null),
          ),
        ),
      ]),
    );
  }
}

/// 4 x 2 dark category tiles, Noon style.
class _ZCatGrid extends StatelessWidget {
  const _ZCatGrid();
  @override
  Widget build(BuildContext context) {
    final cats = categories.where((c) => products.any((p) => inCategory(p, c.slug))).take(7).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: .82,
        children: [
          for (final c in cats)
            Pressable(
              onTap: () => push(context, ExploreScreen(category: c.slug)),
              child: Container(
                decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(16), border: Border.all(color: _line)),
                padding: const EdgeInsets.all(6),
                child: Column(children: [
                  Expanded(child: ClipOval(child: AspectRatio(aspectRatio: 1, child: gImage(c.image, fit: BoxFit.cover, alignment: Alignment.topCenter)))),
                  const SizedBox(height: 5),
                  Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          Pressable(
            onTap: () => push(context, const CategoriesScreen(canGoBack: true)),
            child: Container(
              decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(16)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.grid_view_rounded, color: Colors.white, size: 26),
                const SizedBox(height: 6),
                Text('ALL ${allCategories.length}', style: zHead(11.5, w: FontWeight.w800)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZRow extends StatelessWidget {
  final String title, tag;
  final List<Product> items;
  final VoidCallback onAll;
  const _ZRow(this.title, this.items, {required this.tag, required this.onAll});
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(children: [
          Text(title, style: zHead(18, w: FontWeight.w900)),
          const Spacer(),
          GestureDetector(onTap: onAll, child: Text('SEE ALL', style: zHead(12, color: zAccent, w: FontWeight.w700))),
        ]),
      ),
      SizedBox(
        height: 214,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) => _DarkCard(items[i], tag: tag),
        ),
      ),
    ]);
  }
}

class _DarkCard extends StatelessWidget {
  final Product p;
  final String tag;
  final double? width;
  const _DarkCard(this.p, {required this.tag, this.width = 140});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => openProduct(context, p, tag: tag),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(24), border: Border.all(color: _line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Stack(children: [
                Positioned.fill(
                  child: Hero(
                    tag: '$tag-${p.id}',
                    child: ClipRRect(borderRadius: BorderRadius.circular(18), child: gImage(p.images.first, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                  ),
                ),
                if (p.onSale)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(10)),
                      child: Text('-${p.discount}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 5),
            Text(p.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: zHead(11)),
            const SizedBox(height: 2),
            Row(children: [
              Expanded(child: Text(money(p.price), maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: zHead(12, color: zAccent))),
              if (!p.inStock)
                const Text('Sold out', style: TextStyle(color: GColors.red, fontSize: 9.5))
              else if (p.stock <= 6)
                Text('${p.stock} left', style: const TextStyle(color: Colors.white54, fontSize: 9.5)),
            ]),
          ]),
        ),
      );
}

// ---------------------------------------------------------------------------
// Explore: photo mosaic

class ZyraExplore extends StatelessWidget {
  const ZyraExplore({super.key});

  Widget _tile(BuildContext context, Product p, double h) => Pressable(
        onTap: () => openProduct(context, p, tag: 'zx'),
        child: Hero(
          tag: 'zx-${p.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: gImage(p.images.first, height: h, width: double.infinity, fit: BoxFit.cover, alignment: Alignment.topCenter),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final list = [...products]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final blocks = <List<Product>>[for (var i = 0; i + 5 <= list.length; i += 5) list.sublist(i, i + 5)];
    final names = [for (final c in categories) c.name];

    Widget block(int b, List<Product> g) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(children: [
            SizedBox(
              height: 236,
              child: Row(children: [
                Expanded(child: _tile(context, g[0], 236)),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: Column(children: [
                    Row(children: [
                      Expanded(child: _tile(context, g[1], 150)),
                      const SizedBox(width: 6),
                      Expanded(child: _tile(context, g[2], 150)),
                    ]),
                    Expanded(
                      child: Center(
                        child: Text(
                          b == 0 ? 'GULSERA' : names[b % names.length].toUpperCase(),
                          textAlign: TextAlign.center,
                          style: zHead(b == 0 ? 32 : 22, color: zAccent, w: FontWeight.w900),
                        ),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 200,
              child: Row(
                children: b.isEven
                    ? [Expanded(flex: 2, child: _tile(context, g[3], 200)), const SizedBox(width: 6), Expanded(child: _tile(context, g[4], 200))]
                    : [Expanded(child: _tile(context, g[3], 200)), const SizedBox(width: 6), Expanded(flex: 2, child: _tile(context, g[4], 200))],
              ),
            ),
          ]),
        ).reveal(b % 3);

    return Scaffold(
      backgroundColor: zBg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Row(children: [
                Text('EXPLORE', style: zHead(26, w: FontWeight.w900)),
                const Spacer(),
                _RingBtn(Icons.grid_view_rounded, () => push(context, const CategoriesScreen(canGoBack: true))),
                const SizedBox(width: 10),
                _RingBtn(Icons.search_rounded, () => push(context, const SearchScreen())),
              ]),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
              children: [
                for (final c in categories)
                  if (products.any((p) => inCategory(p, c.slug)))
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pressable(
                        onTap: () => push(context, ExploreScreen(category: c.slug)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)),
                          child: Text(c.name, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        for (var b = 0; b < blocks.length; b++) ...[
          SliverToBoxAdapter(child: block(b, blocks[b])),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: b.isEven ? GestureDetector(onTap: () => push(context, const ExploreScreen(sale: true)), child: ZMarquee(saleLine, height: 38)) : const SizedBox(),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Product

class ZyraProduct extends StatefulWidget {
  final Product p;
  final String heroTag;
  const ZyraProduct(this.p, {super.key, required this.heroTag});
  @override
  State<ZyraProduct> createState() => _ZyraProductState();
}

class _ZyraProductState extends State<ZyraProduct> {
  Product get p => widget.p;
  int _img = 0;
  late String _color = p.colors.isEmpty ? '' : p.colors.first.name;
  String? _size;
  bool _more = false;

  @override
  void initState() {
    super.initState();
    if (p.sizes.length == 1) _size = p.sizes.first;
  }

  void _add() {
    if (_size == null) {
      toast(context, 'Please pick a size', error: true);
      return;
    }
    context.read<Store>().addToBag(p, _size!, _color);
    toast(context, 'Added to bag');
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 8), child: Text(t, style: const TextStyle(color: Colors.white54, fontSize: 12.5, letterSpacing: 1)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final shop = p.shop;
    final q = shop.delivery.quote(s.city, p.price);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final w = MediaQuery.sizeOf(context).width;
    final circle = (w * .58).clamp(200.0, 260.0);

    return Scaffold(
      backgroundColor: zBg,
      body: Stack(children: [
        Container(
          height: 260,
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GColors.burgundy, Color(0xFF3A0C1E)])),
        ),
        SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: Row(children: [
                _RingBtn(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                Expanded(child: Center(child: Text('PRODUCT', style: zHead(16, w: FontWeight.w600).copyWith(letterSpacing: 1.2)))),
                _RingBtn(Icons.shopping_bag_outlined, () => MainShell.goTab(2), dot: s.bagCount > 0),
              ]),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(color: Colors.black, borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
                child: ListView(physics: const BouncingScrollPhysics(), padding: EdgeInsets.fromLTRB(20, 18, 20, 96 + bottom), children: [
                  SizedBox(
                    height: circle + 10,
                    child: Stack(children: [
                      Center(
                        child: Container(
                          width: circle,
                          height: circle,
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: _card),
                          child: ClipOval(
                            child: PageView.builder(
                              itemCount: p.images.length,
                              onPageChanged: (i) => setState(() => _img = i),
                              itemBuilder: (_, i) {
                                final im = gImage(p.images[i], fit: BoxFit.cover, alignment: Alignment.topCenter);
                                return i == 0 ? Hero(tag: widget.heroTag, child: im) : im;
                              },
                            ),
                          ),
                        ),
                      ),
                      Positioned(top: 0, right: 0, child: _ZHeart(p)),
                      if (p.images.length > 1)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            for (var i = 0; i < p.images.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: i == _img ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(color: i == _img ? zAccent : Colors.white30, borderRadius: BorderRadius.circular(3)),
                              ),
                          ]),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  Text(p.name.toUpperCase(), textAlign: TextAlign.center, style: zHead(19)),
                  const SizedBox(height: 10),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(money(p.price), style: zHead(22, color: zAccent)),
                    if (p.onSale) ...[
                      const SizedBox(width: 10),
                      Text(money(p.compareAt!), style: const TextStyle(color: Colors.white38, fontSize: 13, decoration: TextDecoration.lineThrough, decorationColor: Colors.white38)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(8)),
                        child: Text('-${p.discount}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    p.inStock ? (p.stock <= 6 ? 'Only ${p.stock} left · ${p.fabric}' : 'In stock · ${p.fabric}') : 'Sold out',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.inStock ? Colors.white54 : GColors.red, fontSize: 12.5),
                  ),
                  _label('SELECT SIZE'),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    for (final z in p.sizes)
                      Pressable(
                        onTap: () => setState(() => _size = z),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: _size == z ? GColors.pink : const Color(0xFFDCD7D9)),
                          child: Text(z, style: zHead(15, color: _size == z ? Colors.white : Colors.black, w: FontWeight.w700)),
                        ),
                      ),
                    if (p.sizes.length < 5) ...[for (var k = p.sizes.length; k < 5; k++) const SizedBox(width: 56)],
                  ]),
                  if (p.colors.isNotEmpty) ...[
                    _label('COLOUR · ${_color.toUpperCase()}'),
                    Row(children: [
                      for (final c in p.colors)
                        GestureDetector(
                          onTap: () => setState(() => _color = c.name),
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _color == c.name ? zAccent : Colors.transparent, width: 2)),
                            child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Color(c.hex), shape: BoxShape.circle)),
                          ),
                        ),
                    ]),
                  ],
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () => setState(() => _more = !_more),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: _more || p.description.length < 100 ? p.description : '${p.description.substring(0, 100)}... '),
                        if (p.description.length >= 100) TextSpan(text: _more ? '  Show less' : 'Read more', style: const TextStyle(color: zAccent, fontWeight: FontWeight.w700)),
                      ]),
                      style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Pressable(
                    onTap: () => push(context, ShopScreen(shop)),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(20), border: Border.all(color: _line)),
                      child: Row(children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(gradient: GColors.header, shape: BoxShape.circle),
                          child: Text(shop.name[0], style: zHead(18)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(shop.name, style: zHead(14.5, w: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(
                              q == null ? 'No delivery to ${s.city}' : (q.free ? 'Free delivery to ${s.city}' : '${money(q.fee)} delivery to ${s.city}') + ' · ${shop.delivery.days}',
                              style: TextStyle(color: q == null ? GColors.red : Colors.white54, fontSize: 12),
                            ),
                          ]),
                        ),
                        Text('VISIT', style: zHead(12.5, color: zAccent, w: FontWeight.w700)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: GestureDetector(
                      onTap: () => pickCity(context),
                      child: Text('Cash on delivery · 7-day returns · Change city', style: TextStyle(color: Colors.white.withValues(alpha: .45), fontSize: 12)),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Pressable(
            onTap: p.inStock ? _add : null,
            scale: .99,
            child: Container(
              height: 72 + bottom,
              padding: EdgeInsets.only(bottom: bottom),
              decoration: BoxDecoration(color: p.inStock ? GColors.pink : const Color(0xFF555055), borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                const SizedBox(width: 10),
                Text(p.inStock ? 'ADD TO BAG' : 'SOLD OUT', style: zHead(16, w: FontWeight.w800).copyWith(letterSpacing: 1)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _ZHeart extends StatelessWidget {
  final Product p;
  const _ZHeart(this.p);
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final on = s.isWished(p);
    return _RingBtn(on ? Icons.favorite_rounded : Icons.favorite_border_rounded, () {
      s.toggleWish(p);
      toast(context, on ? 'Removed from wishlist' : 'Saved to wishlist');
    }, size: 50);
  }
}

// ---------------------------------------------------------------------------
// Footer

class ZyraNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const ZyraNav({super.key, required this.index, required this.onTap});

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.explore_outlined, 'Explore'),
    (Icons.shopping_bag_outlined, 'Bag'),
    (Icons.person_outline_rounded, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final bag = context.watch<Store>().bagCount;
    return Container(
      color: zBg,
      padding: EdgeInsets.fromLTRB(14, 8, 14, bottom > 0 ? bottom : 12),
      child: Container(
        height: 70,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: const Color(0xFF221D1F), borderRadius: BorderRadius.circular(36), border: Border.all(color: _line)),
        child: LayoutBuilder(builder: (_, c) {
          final active = c.maxWidth * .36;
          final other = (c.maxWidth - active) / 3;
          return Row(children: [
            for (var i = 0; i < 4; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  width: i == index ? active : other,
                  height: double.infinity,
                  decoration: BoxDecoration(color: i == index ? Colors.black : Colors.transparent, borderRadius: BorderRadius.circular(30)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Icon(_items[i].$1, color: i == index ? zAccent : Colors.white, size: 23),
                      if (i == 2 && bag > 0)
                        Positioned(
                          right: -8,
                          top: -6,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 17),
                            height: 17,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(9)),
                            child: Text('$bag', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800)),
                          ),
                        ),
                    ]),
                    if (i == index)
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(_items[i].$2, maxLines: 1, overflow: TextOverflow.clip, style: zHead(14.5, color: zAccent, w: FontWeight.w700)),
                        ),
                      ),
                  ]),
                ),
              ),
          ]);
        }),
      ),
    );
  }
}
