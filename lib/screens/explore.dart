import '../pic.dart';
import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

enum SortBy { newest, priceLow, priceHigh, deals }

const _sortNames = {SortBy.newest: 'Newest', SortBy.priceLow: 'Price: low to high', SortBy.priceHigh: 'Price: high to low', SortBy.deals: 'Biggest discount'};

class Filters {
  Set<String> sizes = {}, colors = {}, fabrics = {}, stitched = {}, pieces = {}, seasons = {}, occasions = {};
  RangeValues? price;
  bool inStockOnly = false;
  int get count =>
      sizes.length + colors.length + fabrics.length + stitched.length + pieces.length + seasons.length + occasions.length + (price != null ? 1 : 0) + (inStockOnly ? 1 : 0);
  Filters copy() => Filters()
    ..sizes = {...sizes}
    ..colors = {...colors}
    ..fabrics = {...fabrics}
    ..stitched = {...stitched}
    ..pieces = {...pieces}
    ..seasons = {...seasons}
    ..occasions = {...occasions}
    ..price = price
    ..inStockOnly = inStockOnly;
  bool match(Product p) =>
      (sizes.isEmpty || p.sizes.any(sizes.contains)) &&
      (colors.isEmpty || p.colors.any((c) => colors.contains(c.name))) &&
      (fabrics.isEmpty || fabrics.contains(p.fabric)) &&
      (stitched.isEmpty || stitched.contains(p.stitched)) &&
      (pieces.isEmpty || pieces.contains('${p.pieces}')) &&
      (seasons.isEmpty || seasons.contains(p.season)) &&
      (occasions.isEmpty || p.occasions.any(occasions.contains)) &&
      (price == null || (p.price >= price!.start && p.price <= price!.end)) &&
      (!inStockOnly || p.inStock);
}

/// Product list for a category, sub-category, occasion, shop, sale or search.
/// Same idea as the website's /explore page.
class ExploreScreen extends StatefulWidget {
  final String? category, sub, occasion, seller, query;
  final bool sale, newOnly;
  final String? title;
  const ExploreScreen({super.key, this.category, this.sub, this.occasion, this.seller, this.query, this.sale = false, this.newOnly = false, this.title});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late String? _sub = widget.sub;
  late SortBy _sort = widget.sale ? SortBy.deals : SortBy.newest;
  Filters _f = Filters();
  bool _grid = true;

  Category? get _cat => widget.category == null ? null : categoryBySlug(widget.category!);

  List<Product> get _base {
    final q = widget.query?.trim().toLowerCase();
    return products.where((p) {
      if (widget.category != null && !inCategory(p, widget.category!, _sub)) return false;
      if (widget.occasion != null && !p.occasions.contains(widget.occasion)) return false;
      if (widget.seller != null && p.seller != widget.seller) return false;
      if (widget.sale && !p.onSale) return false;
      if (widget.newOnly && !p.newArrival) return false;
      if (q != null && q.isNotEmpty) {
        final hay = [p.name, p.fabric, p.shop.name, p.description, ...p.listings.map((l) => '${categoryBySlug(l.$1)?.name ?? ''} ${subName(l.$2) ?? ''}'), ...p.colors.map((c) => c.name)]
            .join(' ')
            .toLowerCase();
        if (!q.split(RegExp(r'\s+')).every(hay.contains)) return false;
      }
      return true;
    }).toList();
  }

  List<Product> get _items {
    final l = _base.where(_f.match).toList();
    switch (_sort) {
      case SortBy.newest:
        l.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case SortBy.priceLow:
        l.sort((a, b) => a.price.compareTo(b.price));
      case SortBy.priceHigh:
        l.sort((a, b) => b.price.compareTo(a.price));
      case SortBy.deals:
        l.sort((a, b) => b.discount.compareTo(a.discount));
    }
    // Sold out items go last.
    final inS = l.where((p) => p.inStock).toList(), out = l.where((p) => !p.inStock);
    return [...inS, ...out];
  }

