// "Arobix" look (DESIGN=arobix): light pages, heavy uppercase headings, pill buttons,
// staggered photo grid, boutique avatar row. Gulsera colours: burgundy brand, pink actions.
import '../pic.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';
import 'home.dart' show websiteUrl;
import 'orders.dart';
import 'search.dart';
import 'seller.dart';
import 'shop.dart';
import 'wishlist.dart';

const _soft = Color(0xFFF6F3F4);
const _darkBar = SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light);

TextStyle heavy(double size, {Color color = GColors.ink}) =>
    GoogleFonts.inter(fontSize: size, fontWeight: FontWeight.w900, color: color, height: 1.02, letterSpacing: -.6);

String _initials(String s) {
  final w = s.split(' ').where((x) => x.isNotEmpty).toList();
  return w.length > 1 ? '${w[0][0]}${w[1][0]}' : s.substring(0, s.length < 2 ? s.length : 2).toUpperCase();
}

int _shopCount(Seller s) => products.where((p) => p.seller == s.slug).length;

/// Round icon button: white with soft shadow, or glass on photos.
class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool glass;
  final int badge;
  const _RoundBtn(this.icon, this.onTap, {this.glass = false, this.badge = 0});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: glass ? Colors.white.withValues(alpha: .22) : Colors.white,
              shape: BoxShape.circle,
              border: glass ? Border.all(color: Colors.white.withValues(alpha: .35)) : null,
              boxShadow: glass ? null : GColors.softShadow(.08),
            ),
            child: Icon(icon, size: 21, color: glass ? Colors.white : GColors.ink),
          ),
          if (badge > 0)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: GColors.pink, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w800)),
              ),
            ),
        ]),
      );
}

/// Pill button. Filled = pink, outline = white with black border (client rule for secondary buttons).
class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool outline;
  final IconData? icon;
  const PillButton(this.text, {super.key, this.onTap, this.outline = false, this.icon});
  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    final fg = outline ? GColors.ink : Colors.white;
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: outline ? Colors.white : (off ? const Color(0xFFD6CDD0) : GColors.pink),
          borderRadius: BorderRadius.circular(30),
          border: outline ? Border.all(color: GColors.ink, width: 1.4) : null,
          boxShadow: outline || off ? null : [BoxShadow(color: GColors.pink.withValues(alpha: .3), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 19, color: fg), const SizedBox(width: 8)],
          Text(text.toUpperCase(), style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w900, letterSpacing: .8, color: fg)),
        ]),
      ),
    );
  }
}

Widget _verified([double size = 14]) => Icon(Icons.verified_rounded, size: size, color: GColors.green);

// ---------------------------------------------------------------------------
// Onboarding

class ArobixOnboarding extends StatefulWidget {
  const ArobixOnboarding({super.key});
  @override
  State<ArobixOnboarding> createState() => _ArobixOnboardingState();
}

class _ArobixOnboardingState extends State<ArobixOnboarding> {
  static final _pics = [img('hero-lawn.jpg'), img('camp-festive.jpg'), img('col-modest.jpg')];
  final _pc = PageController();
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 3800), (_) {
      if (!_pc.hasClients) return;
      _pc.animateToPage((_i + 1) % _pics.length, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  Widget _tag(String t, double angle) => Transform.rotate(
        angle: angle,
        child: Text(t, style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: .6)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GColors.burgundy,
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
                  colors: [GColors.burgundy, GColors.burgundy.withValues(alpha: .85), GColors.burgundy.withValues(alpha: 0), GColors.burgundy.withValues(alpha: .7)],
                  stops: const [0, .32, .62, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const GulseraLogo(height: 22),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.read<Store>().finishOnboarding(),
                    child: const Text('Skip', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 26),
                Text('DISCOVER THE\nBEST BOUTIQUES\nNEAR YOU', style: heavy(40, color: Colors.white)).animate().fadeIn(duration: 500.ms).slideY(begin: .2, end: 0),
                const SizedBox(height: 14),
                const Text('A smarter marketplace for Pakistan’s independent boutiques: trusted, cash on delivery, made for your style.',
                        style: TextStyle(color: Colors.white, fontSize: 14.5, height: 1.45))
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 500.ms),
                const SizedBox(height: 18),
                Row(children: [
                  for (var k = 0; k < _pics.length; k++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      width: k == _i ? 24 : 8,
                      height: 6,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: k == _i ? 1 : .5), borderRadius: BorderRadius.circular(3)),
                    ),
                ]),
                Expanded(
                  child: Stack(children: [
                    Positioned(left: 0, top: 120, child: _tag('FIND FASHION', -.5)),
                    Positioned(right: 0, top: 70, child: _tag('TRENDING', -.15)),
                    Positioned(right: 6, bottom: 40, child: _tag('LET’S EXPLORE', .9)),
                  ]),
                ),
                PillButton('Get started', onTap: () => context.read<Store>().finishOnboarding()).animate().fadeIn(delay: 300.ms).slideY(begin: .4, end: 0),
              ]),
            ),
          ),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Home

