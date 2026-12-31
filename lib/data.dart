// Sample catalogue, same as the Gulsera website (lib/gulsera/data.ts).
// No backend yet: replace with the real API when it is ready.

import 'design.dart';

String img(String f) => 'assets/images/$f';

String money(num n) {
  final s = n.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return 'PKR $b';
}

class SubCategory {
  final String slug, name;
  const SubCategory(this.slug, this.name);
}

class Category {
  final String slug, name, image;
  final List<SubCategory> subs;
  const Category(this.slug, this.name, this.image, this.subs);
  Category withSubs(List<SubCategory> s) => Category(slug, name, image, s);
}

class Occasion {
  final String slug, name;
  const Occasion(this.slug, this.name);
}

class Delivery {
  /// City -> charge in PKR. null = the shop does not deliver there.
  final Map<String, int?> rates;
  final int? otherCities;
  final int? freeFrom;
  final String days;
  const Delivery({required this.rates, this.otherCities, this.freeFrom, required this.days});

  /// Charge for [city] on [subtotal]; null when the shop does not deliver there.
  ({int fee, bool free})? quote(String city, int subtotal) {
    final base = rates.containsKey(city) ? rates[city] : otherCities;
    if (base == null) return null;
    final free = freeFrom != null && subtotal >= freeFrom!;
    return (fee: free ? 0 : base, free: free);
  }

  int? get cheapest {
    final all = [...rates.values, otherCities].whereType<int>();
    return all.isEmpty ? null : all.reduce((a, b) => a < b ? a : b);
  }
}

class Seller {
  final String slug, name, city, about, logoText;
  final Delivery delivery;
  const Seller(this.slug, this.name, this.city, this.logoText, this.about, this.delivery);
}

class ColorOpt {
  final String name;
  final int hex;
  const ColorOpt(this.name, this.hex);
}

class Product {
  final String id, slug, name, category, sub, stitched, season, seller, fabric, description;
  final int price;
  final int? compareAt;
  final List<String> images, occasions, sizes;
  final List<(String, String)> listings;
  final int pieces, stock;
  final String? collection;
  final List<ColorOpt> colors;
  final bool newArrival;
  final int createdAt;
  const Product({
    required this.id,
    required this.slug,
    required this.name,
    required this.price,
    this.compareAt,
    required this.images,
    required this.category,
    required this.sub,
    required this.listings,
    required this.stitched,
    required this.pieces,
    required this.season,
    required this.occasions,
    this.collection,
    required this.seller,
    required this.sizes,
    required this.colors,
    required this.stock,
    required this.fabric,
    required this.description,
    this.newArrival = false,
    required this.createdAt,
  });

  bool get onSale => compareAt != null && compareAt! > price;
  int get discount => onSale ? (((compareAt! - price) / compareAt!) * 100).round() : 0;
  bool get inStock => stock > 0;
  // A product can point at a shop that is missing from the live list: fall back instead of crashing.
  Seller get shop => sellerBySlug(seller) ?? Seller(seller, 'Gulsera shop', '', 'GULSERA', '', const Delivery(rates: {}, otherCities: 250, days: 'Shop confirms timing'));

  /// Stand-in for a bag or order line whose product is no longer in the catalogue.
  static Product gone(String id) => Product(
        id: id, slug: id, name: 'No longer available', price: 0, images: const [''], category: '', sub: '', listings: const [],
        stitched: 'Stitched', pieces: 1, season: 'All season', occasions: const [], seller: sellers.isEmpty ? 'gulsera' : sellers.first.slug,
        sizes: const ['One size'], colors: const [], stock: 0, fabric: '', description: '', createdAt: 0);
}

// ---------------------------------------------------------------------------

