import 'pic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data.dart';
import 'design.dart';
import 'screens/arobix.dart';
import 'screens/product.dart';
import 'screens/wishlist.dart';
import 'screens/zyra.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';

void push(BuildContext context, Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

void openProduct(BuildContext context, Product p, {String tag = 'card'}) => push(
    context,
    kArobix
        ? ArobixProduct(p, heroTag: '$tag-${p.id}')
        : kZyra
            ? ZyraProduct(p, heroTag: '$tag-${p.id}')
            : ProductScreen(p, heroTag: '$tag-${p.id}'));

/// Gulsera wordmark (white on the burgundy header, burgundy on white).
class GulseraLogo extends StatelessWidget {
  final double height;
  final bool white;
  const GulseraLogo({super.key, this.height = 26, this.white = true});
  @override
  Widget build(BuildContext context) =>
      gImage(white ? 'assets/images/wordmark_white.png' : 'assets/images/wordmark.png', height: height, filterQuality: FilterQuality.high, color: !white && kMinimal ? const Color(0xFF111111) : null);
}

/// Burgundy top bar: logo, city, wishlist and bag, with an optional search box under it.
class BrandHeader extends StatelessWidget {
  final bool canGoBack;
  final Widget? bottom;
  final String? title;
  const BrandHeader({super.key, this.canGoBack = false, this.bottom, this.title});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    return Container(
      decoration: const BoxDecoration(gradient: GColors.header, borderRadius: BorderRadius.vertical(bottom: Radius.circular(26))),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, bottom == null ? 14 : 16),
          child: Column(children: [
            Row(children: [
              if (canGoBack)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: BadgeIcon(Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                ),
              if (title != null)
                Expanded(child: Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)))
              else ...[
                const GulseraLogo(height: 28),
                const Spacer(),
              ],
              if (title == null) ...[const CityChip(), const SizedBox(width: 8)] else const SizedBox(width: 8),
              BadgeIcon(Icons.favorite_border_rounded, count: s.wishlist.length, onTap: () => push(context, const WishlistScreen())),
              const SizedBox(width: 8),
              BadgeIcon(Icons.shopping_bag_outlined, count: s.bagCount, onTap: () => MainShell.goTab(2)),
            ]),
            if (bottom != null) ...[const SizedBox(height: 14), bottom!],
          ]),
        ),
      ),
    );
  }
}

/// Small pill with the delivery city; opens the city picker.
class CityChip extends StatelessWidget {
  final bool light;
  const CityChip({super.key, this.light = true});
  @override
  Widget build(BuildContext context) {
    final city = context.watch<Store>().city;
    final fg = light ? Colors.white : GColors.ink;
    return Pressable(
      onTap: () => pickCity(context),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: light ? Colors.white.withValues(alpha: .14) : Colors.white, borderRadius: BorderRadius.circular(20), border: light ? null : Border.all(color: GColors.border)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.location_on_outlined, size: 16, color: fg),
          const SizedBox(width: 3),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 78),
            child: Text(city, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: fg),
        ]),
      ),
    );
  }
}

/// City list (only the cities the shops deliver to, plus "Other city").
Future<String?> pickCity(BuildContext context, {bool setStore = true}) async {
  final store = context.read<Store>();
  final picked = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 0, 22, 4),
          child: Text('Deliver to', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 0, 22, 10),
          child: Text('Each shop sets its own delivery charge for your city.', style: TextStyle(fontSize: 12.5, color: GColors.muted)),
        ),
        Flexible(
          child: ListView(shrinkWrap: true, children: [
            for (final c in [...cities, otherCity])
              ListTile(
                leading: Icon(Icons.location_city_rounded, color: c == store.city ? GColors.pink : GColors.muted),
                title: Text(c, style: TextStyle(fontWeight: c == store.city ? FontWeight.w700 : FontWeight.w500)),
                trailing: c == store.city ? const Icon(Icons.check_circle_rounded, color: GColors.pink) : null,
                onTap: () => Navigator.pop(ctx, c),
              ),
          ]),
        ),
      ]),
    ),
  );
  if (picked != null && setStore) store.setCity(picked);
  return picked;
}

