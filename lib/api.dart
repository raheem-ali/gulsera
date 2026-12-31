// Live catalogue from the Gulsera backend (same API as gulsera.com).
// Used by the Hollin build. If the network fails, the bundled sample catalogue stays.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

const apiBase = 'https://api.gulsera.com/api/v1';

Future<dynamic> _get(HttpClient http, String path) async {
  final req = await http.getUrl(Uri.parse('$apiBase$path'));
  req.headers.set(HttpHeaders.acceptHeader, 'application/json');
  final res = await req.close();
  if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode} for $path');
  return jsonDecode(await res.transform(utf8.decoder).join());
}

int _hex(String? h) {
  final s = (h ?? '').replaceAll('#', '');
  return s.length == 6 ? int.parse('FF$s', radix: 16) : 0xFFCCCCCC;
}

int _int(dynamic v) => v is num ? v.round() : int.tryParse('$v') ?? 0;

enum CatalogueState { loading, live, failed }

/// Hollin screens listen to this and rebuild when real products arrive.
final catalogue = ValueNotifier<CatalogueState>(CatalogueState.loading);

/// Goes up each time a fresh catalogue is applied.
final catalogueVersion = ValueNotifier<int>(0);

const _cacheKey = 'live_catalogue_v1';

/// Startup: show the last saved real catalogue at once (no waiting), then refresh from the API in the background.
Future<void> startLiveCatalogue() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_cacheKey);
    if (saved != null && _apply(jsonDecode(saved) as List)) {
      catalogue.value = CatalogueState.live;
      catalogueVersion.value++;
    }
  } catch (_) {}
  unawaited(loadLiveCatalogue());
}

/// Downloads categories, sellers and products (3 tries). Returns true when the live catalogue is in use.
Future<bool> loadLiveCatalogue({Duration timeout = const Duration(seconds: 25)}) async {
  final hadLive = catalogue.value == CatalogueState.live;
  if (!hadLive) catalogue.value = CatalogueState.loading;
  for (var attempt = 0; attempt < 3; attempt++) {
    HttpClient? http;
    try {
      http = HttpClient()..connectionTimeout = const Duration(seconds: 12);
      final raw = await _fetch(http).timeout(timeout);
      if (_apply(raw)) {
        catalogue.value = CatalogueState.live;
        catalogueVersion.value++; // rebuild even when it was already live
        SharedPreferences.getInstance().then((p) => p.setString(_cacheKey, jsonEncode(raw))).ignore();
        return true;
      }
    } catch (_) {
      // offline, slow network, or a web preview build (no dart:io)
    } finally {
      http?.close(force: true);
    }
    await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
  }
  if (!hadLive) catalogue.value = CatalogueState.failed;
  return hadLive;
}

Future<List> _fetch(HttpClient http) => Future.wait([_get(http, '/home'), _get(http, '/sellers'), _allProducts(http)]);