class ArobixHome extends StatefulWidget {
  const ArobixHome({super.key});
  @override
  State<ArobixHome> createState() => _ArobixHomeState();
}

class _ArobixHomeState extends State<ArobixHome> {
  String _chip = 'all';

  static List<(String, String)> get _chips => [
        ('all', 'All'),
        ('new', 'New in'),
        ('sale', 'Sale'),
        for (final n in mainNav)
          if (n.$2 != null && products.any((p) => inCategory(p, n.$2!))) (n.$2!, n.$1),
      ];

  List<Product> get _items => switch (_chip) {
        'all' => products,
        'new' => products.where((p) => p.newArrival).toList(),
        'sale' => products.where((p) => p.onSale).toList(),
        _ => products.where((p) => inCategory(p, _chip)).toList(),
      };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final name = s.savedAddress?.name.trim().split(' ').first ?? '';
    final items = _items;
    final left = [for (var i = 0; i < items.length; i += 2) i];
    final right = [for (var i = 1; i < items.length; i += 2) i];
    const hs = [196.0, 160.0, 178.0, 212.0, 168.0];

    Widget col(List<int> idx, int shift) => Column(children: [
          for (var k = 0; k < idx.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MasonryCard(items[idx[k]], height: hs[(k + shift) % hs.length]).reveal(k % 6),
            ),
        ]);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _darkBar,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(children: [
          Container(
            height: 320,
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GColors.blush, Colors.white])),
          ),
          CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(name.isEmpty ? 'HEY THERE!' : 'HEY ${name.toUpperCase()}!', style: heavy(26), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 5),
                        const Text('Explore the best pieces here..', style: TextStyle(color: GColors.muted, fontSize: 13.5)),
                      ]),
                    ),
                    _RoundBtn(Icons.shopping_bag_outlined, () => MainShell.goTab(2), badge: s.bagCount),
                    const SizedBox(width: 10),
                    Pressable(
                      onTap: () => MainShell.goTab(3),
                      child: Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(gradient: GColors.pinkGradient, shape: BoxShape.circle),
                        child: name.isEmpty ? const Icon(Icons.person_rounded, color: Colors.white) : Text(name[0].toUpperCase(), style: heavy(18, color: Colors.white)),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            // Boutique avatars
            SliverToBoxAdapter(
              child: SizedBox(
                height: 96,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 0),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 14, top: 10),
                      child: GestureDetector(
                        onTap: () => push(context, const ArobixShopsScreen()),
                        child: const Text('Explore our\nboutiques', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, height: 1.2)),
                      ),
                    ),
                    _Avatar(
                      label: 'You',
                      onTap: () => push(context, const SellerHubScreen()),
                      child: const Icon(Icons.add_rounded, color: GColors.burgundy, size: 26),
                      plain: true,
                    ),
                    for (final sh in sellers)
                      _Avatar(
                        label: sh.name.split(' ').first,
                        verified: true,
                        onTap: () => push(context, ShopScreen(sh)),
                        child: Text(_initials(sh.name), style: heavy(17, color: Colors.white)),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Pressable(
                  onTap: () => push(context, const SearchScreen()),
                  scale: .99,
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.05)),
                    child: Row(children: [
                      const Icon(Icons.search_rounded, color: GColors.ink, size: 21),
                      const SizedBox(width: 10),
                      const Expanded(child: Text('Search pieces, boutiques or fabrics', style: TextStyle(color: GColors.muted, fontSize: 13.5))),
                      GestureDetector(onTap: () => push(context, const ExploreScreen()), child: const Icon(Icons.tune_rounded, color: GColors.ink, size: 21)),
                    ]),
                  ),
                ),
              ),
            ),
            // Noon-style dense blocks: categories, sale banner, deal rows
            const SliverToBoxAdapter(child: _CatRail()),
            const SliverToBoxAdapter(child: _DealBanner()),
            SliverToBoxAdapter(child: _MiniRow('Hot deals', products.where((p) => p.onSale).toList(), tag: 'ad', onAll: () => push(context, const ExploreScreen(sale: true)))),
            SliverToBoxAdapter(child: _MiniRow('Almost gone', products.where((p) => p.inStock && p.stock <= 6).toList(), tag: 'ag', onAll: () => push(context, const ExploreScreen()))),
            SliverToBoxAdapter(child: _MiniRow('New in', products.where((p) => p.newArrival).toList(), tag: 'an', onAll: () => push(context, const ExploreScreen(newOnly: true)))),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(children: [
                  const Expanded(child: Text('Discover near you', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -.3))),
                  GestureDetector(
                    onTap: () => push(context, const ExploreScreen()),
                    child: const Row(children: [
                      Text('See all', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                    ]),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final c in _chips)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Pressable(
                          onTap: () => setState(() => _chip = c.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: _chip == c.$1 ? GColors.ink : _soft, borderRadius: BorderRadius.circular(20)),
                            child: Text(c.$2, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _chip == c.$1 ? Colors.white : GColors.ink)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: items.isEmpty
                      ? const Padding(padding: EdgeInsets.all(40), child: Text('No pieces here yet', style: TextStyle(color: GColors.muted)))
                      : Row(key: ValueKey(_chip), crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: col(left, 0)),
                          const SizedBox(width: 10),
                          Expanded(child: col(right, 1)),
                        ]),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback onTap;
  final bool verified, plain;
  const _Avatar({required this.label, required this.child, required this.onTap, this.verified = false, this.plain = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Pressable(
          onTap: onTap,
          child: Column(children: [
            Container(
              width: 60,
              height: 60,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: plain ? null : const SweepGradient(colors: [GColors.pink, GColors.burgundy, Color(0xFFF8BBD0), GColors.pink]),
                border: plain ? Border.all(color: GColors.border, width: 1.5) : null,
              ),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: plain ? GColors.blush : GColors.burgundy, shape: BoxShape.circle),
                  child: child,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
              if (verified) ...[const SizedBox(width: 3), _verified(12)],
            ]),
          ]),
        ),
      );
}

