import '../pic.dart';
import 'package:flutter/material.dart';

import '../data.dart';
import '../design.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';
import 'search.dart';

/// Every category from the client sheet that has products, with its sub-categories.
class CategoriesScreen extends StatelessWidget {
  final bool canGoBack;
  const CategoriesScreen({super.key, this.canGoBack = false});

  @override
  Widget build(BuildContext context) => kClassic
      ? _NoonCategories(canGoBack: canGoBack)
      : Scaffold(
        backgroundColor: GColors.bg,
        body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
          SliverToBoxAdapter(
            child: BrandHeader(
              canGoBack: canGoBack,
              title: 'Categories',
              bottom: SearchBox(hint: 'Search Gulsera', readOnly: true, onTap: () => push(context, const SearchScreen())),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverList.separated(
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _CategoryCard(categories[i]).reveal(i, .05),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Pressable(
                onTap: () => push(context, const ExploreScreen(sale: true)),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.rose)),
                  child: const Row(children: [
                    Icon(Icons.local_offer_rounded, color: GColors.pink),
                    SizedBox(width: 12),
                    Expanded(child: Text('Sale', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: GColors.pink))),
                    Icon(Icons.chevron_right_rounded, color: GColors.pink),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      );
}

class _CategoryCard extends StatelessWidget {
  final Category c;
  const _CategoryCard(this.c);
  @override
  Widget build(BuildContext context) {
    final n = products.where((p) => inCategory(p, c.slug)).length;
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.04)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Pressable(
          scale: .99,
          onTap: () => push(context, ExploreScreen(category: c.slug)),
          child: Row(children: [
            gImage(c.image, width: 96, height: 104, fit: BoxFit.cover, alignment: Alignment.topCenter),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.name, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('$n items', style: const TextStyle(fontSize: 12.5, color: GColors.muted)),
              ]),
            ),
            const Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.chevron_right_rounded, color: GColors.muted)),
          ]),
        ),
        if (c.subs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in c.subs)
                Pressable(
                  onTap: () => push(context, ExploreScreen(category: c.slug, sub: s.slug)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    decoration: BoxDecoration(color: GColors.bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.border)),
                    child: Text(s.name, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ),
                ),
            ]),
          ),
      ]),
    );
  }
}


/// Classic design: Noon-style split menu. Category rail on the left,
/// dense sub-category grid on the right. Every sheet category is listed.
class _NoonCategories extends StatefulWidget {
  final bool canGoBack;
  const _NoonCategories({required this.canGoBack});
  @override
  State<_NoonCategories> createState() => _NoonCategoriesState();
}

class _NoonCategoriesState extends State<_NoonCategories> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final c = categories[_i];
    final count = products.where((p) => inCategory(p, c.slug)).length;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        BrandHeader(
          canGoBack: widget.canGoBack,
          title: 'Categories',
          bottom: SearchBox(hint: 'Search Gulsera', readOnly: true, onTap: () => push(context, const SearchScreen())),
        ),
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Left rail.
            Container(
              width: 92,
              color: const Color(0xFFF5F3F4),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                itemCount: categories.length + 1,
                itemBuilder: (_, i) {
                  if (i == categories.length) {
                    return InkWell(
                      onTap: () => push(context, const ExploreScreen(sale: true)),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                        child: Text('Sale', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFD81B60))),
                      ),
                    );
                  }
                  final on = i == _i;
                  return InkWell(
                    onTap: () => setState(() => _i = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: on ? Colors.white : Colors.transparent,
                        border: Border(left: BorderSide(color: on ? GColors.burgundy : Colors.transparent, width: 3)),
                      ),
                      child: Column(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: gImage(categories[i].image, width: 36, height: 36, fit: BoxFit.cover, alignment: Alignment.topCenter)),
                        const SizedBox(height: 4),
                        Text(categories[i].name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(fontSize: 10.5, height: 1.15, fontWeight: on ? FontWeight.w800 : FontWeight.w500, color: on ? GColors.burgundy : GColors.ink)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            // Right pane.
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: ListView(
                  key: ValueKey(c.slug),
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    InkWell(
                      onTap: () => push(context, ExploreScreen(category: c.slug)),
                      child: Container(
                        height: 74,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(image: gProvider(c.image), fit: BoxFit.cover, alignment: const Alignment(0, -.4), colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: .35), BlendMode.darken)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(children: [
                          Expanded(
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(c.name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                              Text(count > 0 ? '$count items · Shop all' : 'New pieces soon', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                            ]),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: Colors.white),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 6,
                      childAspectRatio: .78,
                      children: [
                        for (final s in c.subs) _SubTile(c, s),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _SubTile extends StatelessWidget {
  final Category c;
  final SubCategory s;
  const _SubTile(this.c, this.s);
  @override
  Widget build(BuildContext context) {
    final hit = products.where((p) => inCategory(p, c.slug, s.slug)).firstOrNull;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => push(context, ExploreScreen(category: c.slug, sub: s.slug)),
      child: Column(children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3F4),
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(image: gProvider(hit?.images.first ?? c.image), fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(s.name, maxLines: 2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, height: 1.15, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