  String get _title {
    if (widget.title != null) return widget.title!;
    if (_cat != null) return _cat!.name;
    if (widget.sale) return 'Sale';
    if (widget.newOnly) return 'New arrivals';
    if (widget.occasion != null) return occasions.where((o) => o.slug == widget.occasion).firstOrNull?.name ?? widget.occasion!;
    if (widget.query != null) return '"${widget.query}"';
    return 'All products';
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final cat = _cat;
    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(child: BrandHeader(canGoBack: Navigator.canPop(context), title: _title)),
        if (cat != null && cat.subs.length > 1)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 54,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                children: [
                  _Chip('All', _sub == null, () => setState(() => _sub = null)),
                  for (final s in cat.subs) _Chip(s.name, _sub == s.slug, () => setState(() => _sub = s.slug)),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(children: [
              Expanded(child: Text('${items.length} ${items.length == 1 ? 'item' : 'items'}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
              _ToolButton(Icons.swap_vert_rounded, 'Sort', onTap: _pickSort),
              const SizedBox(width: 8),
              _ToolButton(Icons.tune_rounded, _f.count > 0 ? 'Filters (${_f.count})' : 'Filters', on: _f.count > 0, onTap: _openFilters),
              const SizedBox(width: 8),
              _ToolButton(_grid ? Icons.view_agenda_outlined : Icons.grid_view_rounded, '', onTap: () => setState(() => _grid = !_grid)),
            ]),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Nothing found',
              message: 'Try another size, colour or price.',
              actionLabel: _f.count > 0 ? 'Clear filters' : null,
              onAction: () => setState(() => _f = Filters()),
            ),
          )
        else if (_grid)
          ProductGrid(items, tag: 'explore')
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => ProductTile(items[i]),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ]),
    );
  }

  void _pickSort() async {
    final s = await showModalBottomSheet<SortBy>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(padding: EdgeInsets.fromLTRB(22, 0, 22, 8), child: Align(alignment: Alignment.centerLeft, child: Text('Sort by', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)))),
          for (final e in _sortNames.entries)
            ListTile(
              title: Text(e.value, style: TextStyle(fontWeight: e.key == _sort ? FontWeight.w700 : FontWeight.w500)),
              trailing: e.key == _sort ? const Icon(Icons.check_circle_rounded, color: GColors.pink) : null,
              onTap: () => Navigator.pop(ctx, e.key),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (s != null) setState(() => _sort = s);
  }

  void _openFilters() async {
    final f = await showModalBottomSheet<Filters>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FilterSheet(base: _base, initial: _f.copy()),
    );
    if (f != null) setState(() => _f = f);
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool on;
  final VoidCallback onTap;
  const _Chip(this.text, this.on, this.onTap);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: on ? GColors.burgundy : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: on ? GColors.burgundy : GColors.border)),
            child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? Colors.white : GColors.ink)),
          ),
        ),
      );
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool on;
  final VoidCallback onTap;
  const _ToolButton(this.icon, this.text, {this.on = false, required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: 38,
          padding: EdgeInsets.symmetric(horizontal: text.isEmpty ? 9 : 12),
          decoration: BoxDecoration(color: on ? GColors.blush : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: on ? GColors.pink : GColors.border)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18, color: on ? GColors.pink : GColors.ink),
            if (text.isNotEmpty) ...[const SizedBox(width: 5), Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: on ? GColors.pink : GColors.ink))],
          ]),
        ),
      );
}

/// Filters from the client sheet: Price, Size, Colour, Fabric, Stitched/Unstitched,
/// Number of pieces, Occasion, Season, plus Availability.
class FilterSheet extends StatefulWidget {
  final List<Product> base;
  final Filters initial;
  const FilterSheet({super.key, required this.base, required this.initial});
  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late Filters f = widget.initial;