/// Grey strip of small promises (Genuine, Delivery ...).
class TrustStrip extends StatelessWidget {
  final List<(IconData, String, String)> items;
  const TrustStrip(this.items, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: GColors.border)),
        child: Row(children: [
          for (final (i, t) in items.indexed) ...[
            if (i > 0) Container(width: 1, height: 26, color: GColors.border),
            Expanded(
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(t.$1, size: 20, color: GColors.burgundy),
                const SizedBox(width: 4),
                Flexible(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    FittedBox(child: Text(t.$2, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700))),
                    FittedBox(child: Text(t.$3, style: const TextStyle(fontSize: 10, color: GColors.body))),
                  ]),
                ),
              ]),
            ),
          ],
        ]),
      );
}

/// Photo banner: burgundy on the left with text, picture fading in on the right.
class PhotoBanner extends StatelessWidget {
  final String image;
  final Widget child;
  final double height;
  final double photoWidth;
  final Color color;
  const PhotoBanner({super.key, required this.image, required this.child, this.height = 196, this.photoWidth = .5, this.color = GColors.burgundy});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (_, c) => Stack(children: [
              Positioned.fill(child: ColoredBox(color: color)),
              Positioned(right: 0, top: 0, bottom: 0, width: c.maxWidth * photoWidth, child: gImage(image, fit: BoxFit.cover, alignment: Alignment.topCenter)),
              Positioned(
                left: c.maxWidth * (1 - photoWidth) - 1,
                top: 0,
                bottom: 0,
                width: 90,
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withValues(alpha: .8), color.withValues(alpha: 0)], stops: const [0, .35, 1])),
                ),
              ),
              Positioned.fill(child: Padding(padding: const EdgeInsets.fromLTRB(18, 16, 12, 16), child: child)),
            ]),
          ),
        ),
      );
}

/// Pill button with an arrow (pink or white).
class ArrowButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool white;
  const ArrowButton(this.text, {super.key, required this.onTap, this.white = false});
  @override
  Widget build(BuildContext context) {
    final fg = white ? GColors.burgundy : Colors.white;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(color: white ? Colors.white : GColors.pink, borderRadius: BorderRadius.circular(30)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(text, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: fg)),
          const SizedBox(width: 6),
          Icon(Icons.arrow_forward_rounded, size: 17, color: fg),
        ]),
      ),
    );
  }
}

class HeartButton extends StatelessWidget {
  final Product p;
  final double size;
  const HeartButton(this.p, {super.key, this.size = 34});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final on = s.isWished(p);
    return Pressable(
      onTap: () {
        s.toggleWish(p);
        toast(context, on ? 'Removed from wishlist' : 'Saved to wishlist');
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: GColors.softShadow(.12)),
        child: Icon(on ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: size * .55, color: on ? GColors.pink : GColors.ink),
      ),
    );
  }
}

/// Card photo ratio: classic is squarer and denser (Noon-style).
const double kCardRatio = kMinimal ? .82 : .95;

class ProductCard extends StatelessWidget {
  final Product p;
  final String tag;
  final double? width;
  const ProductCard(this.p, {super.key, this.tag = 'card', this.width});

