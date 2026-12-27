import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';
import 'search.dart';

/// Every category from the client sheet that has products, with its sub-categories.
class CategoriesScreen extends StatelessWidget {
  final bool canGoBack;
  const CategoriesScreen({super.key, this.canGoBack = false});

  @override
  Widget build(BuildContext context) => Scaffold(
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
            Image.asset(c.image, width: 96, height: 104, fit: BoxFit.cover, alignment: Alignment.topCenter),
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