SubCategory _sub(String name, [String? slug]) =>
    SubCategory(slug ?? name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'), name);

/// Category tree from the client sheet (Ecom Categories, Gulsera tab).
final allCategories = <Category>[
  Category('unstitched', 'Unstitched', img('col-lawn.jpg'), [_sub('1 Piece', 'unstitched-1-piece'), _sub('2 Piece', 'unstitched-2-piece'), _sub('3 Piece', 'unstitched-3-piece')]),
  Category('ready-to-wear', 'Ready to Wear', img('cat-kurtis.jpg'), [_sub('Kurtis'), _sub('Pret'), _sub('2 Piece', 'rtw-2-piece'), _sub('3 Piece', 'rtw-3-piece')]),
  Category('luxury-pret', 'Luxury Pret', img('p3.jpg'), [_sub('Embroidered'), _sub('Luxury Collections'), _sub('Designer Wear')]),
  Category('formal-wear', 'Formal Wear', img('camp-festive.jpg'), [_sub('Party Wear'), _sub('Wedding Wear'), _sub('Evening Wear')]),
  Category('bridal-wear', 'Bridal Wear', img('camp-festive.jpg'), [_sub('Bridal Dresses'), _sub('Mehndi'), _sub('Barat'), _sub('Walima')]),
  Category('western-wear', 'Western Wear', img('cat-coords.jpg'), [_sub('Tops'), _sub('Shirts', 'western-shirts'), _sub('Dresses'), _sub('Jeans'), _sub('Trousers')]),
  Category('modest-wear', 'Modest Wear', img('cat-abayas.jpg'), [_sub('Abayas'), _sub('Hijabs'), _sub('Scarves'), _sub('Kaftans')]),
  Category('plus-size', 'Plus Size', img('cat-eastern.jpg'), [_sub('Eastern Wear', 'plus-eastern'), _sub('Western Wear', 'plus-western'), _sub('Formal Wear', 'plus-formal')]),
  Category('winter-wear', 'Winter Wear', img('cat-winter.jpg'), [_sub('Shawls'), _sub('Sweaters'), _sub('Jackets'), _sub('Cardigans')]),
  Category('activewear', 'Activewear', img('camp-everyday.jpg'), [_sub('Gym Wear'), _sub('Leggings'), _sub('Tracksuits')]),
  Category('sleepwear', 'Sleepwear', img('camp-everyday.jpg'), [_sub('Nightwear'), _sub('Pajamas'), _sub('Lounge Wear')]),
  Category('footwear', 'Footwear', img('p1.jpg'), [_sub('Heels'), _sub('Flats'), _sub('Sandals'), _sub('Khussa')]),
  Category('jewellery', 'Jewellery', img('p1.jpg'), [_sub('Earrings'), _sub('Rings'), _sub('Necklaces'), _sub('Bangles')]),
  Category('bags', 'Bags', img('p1.jpg'), [_sub('Handbags'), _sub('Clutches'), _sub('Crossbody Bags')]),
  Category('accessories', 'Accessories', img('p1.jpg'), [_sub('Sunglasses'), _sub('Watches'), _sub('Hair Accessories'), _sub('Belts')]),
];

/// Sheet rule: a category shows only when it has enough products.
const minCategoryProducts = 3;

/// Main menu from the sheet, in order. null cat = Sale (discounted items).
const mainNav = <(String, String?)>[
  ('Unstitched', 'unstitched'),
  ('Ready to Wear', 'ready-to-wear'),
  ('Luxury Pret', 'luxury-pret'),
  ('Formal Wear', 'formal-wear'),
  ('Western Wear', 'western-wear'),
  ('Modest Wear', 'modest-wear'),
  ('Accessories', 'accessories'),
  ('Sale', null),
];

const seasons = ['Summer', 'Winter', 'All season'];

const occasions = <Occasion>[
  Occasion('everyday', 'Everyday'),
  Occasion('workwear', 'Workwear'),
  Occasion('festive', 'Festive'),
  Occasion('holiday', 'Holiday'),
  Occasion('wedding', 'Wedding'),
  Occasion('gifting', 'Gifting'),
];

const cities = ['Karachi', 'Lahore', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Multan', 'Peshawar', 'Hyderabad', 'Quetta', 'Sialkot'];
const otherCity = 'Other city';

final sellers = <Seller>[
  Seller('noor-atelier', 'Noor Atelier', 'Karachi', 'NOOR ATELIER', 'Hand-embroidered kurtis and festive pieces, made in small batches.',
      Delivery(rates: {'Karachi': 200, 'Hyderabad': 300, 'Lahore': 350, 'Islamabad': 400, 'Rawalpindi': 400}, otherCities: 450, freeFrom: 10000, days: '2–4 days')),
  Seller('zarina-studio', 'Zarina Studio', 'Lahore', 'ZARINA', 'Easy co-ords and everyday separates in breathable fabrics.',
      Delivery(rates: {'Lahore': 150, 'Faisalabad': 250, 'Sialkot': 250, 'Islamabad': 300, 'Rawalpindi': 300, 'Karachi': 400}, otherCities: 400, days: '3–5 days')),
  Seller('mehr-boutique', 'Mehr Boutique', 'Islamabad', 'MEHR', 'Modest wear and abayas with clean, elegant cuts.',
      Delivery(rates: {'Islamabad': 150, 'Rawalpindi': 150, 'Peshawar': 300, 'Lahore': 300, 'Karachi': 450}, otherCities: null, freeFrom: 15000, days: '2–5 days')),
  Seller('lawn-house', 'Lawn House', 'Karachi', 'LAWN HOUSE', 'Printed lawn and summer classics, ready to wear.',
      Delivery(rates: {'Karachi': 0, 'Hyderabad': 200}, otherCities: 350, days: '1–3 days')),
  Seller('rida-couture', 'Rida Couture', 'Faisalabad', 'RIDA', 'Wedding and occasion wear by an independent designer.',
      Delivery(rates: {'Faisalabad': 200, 'Lahore': 250, 'Multan': 300, 'Karachi': 500, 'Quetta': null}, otherCities: 450, days: '4–6 days')),
];

class _Raw {
  final String id, slug, name, fabric, desc, seller;
  final int price;
  final int? compareAt;
  final List<String> images, occasions, sizes;
  final String? collection;
  final String oldCat;
  final List<ColorOpt> colors;
  final int stock, age;
  final bool isNew;
  const _Raw(this.id, this.slug, this.name, this.price, this.compareAt, this.images, this.oldCat, this.occasions, this.collection, this.seller, this.sizes, this.colors, this.stock, this.fabric, this.desc, this.isNew, this.age);
}

const _s = ['XS', 'S', 'M', 'L', 'XL'];
const _s4 = ['S', 'M', 'L', 'XL'];
const _day = 86400000;
final _t = DateTime.utc(2026, 12, 10).millisecondsSinceEpoch;

final _raw = <_Raw>[
  _Raw('g1', 'embroidered-lawn-kurti', 'Embroidered Lawn Kurti', 4400, 6000, [img('p1.jpg'), img('cat-eastern.jpg')], 'kurtis', ['everyday', 'workwear'], 'lawn-classics', 'noor-atelier', _s, [ColorOpt('Powder Blue', 0xFFA9C3CF), ColorOpt('Mint', 0xFFBFD9CF)], 12, 'Lawn', 'A light lawn kurti with tonal thread embroidery on the yoke and sleeves. Straight cut, side slits.', true, 0),
  _Raw('g2', 'linen-co-ord-set', 'Linen Co-ord Set', 6400, null, [img('p2.jpg'), img('cat-coords.jpg')], 'co-ords', ['everyday', 'holiday'], 'summer-edit', 'zarina-studio', _s, [ColorOpt('Ivory Floral', 0xFFEFE4CF)], 7, 'Linen blend', 'Printed floral shirt with matching straight trousers. Relaxed fit, soft linen blend.', true, 1),
  _Raw('g3', 'embroidered-dress', 'Embroidered Dress', 10000, 12400, [img('p3.jpg'), img('camp-festive.jpg')], 'dresses', ['festive', 'wedding'], null, 'rida-couture', ['S', 'M', 'L', 'XL'], [ColorOpt('Burgundy', 0xFF790C36)], 4, 'Chiffon with organza dupatta', 'Burgundy chiffon dress with dense embroidery and a sheer organza dupatta.', true, 2),
  _Raw('g4', 'lilac-chikankari-kurti', 'Lilac Chikankari Kurti', 4800, null, [img('cat-kurtis.jpg'), img('col-summer.jpg')], 'kurtis', ['everyday', 'festive'], 'summer-edit', 'noor-atelier', _s, [ColorOpt('Lilac', 0xFFC9B6E4)], 9, 'Cotton', 'Lilac cotton kurti with chikankari-style embroidery and a notched neckline.', true, 3),
  _Raw('g5', 'sand-classic-shirt-set', 'Sand Classic Shirt Set', 5800, null, [img('cat-coords.jpg'), img('camp-everyday.jpg')], 'co-ords', ['workwear', 'everyday'], null, 'zarina-studio', _s, [ColorOpt('Sand', 0xFFD8C3A5)], 15, 'Cotton satin', 'Collared button-down shirt with matching trousers. Smart enough for work.', false, 6),
  _Raw('g6', 'blush-embroidered-dress', 'Blush Embroidered Dress', 8200, null, [img('cat-dresses.jpg'), img('col-lawn.jpg')], 'dresses', ['festive', 'gifting'], 'lawn-classics', 'lawn-house', _s, [ColorOpt('Blush', 0xFFE7B8C0)], 6, 'Lawn', 'Blush pink dress with tonal embroidery down the front panel.', false, 8),
  _Raw('g7', 'black-embroidered-abaya', 'Black Embroidered Abaya', 9000, null, [img('cat-abayas.jpg'), img('col-modest.jpg')], 'abayas', ['everyday', 'festive'], 'modest-wear', 'mehr-boutique', _s4, [ColorOpt('Black', 0xFF1C1C1C)], 8, 'Nida', 'Classic black abaya with gold-tone embroidery on the front placket. Comes with a matching scarf.', true, 4),
  _Raw('g8', 'sage-eastern-suit', 'Sage Eastern Suit', 7400, null, [img('cat-eastern.jpg'), img('p1.jpg')], 'eastern-wear', ['festive', 'gifting'], null, 'lawn-house', _s, [ColorOpt('Sage', 0xFFA8C8B8)], 0, 'Lawn', 'Three-piece sage suit with silver thread embroidery.', false, 10),
  _Raw('g9', 'olive-winter-kurta', 'Olive Winter Kurta', 7000, null, [img('cat-winter.jpg')], 'winter-wear', ['everyday', 'workwear'], null, 'noor-atelier', _s, [ColorOpt('Olive', 0xFF7B7445)], 11, 'Khaddar', 'Warm khaddar kurta in olive with embroidered neckline.', false, 12),
  _Raw('g10', 'festive-burgundy-kurta', 'Festive Burgundy Kurta', 8000, null, [img('camp-festive.jpg'), img('p3.jpg')], 'eastern-wear', ['festive', 'wedding'], null, 'rida-couture', _s, [ColorOpt('Burgundy', 0xFF790C36)], 5, 'Raw silk', 'Raw silk kurta with heavy neckline embroidery for festive days.', false, 5),
  _Raw('g11', 'beige-everyday-shirt', 'Beige Everyday Shirt', 3400, null, [img('camp-everyday.jpg'), img('cat-coords.jpg')], 'co-ords', ['everyday', 'workwear'], null, 'zarina-studio', _s, [ColorOpt('Beige', 0xFFD9C2A3)], 20, 'Cotton', 'A simple beige shirt that goes with everything.', false, 14),
  _Raw('g12', 'modest-everyday-abaya', 'Modest Everyday Abaya', 7400, null, [img('col-modest.jpg'), img('cat-abayas.jpg')], 'abayas', ['everyday', 'holiday'], 'modest-wear', 'mehr-boutique', _s4, [ColorOpt('Black', 0xFF1C1C1C)], 10, 'Crepe', 'Lightweight crepe abaya for every day.', false, 9),
];

/// Where each sample product sits in the sheet's tree: (category, sub, pieces, extra listings).
const _place = <String, (String, String, int, List<(String, String)>)>{
  'g1': ('ready-to-wear', 'kurtis', 1, [('luxury-pret', 'embroidered')]),
  'g2': ('ready-to-wear', 'rtw-2-piece', 2, []),
  'g3': ('formal-wear', 'party-wear', 1, [('luxury-pret', 'embroidered')]),
  'g4': ('ready-to-wear', 'kurtis', 1, []),
  'g5': ('western-wear', 'western-shirts', 2, [('ready-to-wear', 'rtw-2-piece')]),
  'g6': ('luxury-pret', 'embroidered', 1, [('formal-wear', 'evening-wear')]),
  'g7': ('modest-wear', 'abayas', 1, []),
  'g8': ('ready-to-wear', 'rtw-3-piece', 3, [('plus-size', 'plus-eastern')]),
  'g9': ('ready-to-wear', 'pret', 1, [('plus-size', 'plus-eastern')]),
  'g10': ('formal-wear', 'wedding-wear', 1, [('luxury-pret', 'designer-wear')]),
  'g11': ('western-wear', 'western-shirts', 1, [('western-wear', 'tops')]),
  'g12': ('modest-wear', 'abayas', 1, [('plus-size', 'plus-eastern')]),
};

String _seasonOf(_Raw r) =>
    r.oldCat == 'winter-wear' ? 'Winter' : RegExp('lawn|linen|cotton', caseSensitive: false).hasMatch(r.fabric) ? 'Summer' : 'All season';

final List<Product> _base = [
  for (final r in _raw)
    () {
      final p = _place[r.id]!;
      return Product(
        id: r.id,
        slug: r.slug,
        name: r.name,
        price: r.price,
        compareAt: r.compareAt,
        images: r.images,
        category: p.$1,
        sub: p.$2,
        pieces: p.$3,
        listings: [(p.$1, p.$2), ...p.$4],
        stitched: 'Stitched',
        season: _seasonOf(r),
        occasions: r.occasions,
        collection: r.collection,
        seller: r.seller,
        sizes: r.sizes,
        colors: r.colors,
        stock: r.stock,
        fabric: r.fabric,
        description: r.desc,
        newArrival: r.isNew,
        createdAt: _t - r.age * _day,
      );
    }(),
];

// Extra sample listings so grids look like a real catalogue (same as the website).
const _variants = [('Classic', .85, 1.3), ('Premium', 1.25, 1.2), ('Printed', .95, 0.0)];
const _unstitched = {'g1': 'unstitched-1-piece', 'g4': 'unstitched-1-piece', 'g8': 'unstitched-3-piece'};

final List<Product> products = [
  ..._base,
  for (var vi = 0; vi < _variants.length; vi++)
    for (var i = 0; i < _base.length; i++)
      () {
        final b = _base[i];
        final v = _variants[vi];
        final price = ((b.price * v.$2) / 100).round() * 100;
        final un = v.$1 == 'Printed' ? _unstitched[b.id] : null;
        return Product(
          id: '${b.id}-v$vi',
          slug: '${v.$1.toLowerCase()}-${b.slug}',
          name: '${v.$1} ${b.name}',
          price: price,
          compareAt: v.$3 > 0 ? ((price * v.$3) / 100).round() * 100 : null,
          images: b.images.reversed.toList(),
          category: un != null ? 'unstitched' : b.category,
          sub: un ?? b.sub,
          listings: un != null ? [('unstitched', un)] : b.listings,
          stitched: un != null ? 'Unstitched' : 'Stitched',
          pieces: b.pieces,
          season: b.season,
          occasions: b.occasions,
          collection: b.collection,
          seller: sellers[(i + vi + 1) % sellers.length].slug,
          sizes: un != null ? const ['Unstitched'] : b.sizes,
          colors: b.colors,
          stock: (i * 7 + vi * 3) % 11 == 0 ? 0 : 5 + ((i * 5 + vi) % 20),
          fabric: b.fabric,
          description: b.description,
          newArrival: (i + vi) % 3 == 0,
          createdAt: b.createdAt - (vi + 1) * _day * 2,
        );
      }(),
];

bool inCategory(Product p, String cat, [String? sub]) => p.listings.any((l) => l.$1 == cat && (sub == null || l.$2 == sub));

/// Classic shows every category from the client sheet (Noon-style full menu).
/// Minimal shows only categories with enough products, and only their non-empty subs.
final List<Category> categories = kClassic ? allCategories : [
  for (final c in allCategories)
    if (products.where((p) => inCategory(p, c.slug)).length >= minCategoryProducts)
      c.withSubs(c.subs.where((x) => products.any((p) => inCategory(p, c.slug, x.slug))).toList()),
];

bool categoryShown(String slug) => categories.any((c) => c.slug == slug);
Category? categoryBySlug(String slug) => categories.where((c) => c.slug == slug).firstOrNull;
String? subName(String slug) => allCategories.expand((c) => c.subs).where((x) => x.slug == slug).firstOrNull?.name;
Seller? sellerBySlug(String slug) => sellers.where((s) => s.slug == slug).firstOrNull;

final heroSlides = [
  (kicker: 'THE NEW EDIT', title: 'Lawn\nCollection', copy: 'Light fabrics. Effortless style.', image: img('hero-lawn.jpg'), cat: 'ready-to-wear', sub: null),
  (kicker: 'FESTIVE EDIT', title: 'Made for\nCelebrations', copy: 'Embroidered pieces for special days.', image: img('camp-festive.jpg'), cat: 'formal-wear', sub: null),
  (kicker: 'MODEST WEAR', title: 'Elegant\nAbayas', copy: 'Clean cuts from independent boutiques.', image: img('col-modest.jpg'), cat: 'modest-wear', sub: 'abayas'),
];