  @override
  Widget build(BuildContext context) {
    final b = widget.base;
    const sizeOrder = ['XS', 'S', 'M', 'L', 'XL', 'Unstitched'];
    final sizes = {for (final p in b) ...p.sizes}.toList()..sort((x, y) => sizeOrder.indexOf(x).compareTo(sizeOrder.indexOf(y)));
    final colors = <String, int>{for (final p in b) for (final c in p.colors) c.name: c.hex};
    final fabrics = {for (final p in b) p.fabric}.toList()..sort();
    final stitched = {for (final p in b) p.stitched}.toList()..sort();
    final pieces = {for (final p in b) '${p.pieces}'}.toList()..sort();
    final seas = seasons.where((s) => b.any((p) => p.season == s)).toList();
    final occ = occasions.where((o) => b.any((p) => p.occasions.contains(o.slug))).toList();
    final lo = b.isEmpty ? 0.0 : b.map((p) => p.price).reduce((a, c) => a < c ? a : c).toDouble();
    final hi = b.isEmpty ? 1.0 : b.map((p) => p.price).reduce((a, c) => a > c ? a : c).toDouble();
    final pr = f.price ?? RangeValues(lo, hi);
    final count = b.where(f.match).length;

    Widget group(String t, List<Widget> chips) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(0, 18, 0, 10), child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ]);
    Widget chip(String label, Set<String> set, String v, {Widget? lead}) {
      final on = set.contains(v);
      return Pressable(
        onTap: () => setState(() => on ? set.remove(v) : set.add(v)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(color: on ? GColors.blush : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: on ? GColors.pink : GColors.border, width: on ? 1.4 : 1)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (lead != null) ...[lead, const SizedBox(width: 6)],
            Text(label, style: TextStyle(fontSize: 13, fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? GColors.pink : GColors.ink)),
          ]),
        ),
      );
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(children: [
              const Expanded(child: Text('Filters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
              TextButton(onPressed: () => setState(() => f = Filters()), child: const Text('Clear all', style: TextStyle(color: GColors.pink, fontWeight: FontWeight.w700))),
            ]),
          ),
          Flexible(
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(22, 0, 22, 16), children: [
              const Padding(padding: EdgeInsets.fromLTRB(0, 10, 0, 0), child: Text('Price', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
              if (hi > lo) ...[
                RangeSlider(
                  values: RangeValues(pr.start.clamp(lo, hi), pr.end.clamp(lo, hi)),
                  min: lo,
                  max: hi,
                  divisions: ((hi - lo) / 100).round().clamp(1, 200),
                  activeColor: GColors.pink,
                  onChanged: (v) => setState(() => f.price = v),
                ),
                Row(children: [
                  Text(money(pr.start), style: const TextStyle(fontSize: 12.5, color: GColors.body)),
                  const Spacer(),
                  Text(money(pr.end), style: const TextStyle(fontSize: 12.5, color: GColors.body)),
                ]),
              ],
              if (sizes.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.fromLTRB(0, 18, 0, 10), child: Text('Size', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                // One line of sizes.
                Row(children: [
                  for (final (i, s) in sizes.indexed) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Pressable(
                        onTap: () => setState(() => f.sizes.contains(s) ? f.sizes.remove(s) : f.sizes.add(s)),
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: f.sizes.contains(s) ? GColors.burgundy : Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: f.sizes.contains(s) ? GColors.burgundy : GColors.border),
                          ),
                          child: FittedBox(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(s, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: f.sizes.contains(s) ? Colors.white : GColors.ink)))),
                        ),
                      ),
                    ),
                  ],
                ]),
              ],
              if (colors.isNotEmpty)
                group('Colour', [
                  for (final c in colors.entries)
                    chip(c.key, f.colors, c.key,
                        lead: Container(width: 14, height: 14, decoration: BoxDecoration(color: Color(c.value), shape: BoxShape.circle, border: Border.all(color: GColors.border)))),
                ]),
              if (fabrics.length > 1) group('Fabric', [for (final x in fabrics) chip(x, f.fabrics, x)]),
              if (stitched.length > 1) group('Stitched / Unstitched', [for (final x in stitched) chip(x, f.stitched, x)]),
              if (pieces.length > 1) group('Number of pieces', [for (final x in pieces) chip('$x Piece', f.pieces, x)]),
              if (occ.length > 1) group('Occasion', [for (final o in occ) chip(o.name, f.occasions, o.slug)]),
              if (seas.length > 1) group('Season', [for (final s in seas) chip(s, f.seasons, s)]),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: f.inStockOnly,
                activeThumbColor: GColors.pink,
                title: const Text('In stock only', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                onChanged: (v) => setState(() => f.inStockOnly = v),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
            child: AppButton('Show $count ${count == 1 ? 'item' : 'items'}', onTap: () => Navigator.pop(context, f)),
          ),
        ]),
      ),
    );
  }
}

/// List row version of a product (list view).
class ProductTile extends StatelessWidget {
  final Product p;
  const ProductTile(this.p, {super.key});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => openProduct(context, p, tag: 'tile'),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.04)),
          child: Row(children: [
            Hero(
              tag: 'tile-${p.id}',
              child: ClipRRect(borderRadius: BorderRadius.circular(14), child: gImage(p.images.first, width: 92, height: 112, fit: BoxFit.cover, alignment: Alignment.topCenter)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.shop.logoText, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: GColors.burgundy, letterSpacing: .8)),
                const SizedBox(height: 2),
                Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3)),
                const SizedBox(height: 4),
                Text('${p.fabric} · ${p.stitched}', style: const TextStyle(fontSize: 11.5, color: GColors.muted)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(money(p.price), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: p.onSale ? GColors.pink : GColors.ink)),
                  if (p.onSale) Text(money(p.compareAt!).replaceFirst('PKR ', ''), style: const TextStyle(fontSize: 11, color: GColors.muted, decoration: TextDecoration.lineThrough)),
                  if (!p.inStock) const Pill('Sold out', GColors.ink),
                ]),
              ]),
            ),
            HeartButton(p, size: 32),
          ]),
        ),
      );
}