bool _apply(List results) {
  final home = results[0] as Map<String, dynamic>;
  final shops = results[1] as List;
  final rows = results[2] as List;
  if (rows.isEmpty) return false;

  final cats = [for (final c in home['categories'] as List) Map<String, dynamic>.from(c)];
  final subs = [for (final c in (home['subcategories'] as List? ?? const [])) Map<String, dynamic>.from(c)];
  String catSlug(dynamic id) => cats.where((c) => c['id'] == id).firstOrNull?['slug'] ?? '';
  String subSlug(dynamic id) => subs.where((c) => c['id'] == id).firstOrNull?['slug'] ?? '';

  // Sellers with their own delivery charges per city.
  final liveSellers = <Seller>[
    for (final s in shops)
      () {
        final rates = <String, int?>{};
        int? other;
        for (final r in (s['rates'] as List? ?? const [])) {
          final charge = _int(r['enabled']) == 1 ? _int(r['charge']) : null;
          if (r['city'] == '*') {
            other = charge;
          } else {
            rates['${r['city']}'] = charge;
          }
        }
        return Seller('${s['slug']}', '${s['name']}', '${s['city'] ?? ''}', '${s['logo_text'] ?? s['name']}', '${s['about'] ?? ''}',
            Delivery(rates: rates, otherCities: other, days: '${s['delivery_days'] ?? 'Shop confirms timing'}'));
      }(),
  ];

  final live = <Product>[];
  for (final p in rows) {
    final images = [for (final i in (p['images'] as List? ?? const [])) '$i'];
    if (images.isEmpty) continue;
    final cat = catSlug(p['category_id']);
    final sub = subSlug(p['subcategory_id']);
    final variants = (p['variants'] as List? ?? const []);
    final sizes = [for (final s in (p['sizes'] as List? ?? const [])) '$s'];
    final shop = Map<String, dynamic>.from(p['seller'] ?? const {});
    final shopSlug = '${shop['slug'] ?? 'gulsera'}';
    if (!liveSellers.any((s) => s.slug == shopSlug)) {
      liveSellers.add(Seller(shopSlug, '${shop['name'] ?? 'Gulsera shop'}', '', '${shop['name'] ?? ''}', '', const Delivery(rates: {}, otherCities: 250, days: 'Shop confirms timing')));
    }
    final price = _int(p['price']);
    final compare = _int(p['compare_price']);
    final season = '${p['season'] ?? ''}';
    final stock = variants.isEmpty ? 10 : variants.fold<int>(0, (n, v) => n + _int(v['stock']));
    live.add(Product(
      id: 'api-${p['id']}',
      slug: '${p['slug']}',
      name: '${p['name']}'.split(' | ').first,
      price: price,
      compareAt: compare > price ? compare : null,
      images: images,
      category: cat,
      sub: sub,
      listings: [(cat, sub)],
      stitched: '${p['stitch']}' == 'unstitched' ? 'Unstitched' : 'Stitched',
      pieces: _int(p['pieces']) == 0 ? 1 : _int(p['pieces']),
      season: season == 'summer' ? 'Summer' : season == 'winter' ? 'Winter' : 'All season',
      occasions: [for (final o in (p['occasions'] as List? ?? const [])) '$o'],
      seller: shopSlug,
      sizes: sizes.isEmpty ? (variants.isEmpty ? const ['One size'] : {for (final v in variants) '${v['size']}'}.toList()) : sizes,
      colors: [for (final c in (p['colors'] as List? ?? const [])) c is Map ? ColorOpt('${c['name']}', _hex(c['hex'])) : ColorOpt('$c', 0xFFCCCCCC)],
      stock: stock,
      fabric: '${p['fabric'] ?? ''}',
      description: '${p['description'] ?? ''}',
      newArrival: p['new_arrival'] == true,
      createdAt: DateTime.tryParse('${p['created_at']}')?.millisecondsSinceEpoch ?? 0,
    ));
  }
  if (live.isEmpty) return false;

  // Categories from the backend, each with its own sub-categories. Picture = first product photo, else a sample photo.
  final liveCats = <Category>[
    for (final c in cats)
      Category(
        '${c['slug']}',
        '${c['name']}',
        (c['image'] as String?) ?? live.where((p) => p.category == c['slug']).firstOrNull?.images.first ?? '',
        [for (final s in subs.where((s) => s['parent_id'] == c['id'])) SubCategory('${s['slug']}', '${s['name']}')],
      ),
  ];

  sellers
    ..clear()
    ..addAll(liveSellers);
  products
    ..clear()
    ..addAll(live);
  // In the classic family `categories` is the same list as `allCategories`.
  for (final list in {categories, allCategories}) {
    list
      ..clear()
      ..addAll(liveCats);
  }
  return true;
}

Future<List> _allProducts(HttpClient http) async {
  final rows = [];
  for (var page = 1, last = 1; page <= last && page <= 20; page++) {
    final r = await _get(http, '/products?per_page=100&page=$page') as Map<String, dynamic>;
    rows.addAll(r['data'] as List);
    last = _int(r['last_page']);
  }
  return rows;
}