class _MasonryCard extends StatelessWidget {
  final Product p;
  final double height;
  const _MasonryCard(this.p, {required this.height});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => openProduct(context, p, tag: 'ar'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(clipBehavior: Clip.none, children: [
            Hero(
              tag: 'ar-${p.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: gImage(p.images.first, height: height, width: double.infinity, fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            ),
            Positioned(top: 8, right: 8, child: HeartButton(p, size: 32)),
            if (p.onSale)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(12)),
                  child: Text('-${p.discount}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                ),
              ),
            Positioned(
              right: 8,
              bottom: -13,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white, width: 2.5)),
                child: Text(money(p.price), style: const TextStyle(color: GColors.pink, fontSize: 11.5, fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
          const SizedBox(height: 15),
          Row(children: [
            Flexible(child: Text(p.shop.city, maxLines: 1, style: const TextStyle(color: GColors.muted, fontSize: 11.5))),
            const SizedBox(width: 4),
            _verified(12),
            const Spacer(),
            if (p.stock <= 6 && p.inStock) Text('${p.stock} left', style: const TextStyle(color: GColors.pink, fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 2),
          Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      );
}

class _CatRail extends StatelessWidget {
  const _CatRail();
  @override
  Widget build(BuildContext context) {
    final cats = categories;
    final tiles = <(String, String?, VoidCallback)>[
      ('Sale', null, () => push(context, const ExploreScreen(sale: true))),
      for (final c in cats) (c.name, c.image, () => push(context, ExploreScreen(category: c.slug))),
    ];
    return SizedBox(
      height: 184,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisExtent: 74, crossAxisSpacing: 4, mainAxisSpacing: 2),
        itemCount: tiles.length,
        itemBuilder: (_, i) => Pressable(
          onTap: tiles[i].$3,
          child: Column(children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(shape: BoxShape.circle, color: i == 0 ? GColors.pink : GColors.blush, border: Border.all(color: GColors.border)),
              child: tiles[i].$2 == null
                  ? const Icon(Icons.local_offer_rounded, color: Colors.white, size: 24)
                  : ClipOval(child: gImage(tiles[i].$2!, fit: BoxFit.cover, alignment: Alignment.topCenter)),
            ),
            const SizedBox(height: 4),
            Text(tiles[i].$1, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: i == 0 ? GColors.pink : GColors.ink)),
          ]),
        ),
      ),
    );
  }
}

class _DealBanner extends StatelessWidget {
  const _DealBanner();
  @override
  Widget build(BuildContext context) {
    final sale = products.where((p) => p.onSale).toList();
    if (sale.isEmpty) return const SizedBox();
    final top = sale.fold(0, (m, p) => p.discount > m ? p.discount : m);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Pressable(
        onTap: () => push(context, const ExploreScreen(sale: true)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [GColors.burgundy, GColors.pink]), borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.bolt_rounded, color: GColors.pink, size: 24),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 700.ms),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('SALE IS LIVE · UP TO $top% OFF', style: heavy(14.5, color: Colors.white).copyWith(letterSpacing: 0)),
                const SizedBox(height: 2),
                Text('${sale.length} pieces on sale from ${sellers.length} boutiques', style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: const Text('SHOP', style: TextStyle(color: GColors.pink, fontWeight: FontWeight.w900, fontSize: 12)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _MiniRow extends StatelessWidget {
  final String title, tag;
  final List<Product> items;
  final VoidCallback onAll;
  const _MiniRow(this.title, this.items, {required this.tag, required this.onAll});
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Row(children: [
          Text(title.toUpperCase(), style: heavy(16).copyWith(letterSpacing: 0)),
          const Spacer(),
          GestureDetector(onTap: onAll, child: const Text('See all', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: GColors.pink))),
        ]),
      ),
      SizedBox(
        height: 206,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final p = items[i];
            return Pressable(
              onTap: () => openProduct(context, p, tag: tag),
              child: SizedBox(
                width: 122,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Stack(children: [
                    Hero(
                      tag: '$tag-${p.id}',
                      child: ClipRRect(borderRadius: BorderRadius.circular(14), child: gImage(p.images.first, height: 136, width: 122, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                    ),
                    if (p.onSale)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(8)),
                          child: Text('-${p.discount}%', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    Positioned(right: 5, top: 5, child: HeartButton(p, size: 26)),
                  ]),
                  const SizedBox(height: 5),
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  Row(children: [
                    Text(money(p.price), style: const TextStyle(color: GColors.pink, fontSize: 12.5, fontWeight: FontWeight.w800)),

                  ]),
                  Text(!p.inStock ? 'Sold out' : p.stock <= 6 ? 'Only ${p.stock} left' : p.shop.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, color: !p.inStock ? GColors.red : p.stock <= 6 ? GColors.pink : GColors.muted, fontWeight: p.stock <= 6 ? FontWeight.w700 : FontWeight.w400)),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Product

class ArobixProduct extends StatefulWidget {
  final Product p;
  final String heroTag;
  const ArobixProduct(this.p, {super.key, required this.heroTag});
  @override
  State<ArobixProduct> createState() => _ArobixProductState();
}

class _ArobixProductState extends State<ArobixProduct> {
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

  void _add({bool buyNow = false}) {
    if (_size == null) {
      toast(context, 'Please pick a size', error: true);
      return;
    }
    context.read<Store>().addToBag(p, _size!, _color);
    if (buyNow) {
      MainShell.goTab(2);
    } else {
      toast(context, 'Added to bag');
    }
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 8), child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final shop = p.shop;
    final q = shop.delivery.quote(s.city, p.price);
    final w = MediaQuery.sizeOf(context).width;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
          SliverToBoxAdapter(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
              child: SizedBox(
                height: w * .95,
                child: Stack(fit: StackFit.expand, children: [
                  PageView.builder(
                    itemCount: p.images.length,
                    onPageChanged: (i) => setState(() => _img = i),
                    itemBuilder: (_, i) {
                      final im = gImage(p.images[i], fit: BoxFit.cover, alignment: Alignment.topCenter);
                      return i == 0 ? Hero(tag: widget.heroTag, child: im) : im;
                    },
                  ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [GColors.burgundy.withValues(alpha: .55), Colors.transparent, Colors.transparent, Colors.black.withValues(alpha: .25)],
                          stops: const [0, .3, .75, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: top + 8,
                    left: 16,
                    right: 16,
                    child: Row(children: [
                      _RoundBtn(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context), glass: true),
                      Expanded(child: Center(child: Text('PRODUCT DETAILS', style: heavy(16, color: Colors.white).copyWith(letterSpacing: .4)))),
                      _RoundBtn(Icons.shopping_bag_outlined, () => MainShell.goTab(2), glass: true, badge: s.bagCount),
                    ]),
                  ),
                  if (p.images.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        for (var i = 0; i < p.images.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _img ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: i == _img ? 1 : .55), borderRadius: BorderRadius.circular(4)),
                          ),
                      ]),
                    ),
                ]),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 110 + bottom),
            sliver: SliverList.list(children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${subName(p.sub) ?? ''} · ${shop.city}', style: const TextStyle(color: GColors.muted, fontSize: 12.5)),
                    const SizedBox(height: 4),
                    Text(p.name.toUpperCase(), style: heavy(23)),
                  ]),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(money(p.price), style: heavy(18, color: GColors.pink).copyWith(letterSpacing: 0)),
                  if (p.onSale) Text(money(p.compareAt!), style: const TextStyle(color: GColors.muted, fontSize: 12, decoration: TextDecoration.lineThrough)),
                ]),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Icon(p.inStock ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 16, color: p.inStock ? GColors.green : GColors.red),
                const SizedBox(width: 5),
                Text(p.inStock ? (p.stock <= 6 ? 'Only ${p.stock} left' : 'In stock') : 'Sold out',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.inStock ? GColors.green : GColors.red)),
                Container(margin: const EdgeInsets.symmetric(horizontal: 10), width: 1, height: 14, color: GColors.border),
                Expanded(child: Text(p.fabric, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: GColors.body))),
                HeartButton(p, size: 40),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: GColors.ink, shape: BoxShape.circle),
                    child: Text(_initials(shop.name), style: heavy(15, color: Colors.white)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [Flexible(child: Text(shop.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))), const SizedBox(width: 4), _verified(15)]),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 13, color: GColors.muted),
                        Text(' ${shop.city} · ${shop.delivery.days}', style: const TextStyle(color: GColors.muted, fontSize: 12)),
                      ]),
                    ]),
                  ),
                  Pressable(
                    onTap: () => push(context, ShopScreen(shop)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(20)),
                      child: const Text('Visit store', style: TextStyle(color: GColors.pink, fontWeight: FontWeight.w800, fontSize: 12.5)),
                    ),
                  ),
                ]),
              ),
              _label('Product description'),
              GestureDetector(
                onTap: () => setState(() => _more = !_more),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: _more || p.description.length < 90 ? p.description : '${p.description.substring(0, 90)}... '),
                    if (p.description.length >= 90) TextSpan(text: _more ? '  Show less' : 'Read more', style: const TextStyle(color: GColors.ink, fontWeight: FontWeight.w800)),
                  ]),
                  style: const TextStyle(color: GColors.body, fontSize: 14, height: 1.5),
                ),
              ),
              if (p.colors.length > 1 || p.colors.isNotEmpty) ...[
                _label('Colour · $_color'),
                Row(children: [
                  for (final c in p.colors)
                    GestureDetector(
                      onTap: () => setState(() => _color = c.name),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _color == c.name ? GColors.ink : Colors.transparent, width: 2)),
                        child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Color(c.hex), shape: BoxShape.circle, border: Border.all(color: GColors.border))),
                      ),
                    ),
                ]),
              ],
              _label('Size'),
              Row(children: [
                for (final z in p.sizes)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pressable(
                        onTap: () => setState(() => _size = z),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: _size == z ? GColors.ink : _soft, borderRadius: BorderRadius.circular(22)),
                          child: Text(z, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: _size == z ? Colors.white : GColors.ink)),
                        ),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 18),
              Pressable(
                onTap: () => pickCity(context),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: GColors.border)),
                  child: Row(children: [
                    const Icon(Icons.local_shipping_outlined, color: GColors.burgundy),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        q == null
                            ? '${shop.name} does not deliver to ${s.city}'
                            : q.free
                                ? 'Free delivery to ${s.city} · ${shop.delivery.days}'
                                : 'Delivery to ${s.city}: ${money(q.fee)} · ${shop.delivery.days}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: q == null ? GColors.red : GColors.ink),
                      ),
                    ),
                    const Text('Change', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
                  ]),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Cash on delivery · 7-day returns', style: TextStyle(color: GColors.muted, fontSize: 12.5)),
            ]),
          ),
        ]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + bottom),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 20, offset: const Offset(0, -6))]),
            child: p.inStock
                ? Row(children: [
                    Expanded(child: PillButton('Add to bag', outline: true, onTap: _add)),
                    const SizedBox(width: 12),
                    Expanded(child: PillButton('Buy it now', onTap: () => _add(buyNow: true))),
                  ])
                : const PillButton('Sold out'),
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Boutiques list

