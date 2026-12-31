import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

class CartLine {
  final String productId, size, color;
  int qty;
  CartLine(this.productId, this.size, this.color, this.qty);
  Product get product => products.where((p) => p.id == productId).firstOrNull ?? Product.gone(productId);
  String get key => '$productId|$size|$color';
  Map<String, dynamic> toJson() => {'p': productId, 's': size, 'c': color, 'q': qty};
  static CartLine fromJson(Map<String, dynamic> j) => CartLine(j['p'], j['s'], j['c'], j['q']);
}

class Address {
  final String name, phone, city, line, notes;
  const Address({required this.name, required this.phone, required this.city, required this.line, this.notes = ''});
  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'city': city, 'line': line, 'notes': notes};
  static Address fromJson(Map<String, dynamic> j) =>
      Address(name: j['name'] ?? '', phone: j['phone'] ?? '', city: j['city'] ?? '', line: j['line'] ?? '', notes: j['notes'] ?? '');
}

class Order {
  final String id, payment;
  final int createdAt, subtotal, delivery;
  final Address address;
  final List<CartLine> lines;
  const Order({required this.id, required this.payment, required this.createdAt, required this.subtotal, required this.delivery, required this.address, required this.lines});
  int get total => subtotal + delivery;
  Map<String, dynamic> toJson() => {
        'id': id,
        'payment': payment,
        'at': createdAt,
        'sub': subtotal,
        'del': delivery,
        'addr': address.toJson(),
        'lines': lines.map((l) => l.toJson()).toList(),
      };
  static Order fromJson(Map<String, dynamic> j) => Order(
        id: j['id'],
        payment: j['payment'],
        createdAt: j['at'],
        subtotal: j['sub'],
        delivery: j['del'],
        address: Address.fromJson(Map<String, dynamic>.from(j['addr'])),
        lines: [for (final l in j['lines']) CartLine.fromJson(Map<String, dynamic>.from(l))],
      );
}

/// Bag, wishlist, city and orders, kept on the phone (no backend yet).
class Store extends ChangeNotifier {
  SharedPreferences? _prefs;
  final List<CartLine> cart = [];
  final Set<String> wishlist = {};
  final List<Order> orders = [];
  final List<String> recentSearches = [];
  String city = 'Karachi';
  Address? savedAddress;
  bool onboarded = false;

  Future<void> load() async {
    final p = _prefs = await SharedPreferences.getInstance();
    try {
      city = p.getString('city') ?? city;
      onboarded = p.getBool('onboarded') ?? false;
      wishlist.addAll(p.getStringList('wish') ?? []);
      recentSearches.addAll(p.getStringList('recent') ?? []);
      final c = p.getString('cart');
      if (c != null) cart.addAll([for (final j in jsonDecode(c)) CartLine.fromJson(Map<String, dynamic>.from(j))]);
      final o = p.getString('orders');
      if (o != null) orders.addAll([for (final j in jsonDecode(o)) Order.fromJson(Map<String, dynamic>.from(j))]);
      final a = p.getString('address');
      if (a != null) savedAddress = Address.fromJson(Map<String, dynamic>.from(jsonDecode(a)));
      // Drop lines whose product no longer exists.
      cart.removeWhere((l) => !products.any((x) => x.id == l.productId));
    } catch (_) {}
    notifyListeners();
  }

  void _save() {
    final p = _prefs;
    if (p == null) return;
    p.setString('city', city);
    p.setStringList('wish', wishlist.toList());
    p.setStringList('recent', recentSearches);
    p.setString('cart', jsonEncode(cart.map((l) => l.toJson()).toList()));
    p.setString('orders', jsonEncode(orders.map((o) => o.toJson()).toList()));
    if (savedAddress != null) p.setString('address', jsonEncode(savedAddress!.toJson()));
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void finishOnboarding() {
    onboarded = true;
    _prefs?.setBool('onboarded', true);
    notifyListeners();
  }

  void setCity(String c) {
    city = c;
    _changed();
  }

  bool isWished(Product p) => wishlist.contains(p.id);
  void toggleWish(Product p) {
    if (!wishlist.remove(p.id)) wishlist.add(p.id);
    _changed();
  }

  List<Product> get wishedProducts => products.where((p) => wishlist.contains(p.id)).toList();

  int get bagCount => cart.fold(0, (s, l) => s + l.qty);
  int get subtotal => cart.fold(0, (s, l) => s + l.product.price * l.qty);

  void addToBag(Product p, String size, String color, [int qty = 1]) {
    final key = '${p.id}|$size|$color';
    final i = cart.indexWhere((l) => l.key == key);
    if (i >= 0) {
      cart[i].qty = (cart[i].qty + qty).clamp(1, p.stock);
    } else {
      cart.add(CartLine(p.id, size, color, qty.clamp(1, p.stock)));
    }
    _changed();
  }

  void setQty(CartLine l, int q) {
    if (q <= 0) {
      cart.remove(l);
    } else {
      l.qty = q.clamp(1, l.product.stock);
    }
    _changed();
  }

  void removeLine(CartLine l) {
    cart.remove(l);
    _changed();
  }

  /// Bag lines grouped by shop: each shop ships its own parcel and sets its own delivery charge.
  Map<Seller, List<CartLine>> get bySeller {
    final m = <Seller, List<CartLine>>{};
    for (final l in cart) {
      m.putIfAbsent(l.product.shop, () => []).add(l);
    }
    return m;
  }

  /// Delivery per shop for [toCity]; null value = that shop does not deliver there.
  Map<Seller, ({int fee, bool free})?> deliveryFor(String toCity) => {
        for (final e in bySeller.entries) e.key: e.key.delivery.quote(toCity, e.value.fold(0, (s, l) => s + l.product.price * l.qty)),
      };

  Order placeOrder(Address a, String payment) {
    final d = deliveryFor(a.city);
    final fee = d.values.fold<int>(0, (s, q) => s + (q?.fee ?? 0));
    final o = Order(
      id: 'GS-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      payment: payment,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      subtotal: subtotal,
      delivery: fee,
      address: a,
      lines: [for (final l in cart) CartLine(l.productId, l.size, l.color, l.qty)],
    );
    orders.insert(0, o);
    savedAddress = a;
    cart.clear();
    _changed();
    return o;
  }

  void addRecent(String q) {
    q = q.trim();
    if (q.isEmpty) return;
    recentSearches
      ..remove(q)
      ..insert(0, q);
    if (recentSearches.length > 8) recentSearches.removeLast();
    _changed();
  }

  void clearRecent() {
    recentSearches.clear();
    _changed();
  }
}
