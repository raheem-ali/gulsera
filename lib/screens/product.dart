import '../pic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../design.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shop.dart';

class ProductScreen extends StatefulWidget {
  final Product p;
  final String heroTag;
  const ProductScreen(this.p, {super.key, required this.heroTag});
  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  Product get p => widget.p;
  int _img = 0;
  late String _color = p.colors.isEmpty ? '' : p.colors.first.name;
  String? _size;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    if (p.sizes.length == 1) _size = p.sizes.first;
  }

  bool _check() {
    if (!p.inStock) return false;
    if (_size == null) {
      toast(context, 'Please pick a size', error: true);
      return false;
    }
    return true;
  }

  void _add({bool buyNow = false}) {
    if (!_check()) return;
    context.read<Store>().addToBag(p, _size!, _color, _qty);
    if (buyNow) {
      MainShell.goTab(2);
    } else {
      toast(context, 'Added to bag');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final shop = p.shop;
    final q = shop.delivery.quote(s.city, p.price * _qty);
    final cat = categoryBySlug(p.category);
    final similar = products.where((x) => x.id != p.id && inCategory(x, p.category)).toList()
      ..sort((a, b) => (b.sub == p.sub ? 1 : 0).compareTo(a.sub == p.sub ? 1 : 0));
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: Stack(children: [
            AspectRatio(
              aspectRatio: kMinimal ? .85 : 1.05,
              child: PageView.builder(
                itemCount: p.images.length,
                onPageChanged: (i) => setState(() => _img = i),
                itemBuilder: (_, i) {
                  final im = gImage(p.images[i], fit: BoxFit.cover, alignment: Alignment.topCenter, width: double.infinity);
                  return i == 0 ? Hero(tag: widget.heroTag, child: im) : im;
                },
              ),
            ),
            Positioned(
              top: top + 10,
              left: 16,
              right: 16,
              child: Row(children: [
                _RoundIcon(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                const Spacer(),
                HeartButton(p, size: 42),
                const SizedBox(width: 10),
                Stack(clipBehavior: Clip.none, children: [
                  _RoundIcon(Icons.shopping_bag_outlined, () => MainShell.goTab(2)),
                  if (s.bagCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: GColors.pink, borderRadius: BorderRadius.circular(9)),
                        child: Text('${s.bagCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                      ),
                    ),
                ]),
              ]),
            ),
            if (p.images.length > 1)
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < p.images.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _img ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(color: i == _img ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(4)),
                    ),
                ]),
              ),
          ]),
        ),
        SliverToBoxAdapter(
          child: Transform.translate(
            offset: const Offset(0, -18),
            child: Container(
              decoration: const BoxDecoration(color: GColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
              padding: kMinimal ? const EdgeInsets.fromLTRB(20, 20, 20, 0) : const EdgeInsets.fromLTRB(12, 14, 12, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  [if (cat != null) cat.name, if (subName(p.sub) != null) subName(p.sub)!].join('  ›  '),
                  style: const TextStyle(fontSize: 11.5, color: GColors.muted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(p.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () => push(context, ShopScreen(shop)),
                  child: Text('by ${shop.name}', style: const TextStyle(fontSize: 13, color: GColors.burgundy, fontWeight: FontWeight.w700)),
                ),
                SizedBox(height: kMinimal ? 12 : 8),
                Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(money(p.price), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.onSale ? GColors.pink : GColors.ink)),
                  if (p.onSale) ...[
                    Text(money(p.compareAt!), style: const TextStyle(fontSize: 14, color: GColors.muted, decoration: TextDecoration.lineThrough)),
                    Pill('-${p.discount}%', GColors.pink, solid: true),
                  ],
                ]),
                const SizedBox(height: 6),
                Text(
                  !p.inStock ? 'Sold out' : p.stock <= 5 ? 'Only ${p.stock} left' : 'In stock',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: !p.inStock ? GColors.red : p.stock <= 5 ? GColors.amber : GColors.green),
                ),
                SizedBox(height: kMinimal ? 18 : 10),
                if (p.colors.isNotEmpty) Text('Colour: $_color', style: const TextStyle(fontWeight: FontWeight.w700)),
                if (p.colors.isNotEmpty) const SizedBox(height: 10),
                Wrap(spacing: 10, children: [
                  for (final c in p.colors)
                    GestureDetector(
                      onTap: () => setState(() => _color = c.name),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.name == _color ? GColors.burgundy : Colors.transparent, width: 2)),
                        child: Container(width: 30, height: 30, decoration: BoxDecoration(color: Color(c.hex), shape: BoxShape.circle, border: Border.all(color: GColors.border))),
                      ),
                    ),
                ]),
                SizedBox(height: kMinimal ? 18 : 10),
                const Text('Size', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                // All sizes on one line.
                Row(children: [
                  for (final (i, sz) in p.sizes.indexed) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                    child: Pressable(
                      onTap: () => setState(() => _size = sz),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sz == _size ? GColors.burgundy : Colors.white,
                          borderRadius: BorderRadius.circular(kMinimal ? 10 : 6),
                          border: Border.all(color: sz == _size ? GColors.burgundy : GColors.border),
                        ),
                        child: Text(sz, maxLines: 1, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: sz == _size ? Colors.white : GColors.ink)),
                      ),
                    ),
                    ),
                  ],
                ]),
                SizedBox(height: kMinimal ? 18 : 10),
                Row(children: [
                  const Text('Quantity', style: TextStyle(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  QtyStepper(value: _qty, max: p.stock < 1 ? 1 : p.stock, onChanged: (v) => setState(() => _qty = v)),
                ]),
                SizedBox(height: kMinimal ? 18 : 10),
                // Delivery to the chosen city, set by this shop.
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: GColors.border)),
                  child: Row(children: [
                    const Icon(Icons.local_shipping_outlined, color: GColors.burgundy),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          q == null ? '${shop.name} does not deliver to ${s.city}' : q.free || q.fee == 0 ? 'Free delivery to ${s.city}' : 'Delivery to ${s.city}: ${money(q.fee)}',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: q == null ? GColors.red : GColors.ink),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          q == null ? 'Pick another city' : 'Arrives in ${shop.delivery.days}${shop.delivery.freeFrom != null ? ' · free over ${money(shop.delivery.freeFrom!)}' : ''}',
                          style: const TextStyle(fontSize: 12, color: GColors.muted),
                        ),
                      ]),
                    ),
                    const CityChip(light: false),
                  ]),
                ),
                SizedBox(height: kMinimal ? 22 : 12),
                const Text('Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(p.description, style: const TextStyle(fontSize: 13.5, color: GColors.body, height: 1.5)),
                SizedBox(height: kMinimal ? 14 : 8),
                _Specs([
                  ('Category', [if (cat != null) cat.name, if (subName(p.sub) != null) subName(p.sub)!].join(' · ')),
                  ('Fabric', p.fabric),
                  ('Type', p.stitched),
                  ('Pieces', '${p.pieces}'),
                  ('Season', p.season),
                  ('Occasion', p.occasions.map((o) => (occasions.where((x) => x.slug == o).firstOrNull?.name ?? (o.isEmpty ? o : o[0].toUpperCase() + o.substring(1)))).join(', ')),
                ]),
                SizedBox(height: kMinimal ? 18 : 10),
                ShopCard(shop),
              ]),
            ),
          ),
        ),
        if (similar.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SectionHeader('You may also like', padding: EdgeInsets.fromLTRB(20, 4, 20, 12))),
          SliverToBoxAdapter(child: ProductRow(similar.take(10).toList(), tag: 'similar-${p.id}')),
        ],
        SliverToBoxAdapter(child: SizedBox(height: kMinimal ? 24 : 8)),
      ]),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 16, offset: const Offset(0, -4))]),
        child: SafeArea(
          top: false,
          child: p.inStock
              ? Row(children: [
                  Expanded(child: AppButton('Add to Bag', icon: Icons.shopping_bag_outlined, outline: true, onTap: _add)),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton('Buy now', onTap: () => _add(buyNow: true))),
                ])
              : const AppButton('Sold out'),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIcon(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: GColors.softShadow(.12)),
          child: Icon(icon, size: 21),
        ),
      );
}

class _Specs extends StatelessWidget {
  final List<(String, String)> rows;
  const _Specs(this.rows);
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: GColors.border)),
        child: Column(children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 92, child: Text(r.$1, style: const TextStyle(fontSize: 12.5, color: GColors.muted))),
                Expanded(child: Text(r.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
              ]),
            ),
          ],
        ]),
      );
}

class QtyStepper extends StatelessWidget {
  final int value, max;
  final int min;
  final ValueChanged<int> onChanged;
  const QtyStepper({super.key, required this.value, required this.max, this.min = 1, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
        height: 38,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: GColors.border)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(min == 0 && value <= 1 ? Icons.delete_outline_rounded : Icons.remove_rounded, size: 18),
            onPressed: value <= min && min > 0 ? null : () => onChanged(value - 1),
          ),
          SizedBox(width: 22, child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
          IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.add_rounded, size: 18), onPressed: value >= max ? null : () => onChanged(value + 1)),
        ]),
      );
}