class ArobixShopsScreen extends StatefulWidget {
  const ArobixShopsScreen({super.key});
  @override
  State<ArobixShopsScreen> createState() => _ArobixShopsScreenState();
}

class _ArobixShopsScreenState extends State<ArobixShopsScreen> {
  int _f = 0;
  @override
  Widget build(BuildContext context) {
    final city = context.watch<Store>().city;
    final list = sellers.where((sh) {
      final q = sh.delivery.quote(city, 0);
      return switch (_f) { 1 => q != null, 2 => sh.city == city, 3 => sh.delivery.freeFrom != null || q?.fee == 0, _ => true };
    }).toList();
    final filters = ['All', 'Ships to $city', 'In $city', 'Free delivery'];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _darkBar,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(children: [
                _RoundBtn(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                Expanded(child: Center(child: Text('BOUTIQUES', style: heavy(18)))),
                const SizedBox(width: 46),
              ]),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  for (var i = 0; i < filters.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pressable(
                        onTap: () => setState(() => _f = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: _f == i ? GColors.ink : _soft, borderRadius: BorderRadius.circular(20)),
                          child: Text(filters[i], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _f == i ? Colors.white : GColors.ink)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No boutiques match', style: TextStyle(color: GColors.muted)))
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final sh = list[i];
                        final q = sh.delivery.quote(city, 0);
                        return Pressable(
                          onTap: () => push(context, ShopScreen(sh)),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.04)),
                            child: Row(children: [
                              Container(
                                width: 66,
                                height: 66,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(gradient: GColors.header, borderRadius: BorderRadius.circular(16)),
                                child: Text(_initials(sh.name), style: heavy(20, color: Colors.white)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [Flexible(child: Text(sh.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))), const SizedBox(width: 4), _verified()]),
                                  const SizedBox(height: 3),
                                  Text('@${sh.slug} · ${sh.city}', style: const TextStyle(color: GColors.muted, fontSize: 12)),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${_shopCount(sh)} pieces · ${q == null ? 'No delivery to $city' : q.fee == 0 ? 'Free delivery' : '${money(q.fee)} delivery'}',
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: q == null ? GColors.red : GColors.body),
                                  ),
                                ]),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(20)),
                                child: const Text('Visit', style: TextStyle(color: GColors.pink, fontWeight: FontWeight.w800, fontSize: 12.5)),
                              ),
                            ]),
                          ),
                        ).reveal(i);
                      },
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Account

