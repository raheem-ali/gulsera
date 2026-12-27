import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class ShopCard extends StatelessWidget {
  final Seller s;
  final double? width;
  const ShopCard(this.s, {super.key, this.width});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => push(context, ShopScreen(s)),
        child: Container(
          width: width,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.04)),
          child: Row(children: [
            ShopBadge(s),
            const SizedBox(width: 12),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(s.city, style: const TextStyle(fontSize: 11.5, color: GColors.muted)),
                const SizedBox(height: 4),
                const Text('Visit shop', style: TextStyle(fontSize: 11.5, color: GColors.pink, fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
        ),
      );
}

/// Round badge with the shop's initials.
class ShopBadge extends StatelessWidget {
  final Seller s;
  final double size;
  const ShopBadge(this.s, {super.key, this.size = 56});
  @override
  Widget build(BuildContext context) {
    final parts = s.name.split(' ');
    final ini = parts.take(2).map((w) => w[0]).join();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(gradient: GColors.header, shape: BoxShape.circle, border: Border.all(color: GColors.rose, width: 2)),
      alignment: Alignment.center,
      child: Text(ini, style: serif(size * .36)),
    );
  }
}

class ShopScreen extends StatelessWidget {
  final Seller s;
  const ShopScreen(this.s, {super.key});
  @override
  Widget build(BuildContext context) {
    final items = products.where((p) => p.seller == s.slug).toList()..sort((a, b) => (b.inStock ? 1 : 0).compareTo(a.inStock ? 1 : 0));
    final rates = s.delivery.rates.entries.toList();
    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: BrandHeader(
            canGoBack: true,
            title: s.name,
            bottom: Row(children: [
              ShopBadge(s, size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name, style: serif(22)),
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: Colors.white70),
                    const SizedBox(width: 3),
                    Text('${s.city} · ${items.length} items', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.about, style: const TextStyle(fontSize: 13.5, color: GColors.body, height: 1.45)),
                const SizedBox(height: 14),
                const Text('Delivery charges', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final r in rates) _RateChip(r.key, r.value),
                  _RateChip('Other cities', s.delivery.otherCities),
                ]),
                const SizedBox(height: 10),
                Text(
                  'Delivery in ${s.delivery.days}${s.delivery.freeFrom != null ? ' · Free over ${money(s.delivery.freeFrom!)}' : ''}',
                  style: const TextStyle(fontSize: 12.5, color: GColors.muted),
                ),
              ]),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeader('Products')),
        ProductGrid(items, tag: 'shop'),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ]),
    );
  }
}

class _RateChip extends StatelessWidget {
  final String city;
  final int? fee;
  const _RateChip(this.city, this.fee);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: fee == null ? GColors.ivory : GColors.blush, borderRadius: BorderRadius.circular(12)),
        child: Text(
          '$city: ${fee == null ? 'No delivery' : fee == 0 ? 'Free' : money(fee!)}',
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fee == null ? GColors.muted : GColors.burgundy),
        ),
      );
}
