import '../pic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'checkout.dart';
import 'product.dart';

class BagScreen extends StatelessWidget {
  const BagScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final groups = s.bySeller;
    final del = s.deliveryFor(s.city);
    final blocked = del.values.any((q) => q == null);
    final fee = del.values.fold<int>(0, (a, q) => a + (q?.fee ?? 0));

    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(child: BrandHeader(canGoBack: Navigator.canPop(context), title: 'My Bag')),
        if (s.cart.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your bag is empty',
              message: 'Find something you love and add it here.',
              actionLabel: 'Start shopping',
              onAction: () => MainShell.goTab(0),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(children: [
                Expanded(
                  child: Text('${s.bagCount} ${s.bagCount == 1 ? 'item' : 'items'} from ${groups.length} ${groups.length == 1 ? 'shop' : 'shops'}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                const CityChip(light: false),
              ]),
            ),
          ),
          for (final e in groups.entries)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.border), boxShadow: GColors.softShadow(.04)),
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                      child: Row(children: [
                        const Icon(Icons.storefront_rounded, size: 18, color: GColors.burgundy),
                        const SizedBox(width: 6),
                        Expanded(child: Text(e.key.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                        _DeliveryNote(del[e.key], e.key, s.city),
                      ]),
                    ),
                    const Divider(height: 1),
                    for (final l in e.value) _LineTile(l),
                  ]),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.border)),
                child: Column(children: [
                  SumRow('Subtotal', money(s.subtotal)),
                  const SizedBox(height: 8),
                  SumRow('Delivery to ${s.city}', blocked ? '—' : fee == 0 ? 'Free' : money(fee)),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  SumRow('Total', money(s.subtotal + fee), bold: true),
                  if (blocked) ...[
                    const SizedBox(height: 12),
                    const Text('A shop in your bag does not deliver to this city. Change the city or remove its items.',
                        style: TextStyle(fontSize: 12.5, color: GColors.red, height: 1.4)),
                  ],
                  const SizedBox(height: 16),
                  AppButton('Checkout', icon: Icons.lock_outline_rounded, onTap: blocked ? null : () => push(context, const CheckoutScreen())),
                ]),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

class _DeliveryNote extends StatelessWidget {
  final ({int fee, bool free})? q;
  final Seller s;
  final String city;
  const _DeliveryNote(this.q, this.s, this.city);
  @override
  Widget build(BuildContext context) {
    final t = q == null ? 'No delivery to $city' : q!.fee == 0 ? 'Free delivery' : 'Delivery ${money(q!.fee)}';
    return Pill(t, q == null ? GColors.red : GColors.green);
  }
}

class _LineTile extends StatelessWidget {
  final CartLine l;
  const _LineTile(this.l);
  @override
  Widget build(BuildContext context) {
    final p = l.product;
    final s = context.read<Store>();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          onTap: () => openProduct(context, p, tag: 'bag'),
          child: ClipRRect(borderRadius: BorderRadius.circular(14), child: gImage(p.images.first, width: 78, height: 96, fit: BoxFit.cover, alignment: Alignment.topCenter)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, height: 1.3))),
              GestureDetector(
                onTap: () {
                  s.removeLine(l);
                  toast(context, 'Removed from bag');
                },
                child: const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.close_rounded, size: 18, color: GColors.muted)),
              ),
            ]),
            const SizedBox(height: 4),
            Text('${l.color} · ${l.size}', style: const TextStyle(fontSize: 12, color: GColors.muted)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text(money(p.price * l.qty), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5))),
              QtyStepper(value: l.qty, max: p.stock, min: 0, onChanged: (v) => s.setQty(l, v)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class SumRow extends StatelessWidget {
  final String a, b;
  final bool bold;
  const SumRow(this.a, this.b, {super.key, this.bold = false});
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(a, style: TextStyle(fontSize: bold ? 16 : 13.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: bold ? GColors.ink : GColors.body))),
        Text(b, style: TextStyle(fontSize: bold ? 17 : 13.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w700)),
      ]);
}