class ArobixAccount extends StatelessWidget {
  const ArobixAccount({super.key});

  void _web(String path) => launchUrl(Uri.parse('$websiteUrl$path'), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final a = s.savedAddress;
    final name = a?.name.trim() ?? '';
    final top = MediaQuery.paddingOf(context).top;

    Widget stat(IconData icon, Color c, String label, String value, VoidCallback? onTap) => Expanded(
          child: Pressable(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                Container(width: 42, height: 42, decoration: BoxDecoration(color: c, shape: BoxShape.circle), child: Icon(icon, color: Colors.white, size: 21)),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(color: GColors.muted, fontSize: 12.5)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ]),
            ),
          ),
        );

    Widget tile(IconData icon, String title, VoidCallback onTap, {String? trailing}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Pressable(
            onTap: onTap,
            scale: .985,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
              decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 20, color: GColors.ink)),
                const SizedBox(width: 14),
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5))),
                if (trailing != null) Text(trailing, style: const TextStyle(color: GColors.muted, fontSize: 12.5)),
                const Icon(Icons.chevron_right_rounded, color: GColors.muted),
              ]),
            ),
          ),
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _darkBar,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: ListView(physics: const BouncingScrollPhysics(), padding: EdgeInsets.fromLTRB(20, top + 20, 20, 24), children: [
          Center(
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(gradient: GColors.pinkGradient, borderRadius: BorderRadius.circular(30)),
                child: name.isEmpty ? const Icon(Icons.person_rounded, color: Colors.white, size: 48) : Text(name[0].toUpperCase(), style: heavy(42, color: Colors.white)),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(width: 22, height: 22, decoration: BoxDecoration(color: GColors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3))),
              ),
            ]),
          ).animate().scale(begin: const Offset(.85, .85), duration: 450.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 16),
          Center(child: Text(name.isEmpty ? 'GULSERA SHOPPER' : name.toUpperCase(), style: heavy(24), textAlign: TextAlign.center)),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.border)),
              child: Row(children: [const Text('Member', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)), const SizedBox(width: 4), _verified(14)]),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => pickCity(context),
              child: Row(children: [
                const Icon(Icons.location_on_rounded, size: 16, color: GColors.pink),
                Text(' ${s.city}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
              ]),
            ),
          ]),
          const SizedBox(height: 22),
          Row(children: [
            stat(Icons.receipt_long_rounded, GColors.green, 'Orders', '${s.orders.length}', () => push(context, const OrdersScreen())),
            const SizedBox(width: 10),
            stat(Icons.favorite_rounded, GColors.pink, 'Wishlist', '${s.wishlist.length}', () => push(context, const WishlistScreen())),
            const SizedBox(width: 10),
            stat(Icons.shopping_bag_rounded, GColors.burgundy, 'In bag', '${s.bagCount}', () => MainShell.goTab(2)),
          ]),
          const SizedBox(height: 24),
          const Text('Settings', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          tile(Icons.receipt_long_outlined, 'My orders', () => push(context, const OrdersScreen())),
          tile(Icons.favorite_border_rounded, 'Wishlist', () => push(context, const WishlistScreen())),
          tile(Icons.location_on_outlined, 'Delivery city', () => pickCity(context), trailing: s.city),
          tile(Icons.storefront_outlined, 'Boutiques', () => push(context, const ArobixShopsScreen())),
          tile(Icons.add_business_outlined, 'Become a seller', () => push(context, const SellerHubScreen())),
          tile(Icons.space_dashboard_outlined, 'Seller dashboard', () => push(context, const SellerHubScreen(start: 1))),
          tile(Icons.description_outlined, 'Terms and conditions', () => _web('/terms')),
          tile(Icons.privacy_tip_outlined, 'Privacy policy', () => _web('/privacy')),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Order placed

class ArobixOrderDone extends StatelessWidget {
  final Order o;
  const ArobixOrderDone(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    Widget dot(double size, Color c, int i) => Container(width: size, height: size, decoration: BoxDecoration(color: c, shape: BoxShape.circle))
        .animate(delay: (200 + 70 * i).ms)
        .scale(begin: Offset.zero, duration: 400.ms, curve: Curves.easeOutBack);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _darkBar,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Column(children: [
              const Spacer(),
              SizedBox(
                width: 190,
                height: 170,
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(left: 22, top: 30, child: dot(12, GColors.pink, 0)),
                  Positioned(right: 26, top: 14, child: dot(9, GColors.burgundy, 1)),
                  Positioned(right: 8, top: 78, child: dot(15, const Color(0xFFF8BBD0), 2)),
                  Positioned(left: 4, bottom: 40, child: dot(8, GColors.green, 3)),
                  Positioned(left: 60, top: 4, child: dot(10, GColors.green, 4)),
                  Positioned(right: 48, bottom: 12, child: dot(12, GColors.pink, 5)),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: GColors.green, shape: BoxShape.circle, boxShadow: [BoxShadow(color: GColors.green.withValues(alpha: .35), blurRadius: 24, offset: const Offset(0, 10))]),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 56),
                  ).animate().scale(begin: const Offset(.4, .4), duration: 500.ms, curve: Curves.easeOutBack),
                ]),
              ),
              const SizedBox(height: 18),
              Text('ORDER SUCCESSFUL!', style: heavy(26)).animate().fadeIn(delay: 250.ms),
              const SizedBox(height: 10),
              Text('Order ${o.id} · ${money(o.total)}\nCash on delivery. The shops will call you to confirm.',
                      textAlign: TextAlign.center, style: const TextStyle(color: GColors.body, height: 1.5))
                  .animate()
                  .fadeIn(delay: 350.ms),
              const Spacer(),
              PillButton('Go to homepage', onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                MainShell.goTab(0);
              }),
              const SizedBox(height: 12),
              PillButton('View my orders', outline: true, onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const OrdersScreen()))),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Footer

class ArobixNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const ArobixNav({super.key, required this.index, required this.onTap});

  static const _icons = [Icons.home_rounded, Icons.grid_view_rounded, Icons.shopping_bag_outlined, Icons.person_outline_rounded];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final bag = context.watch<Store>().bagCount;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, 6, 16, bottom > 0 ? bottom : 12),
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.08)),
        child: Row(children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap(i);
                },
                child: Center(
                  child: Stack(clipBehavior: Clip.none, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutBack,
                      width: i == index ? 58 : 50,
                      height: i == index ? 54 : 50,
                      decoration: BoxDecoration(color: i == index ? GColors.ink : _soft, borderRadius: BorderRadius.circular(18)),
                      child: Icon(_icons[i], color: i == index ? Colors.white : GColors.ink, size: 23),
                    ),
                    if (i == 2 && bag > 0)
                      Positioned(
                        right: -3,
                        top: -3,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 18),
                          height: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white, width: 1.5)),
                          child: Text('$bag', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