  @override
  Widget build(BuildContext context) {
    final out = !p.inStock;
    return Pressable(
      onTap: () => openProduct(context, p, tag: tag),
      child: Container(
        width: width,
        decoration: kMinimal ? null : BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: GColors.border)),
        clipBehavior: kMinimal ? Clip.none : Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: kCardRatio,
            child: ClipRRect(
            borderRadius: BorderRadius.circular(kMinimal ? 16 : 0),
            child: Stack(fit: StackFit.expand, children: [
              Hero(
                tag: '$tag-${p.id}',
                child: Opacity(opacity: out ? .5 : 1, child: gImage(p.images.first, fit: BoxFit.cover, alignment: Alignment.topCenter)),
              ),
              if (p.onSale) Positioned(top: 8, left: 8, child: kMinimal ? Pill('-${p.discount}%', GColors.pink, solid: true) : const _SaleRibbon()),
              if (!p.onSale && p.newArrival) const Positioned(top: 8, left: 8, child: Pill('NEW', GColors.burgundy, solid: true)),
              Positioned(top: 8, right: 8, child: HeartButton(p, size: 32)),
              if (out) const Positioned(bottom: 8, left: 8, child: Pill('Sold out', GColors.ink, solid: true)),
              if (p.stitched == 'Unstitched') const Positioned(bottom: 8, right: 8, child: Pill('Unstitched', GColors.burgundy, solid: true)),
            ]),
            ),
          ),
          Expanded(
            child: Padding(
              padding: kMinimal ? const EdgeInsets.fromLTRB(2, 9, 2, 4) : const EdgeInsets.fromLTRB(8, 6, 8, 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.shop.logoText, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: GColors.burgundy, letterSpacing: .8)),
                const SizedBox(height: 3),
                Text(p.name, maxLines: kMinimal ? 2 : 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.3)),
                if (kClassic) ...[
                  const SizedBox(height: 3),
                  // Eye-catching tag from real data: low stock, sale or new.
                  if (p.inStock && p.stock <= 6)
                    Text('Only ${p.stock} left', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFDC2626)))
                  else if (p.onSale)
                    const Row(children: [Icon(Icons.local_fire_department_rounded, size: 12, color: Color(0xFFF97316)), SizedBox(width: 2), Text('Hot deal', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFF97316)))])
                  else if (p.newArrival)
                    const Row(children: [Icon(Icons.auto_awesome_rounded, size: 11, color: Color(0xFF7C3AED)), SizedBox(width: 2), Text('Just in', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF7C3AED)))]),
                ],
                const Spacer(),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Text(money(p.price), style: TextStyle(fontSize: kMinimal ? 14 : 15, fontWeight: kMinimal ? FontWeight.w800 : FontWeight.w900, color: p.onSale ? GColors.pink : GColors.ink)),
                    if (p.onSale) ...[
                      const SizedBox(width: 6),
                      Text(money(p.compareAt!).replaceFirst('PKR ', ''), style: const TextStyle(fontSize: 11, color: GColors.muted, decoration: TextDecoration.lineThrough)),
                    ],
                    if (p.onSale && kClassic) ...[
                      const SizedBox(width: 6),
                      Text('${p.discount}% OFF', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  static double heightFor(BuildContext context, double width) => width / kCardRatio + MediaQuery.textScalerOf(context).scale(kMinimal ? 84 : 82);
}

/// Horizontal row of product cards.
class ProductRow extends StatelessWidget {
  final List<Product> items;
  final String tag;
  const ProductRow(this.items, {super.key, required this.tag});
  @override
  Widget build(BuildContext context) {
    const w = 158.0;
    return SizedBox(
      height: ProductCard.heightFor(context, w),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => ProductCard(items[i], tag: tag, width: w),
      ),
    );
  }
}

/// Two-column grid of product cards as a sliver.
class ProductGrid extends StatelessWidget {
  final List<Product> items;
  final String tag;
  const ProductGrid(this.items, {super.key, required this.tag});
  @override
  Widget build(BuildContext context) => SliverPadding(
        padding: kMinimal ? const EdgeInsets.fromLTRB(16, 4, 16, 16) : const EdgeInsets.fromLTRB(8, 4, 8, 12),
        sliver: SliverLayoutBuilder(builder: (ctx, c) {
          final w = (c.crossAxisExtent - (kMinimal ? 12 : 6)) / 2;
          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: kMinimal ? 12 : 6, crossAxisSpacing: kMinimal ? 12 : 6, mainAxisExtent: ProductCard.heightFor(ctx, w)),
            delegate: SliverChildBuilderDelegate((_, i) => ProductCard(items[i], tag: tag).reveal(i % 6, .05), childCount: items.length),
          );
        }),
      );
}

/// Simple white app bar used on inner pages.
PreferredSizeWidget plainBar(BuildContext context, String title, {List<Widget>? actions}) => AppBar(
      backgroundColor: GColors.bg,
      title: Text(title),
      actions: actions,
    );


/// Classic sale badge: bright gradient tag with a bolt.
class _SaleRibbon extends StatelessWidget {
  const _SaleRibbon();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFF3D6E), Color(0xFFFF8A00)]),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [BoxShadow(color: const Color(0xFFFF3D6E).withValues(alpha: .4), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.bolt_rounded, size: 12, color: Colors.white),
          Text('SALE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: .5)),
        ]),
      );
}
