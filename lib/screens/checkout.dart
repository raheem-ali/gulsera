import '../pic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../design.dart';
import 'arobix.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'bag.dart';
import 'orders.dart';

/// Same steps as the website checkout: address, payment (cash or card on
/// delivery), summary with each shop's delivery charge for the city.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final Store s = context.read<Store>();
  late final _name = TextEditingController(text: s.savedAddress?.name);
  late final _phone = TextEditingController(text: s.savedAddress?.phone);
  late final _line = TextEditingController(text: s.savedAddress?.line);
  final _notes = TextEditingController();
  late String _city = s.city;
  String _pay = 'cod';

  @override
  void dispose() {
    for (final c in [_name, _phone, _line, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _place() {
    if (!_form.currentState!.validate()) return;
    final o = s.placeOrder(
      Address(name: _name.text.trim(), phone: _phone.text.trim(), city: _city, line: _line.text.trim(), notes: _notes.text.trim()),
      _pay,
    );
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => kArobix ? ArobixOrderDone(o) : OrderDoneScreen(o)), (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<Store>();
    final del = st.deliveryFor(_city);
    final blocked = del.values.any((q) => q == null);
    final fee = del.values.fold<int>(0, (a, q) => a + (q?.fee ?? 0));

    InputDecoration deco(String label, IconData icon) => InputDecoration(labelText: label, prefixIcon: Icon(icon, color: GColors.muted));

    return Scaffold(
      backgroundColor: GColors.bg,
      body: Form(
        key: _form,
        child: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
          const SliverToBoxAdapter(child: BrandHeader(canGoBack: true, title: 'Checkout')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverList.list(children: [
              const _Step(1, 'Delivery address'),
              _Card(Column(children: [
                TextFormField(controller: _name, textCapitalization: TextCapitalization.words, decoration: deco('Full name', Icons.person_outline_rounded), validator: (v) => (v ?? '').trim().length < 2 ? 'Enter your name' : null),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: deco('Phone (03xx xxxxxxx)', Icons.phone_outlined),
                  validator: (v) => RegExp(r'^(\+92|0)3\d{9}$').hasMatch((v ?? '').replaceAll(RegExp(r'[\s-]'), '')) ? null : 'Enter a valid Pakistani mobile number',
                ),
                const SizedBox(height: 12),
                Pressable(
                  onTap: () async {
                    final c = await pickCity(context, setStore: false);
                    if (c != null) setState(() => _city = c);
                  },
                  child: InputDecorator(
                    decoration: deco('City', Icons.location_city_outlined).copyWith(suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded)),
                    child: Text(_city, style: const TextStyle(fontSize: 15)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _line, maxLines: 2, decoration: deco('House, street, area', Icons.home_outlined), validator: (v) => (v ?? '').trim().length < 6 ? 'Enter your full address' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _notes, decoration: deco('Notes for the shop (optional)', Icons.edit_note_rounded)),
              ])),
              const _Step(2, 'Payment'),
              _Card(Column(children: [
                _PayOption('Cash on delivery', 'Pay when your order arrives.', Icons.payments_outlined, _pay == 'cod', () => setState(() => _pay = 'cod')),
                const SizedBox(height: 10),
                _PayOption('Card on delivery', 'Pay by card to the courier.', Icons.credit_card_rounded, _pay == 'card_on_delivery', () => setState(() => _pay = 'card_on_delivery')),
              ])),
              const _Step(3, 'Order summary'),
              _Card(Column(children: [
                for (final e in st.bySeller.entries) ...[
                  Row(children: [
                    Expanded(child: Text(e.key.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                    Text(
                      del[e.key] == null ? 'No delivery to $_city' : del[e.key]!.fee == 0 ? 'Free delivery' : 'Delivery ${money(del[e.key]!.fee)}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: del[e.key] == null ? GColors.red : GColors.green),
                    ),
                  ]),
                  for (final l in e.value)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(children: [
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: gImage(l.product.images.first, width: 40, height: 48, fit: BoxFit.cover)),
                        const SizedBox(width: 10),
                        Expanded(child: Text('${l.product.name}\n${l.color} · ${l.size} · x${l.qty}', style: const TextStyle(fontSize: 12.5, height: 1.35))),
                        Text(money(l.product.price * l.qty), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  const SizedBox(height: 14),
                ],
                const Divider(height: 1),
                const SizedBox(height: 12),
                SumRow('Subtotal', money(st.subtotal)),
                const SizedBox(height: 8),
                SumRow('Delivery', blocked ? '—' : fee == 0 ? 'Free' : money(fee)),
                const SizedBox(height: 12),
                SumRow('Total', money(st.subtotal + fee), bold: true),
              ])),
              const SizedBox(height: 18),
              if (blocked)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('A shop in your bag does not deliver to this city.', style: TextStyle(color: GColors.red, fontSize: 13)),
                ),
              AppButton('Place order · ${money(st.subtotal + fee)}', onTap: blocked || st.cart.isEmpty ? null : _place),
              const SizedBox(height: 10),
              const Text('Each shop confirms your order by phone before sending it.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: GColors.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int n;
  final String t;
  const _Step(this.n, this.t);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
        child: Row(children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(color: GColors.burgundy, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text('$n', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          const SizedBox(width: 10),
          Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
      );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card(this.child);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.border)),
        child: child,
      );
}

class _PayOption extends StatelessWidget {
  final String title, sub;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;
  const _PayOption(this.title, this.sub, this.icon, this.on, this.onTap);
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: on ? GColors.blush : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: on ? GColors.pink : GColors.border, width: on ? 1.5 : 1)),
          child: Row(children: [
            Icon(icon, color: on ? GColors.pink : GColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(sub, style: const TextStyle(fontSize: 12, color: GColors.muted)),
              ]),
            ),
            Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: on ? GColors.pink : GColors.muted),
          ]),
        ),
      );
}

class OrderDoneScreen extends StatelessWidget {
  final Order o;
  const OrderDoneScreen(this.o, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GColors.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(gradient: GColors.pinkGradient, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 52),
              ).reveal(),
              const SizedBox(height: 22),
              Text('Order placed!', style: serif(28, color: GColors.burgundy)).reveal(1),
              const SizedBox(height: 8),
              Text('Order ${o.id} · ${money(o.total)}\n${o.payment == 'cod' ? 'Cash on delivery' : 'Card on delivery'}',
                      textAlign: TextAlign.center, style: const TextStyle(color: GColors.body, height: 1.5))
                  .reveal(2),
              const SizedBox(height: 8),
              const Text('The shops will call you to confirm.', textAlign: TextAlign.center, style: TextStyle(color: GColors.muted, fontSize: 13)).reveal(3),
              const Spacer(),
              AppButton('View my orders', outline: true, onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const OrdersScreen()))),
              const SizedBox(height: 12),
              AppButton('Continue shopping', onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                MainShell.goTab(0);
              }),
            ]),
          ),
        ),
      );
}
