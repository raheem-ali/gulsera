import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'categories.dart';
import 'explore.dart';
import 'search.dart';
import 'shop.dart';

const websiteUrl = 'https://gulsera.vercel.app';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final newIn = products.where((p) => p.newArrival && p.inStock).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final deals = products.where((p) => p.onSale && p.inStock).toList()..sort((a, b) => b.discount.compareTo(a.discount));
    const shelves = ['ready-to-wear', 'luxury-pret', 'formal-wear', 'modest-wear'];

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: BrandHeader(
            bottom: SearchBox(hint: 'Search kurtis, lawn, abayas…', readOnly: true, onTap: () => push(context, const SearchScreen())),
          ),
        ),
        const SliverToBoxAdapter(child: _NavChips()),
        const SliverToBoxAdapter(child: _HeroCarousel()),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: TrustStrip([
              (Icons.verified_outlined, 'Verified', 'Boutiques'),
              (Icons.payments_outlined, 'Cash on', 'Delivery'),
              (Icons.local_shipping_outlined, 'City-wise', 'Shipping'),
              (Icons.support_agent_rounded, 'Friendly', 'Support'),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader('Shop by Category', padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), onViewAll: () => push(context, const CategoriesScreen(canGoBack: true))),
        ),
        const SliverToBoxAdapter(child: _CategoryGrid()),
        if (newIn.isNotEmpty) ...[
          SliverToBoxAdapter(child: SectionHeader('New arrivals', subtitle: 'Fresh from our boutiques', onViewAll: () => push(context, const ExploreScreen(newOnly: true)))),
          SliverToBoxAdapter(child: ProductRow(newIn.take(12).toList(), tag: 'new')),
        ],
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            child: _SaleCard(onTap: () => push(context, const ExploreScreen(sale: true))),
          ),
        ),
        if (deals.isNotEmpty) ...[
          SliverToBoxAdapter(child: SectionHeader('Top deals', subtitle: 'Biggest discounts right now', onViewAll: () => push(context, const ExploreScreen(sale: true)))),
          SliverToBoxAdapter(child: ProductRow(deals.take(12).toList(), tag: 'deal')),
        ],
        for (final slug in shelves)
          if (categoryBySlug(slug) case final c?) ...[
            SliverToBoxAdapter(
              child: SectionHeader(c.name, subtitle: c.subs.map((s) => s.name).take(3).join(' · '), onViewAll: () => push(context, ExploreScreen(category: c.slug))),
            ),
            SliverToBoxAdapter(child: ProductRow((products.where((p) => inCategory(p, c.slug) && p.inStock).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(12).toList(), tag: 'shelf-$slug')),
          ],
        const SliverToBoxAdapter(child: SectionHeader('Shop by occasion')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: occasions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final o = occasions[i];
                return Pressable(
                  onTap: () => push(context, ExploreScreen(occasion: o.slug)),
                  child: Container(
                    width: 92,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: GColors.border)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(color: GColors.blush, shape: BoxShape.circle),
                        child: Icon(_occasionIcon(o.slug), color: GColors.burgundy, size: 21),
                      ),
                      const SizedBox(height: 7),
                      Text(o.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeader('Boutiques', subtitle: 'Independent shops across Pakistan')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: sellers.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => ShopCard(sellers[i], width: 236),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Pressable(
              onTap: () => launchUrl(Uri.parse('$websiteUrl/become-a-seller'), mode: LaunchMode.externalApplication),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(gradient: GColors.header, borderRadius: BorderRadius.circular(28)),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Own a boutique?', style: serif(22)),
                      const SizedBox(height: 6),
                      Text('Sell on Gulsera. Set your own prices and delivery charges.', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13, height: 1.4)),
                      const SizedBox(height: 14),
                      ArrowButton('Start selling', white: true, onTap: () => launchUrl(Uri.parse('$websiteUrl/become-a-seller'), mode: LaunchMode.externalApplication)),
                    ]),
                  ),
                  const Icon(Icons.storefront_rounded, size: 72, color: GColors.rose),
                ]),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}

IconData _occasionIcon(String slug) => switch (slug) {
      'everyday' => Icons.wb_sunny_outlined,
      'workwear' => Icons.work_outline_rounded,
      'festive' => Icons.celebration_outlined,
      'holiday' => Icons.beach_access_outlined,
      'wedding' => Icons.favorite_outline_rounded,
      _ => Icons.card_giftcard_rounded,
    };

/// Main menu from the client sheet as chips under the header.
class _NavChips extends StatelessWidget {
  const _NavChips();
  @override
  Widget build(BuildContext context) {
    final items = mainNav.where((n) => n.$2 == null || categoryShown(n.$2!)).toList();
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (label, cat) = items[i];
          final sale = cat == null;
          return Pressable(
            onTap: () => push(context, sale ? const ExploreScreen(sale: true) : ExploreScreen(category: cat)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sale ? GColors.blush : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: sale ? GColors.pink : GColors.border),
              ),
              child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: sale ? GColors.pink : GColors.ink)),
            ),
          );
        },
      ),
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel();
  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _pc = PageController();
  int _i = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pc.hasClients) return;
      _pc.animateToPage((_i + 1) % heroSlides.length, duration: const Duration(milliseconds: 600), curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 0),
        child: Column(children: [
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _pc,
              itemCount: heroSlides.length,
              onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (_, i) {
                final s = heroSlides[i];
                void open() => push(context, ExploreScreen(category: s.cat, sub: s.sub));
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Pressable(
                    onTap: open,
                    child: PhotoBanner(
                      image: s.image,
                      height: 200,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(s.kicker, style: const TextStyle(color: GColors.gold, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                        const SizedBox(height: 6),
                        Text(s.title, style: serif(25)),
                        const SizedBox(height: 6),
                        SizedBox(width: 150, child: Text(s.copy, style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 11.5, height: 1.35))),
                        const SizedBox(height: 12),
                        ArrowButton('Shop now', onTap: open),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < heroSlides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _i ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(color: i == _i ? GColors.burgundy : GColors.rose, borderRadius: BorderRadius.circular(4)),
              ),
          ]),
        ]),
      );
}

/// Four photo tiles for the main categories.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();
  @override
  Widget build(BuildContext context) {
    final pick = categories.take(4).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        for (final (i, c) in pick.indexed) ...[
          if (i > 0) const SizedBox(width: 9),
          Expanded(
            child: Pressable(
              onTap: () => push(context, ExploreScreen(category: c.slug)),
              child: Column(children: [
                AspectRatio(
                  aspectRatio: .78,
                  child: Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: GColors.border)),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(c.image, fit: BoxFit.cover, alignment: Alignment.topCenter),
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  height: 32,
                  child: Text(c.name, maxLines: 2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 1.2)),
                ),
              ]),
            ).reveal(i, .1),
          ),
        ],
      ]),
    );
  }
}

class _SaleCard extends StatelessWidget {
  final VoidCallback onTap;
  const _SaleCard({required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: 128,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE3EE), GColors.blush, Colors.white]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: GColors.rose),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(right: -10, bottom: -20, child: Icon(Icons.local_offer_rounded, size: 150, color: GColors.pink.withValues(alpha: .1))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('SEASON SALE', style: TextStyle(color: GColors.pink, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                const SizedBox(height: 4),
                Text('Up to ${products.map((p) => p.discount).fold(0, (a, b) => a > b ? a : b)}% off', style: serif(24, color: GColors.burgundy)),
                const SizedBox(height: 8),
                ArrowButton('Shop the sale', onTap: onTap),
              ]),
            ),
          ]),
        ),
      ).reveal();
}
