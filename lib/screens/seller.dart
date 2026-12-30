import '../pic.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data.dart';
import '../design.dart';
import '../theme.dart';
import '../widgets.dart';

/// Seller side of the marketplace: apply as a boutique, and a dashboard demo.
/// Nothing is sent yet (no backend); the dashboard uses sample numbers.
class SellerHubScreen extends StatefulWidget {
  final int start;
  const SellerHubScreen({super.key, this.start = 0});
  @override
  State<SellerHubScreen> createState() => _SellerHubScreenState();
}

class _SellerHubScreenState extends State<SellerHubScreen> {
  late int _tab = widget.start;
  ({String shop, String city, String phone})? _applied;

  void _go(int i) {
    if (i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GColors.bg,
        appBar: plainBar(context, 'Seller hub'),
        body: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: _Segmented(labels: const ['Apply', 'Dashboard'], index: _tab, onTap: _go)),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.easeOutCubic,
              layoutBuilder: (cur, _) => cur ?? const SizedBox(),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: Offset(_tab == 1 ? .08 : -.08, 0), end: Offset.zero).animate(a), child: c),
              ),
              child: _tab == 0
                  ? _ApplyPane(key: const ValueKey('apply'), applied: _applied, onApplied: (a) => setState(() => _applied = a), onDashboard: () => _go(1))
                  : _Dashboard(key: const ValueKey('dash'), shopName: _applied?.shop),
            ),
          ),
        ]),
      );
}

/// Two-option switch with a white pill that slides under the chosen label.
class _Segmented extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;
  const _Segmented({required this.labels, required this.index, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(kMinimal ? 16 : 10)),
        child: LayoutBuilder(builder: (_, c) {
          final w = c.maxWidth / labels.length;
          return Stack(children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutBack,
              left: index * w,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kMinimal ? 12 : 8), boxShadow: GColors.softShadow(.08)),
              ),
            ),
            Row(children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 250),
                        style: TextStyle(fontFamily: DefaultTextStyle.of(context).style.fontFamily, fontSize: 13.5, fontWeight: FontWeight.w700, color: i == index ? GColors.burgundy : GColors.muted),
                        child: Text(labels[i]),
                      ),
                    ),
                  ),
                ),
            ]),
          ]);
        }),
      );
}

class _ApplyPane extends StatefulWidget {
  final ({String shop, String city, String phone})? applied;
  final ValueChanged<({String shop, String city, String phone})> onApplied;
  final VoidCallback onDashboard;
  const _ApplyPane({super.key, required this.applied, required this.onApplied, required this.onDashboard});
  @override
  State<_ApplyPane> createState() => _ApplyPaneState();
}

class _ApplyPaneState extends State<_ApplyPane> {
  static const _cats = ['Unstitched', 'Ready to Wear', 'Luxury Pret', 'Formal', 'Modest', 'Western', 'Accessories'];
  final _form = GlobalKey<FormState>();
  final _shop = TextEditingController(), _owner = TextEditingController(), _phone = TextEditingController(), _fee = TextEditingController();
  String _city = cities.first;
  final Set<String> _picked = {};
  bool _catsError = false;

  @override
  void dispose() {
    for (final c in [_shop, _owner, _phone, _fee]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final ok = _form.currentState!.validate();
    setState(() => _catsError = _picked.isEmpty);
    if (!ok || _picked.isEmpty) return;
    HapticFeedback.mediumImpact();
    widget.onApplied((shop: _shop.text.trim(), city: _city, phone: _phone.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.applied;
    if (a != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(color: GColors.blush, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, size: 52, color: GColors.burgundy),
            ).animate().scale(begin: const Offset(.4, .4), duration: 550.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 18),
            const Text('Application ready', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)).reveal(1),
            const SizedBox(height: 6),
            Text('${a.shop} from ${a.city}. When the backend is live this goes to the Gulsera team, who call ${a.phone}.',
                    textAlign: TextAlign.center, style: const TextStyle(color: GColors.muted, fontSize: 13.5, height: 1.4))
                .reveal(2),
            const SizedBox(height: 20),
            AppButton('Open seller dashboard', expand: false, onTap: widget.onDashboard).reveal(3),
            const SizedBox(height: 10),
            const Text('Nothing was sent. This is a demo.', style: TextStyle(color: GColors.muted, fontSize: 11.5)),
          ]),
        ),
      );
    }
    InputDecoration dec(String hint) => InputDecoration(hintText: hint);
    Widget label(String t) => Padding(padding: const EdgeInsets.only(bottom: 6, top: 12), child: Text(t, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)));
    return Form(
      key: _form,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), physics: const BouncingScrollPhysics(), children: [
        label('Boutique name'),
        TextFormField(controller: _shop, decoration: dec('e.g. Noor Atelier'), validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your boutique name' : null).reveal(1),
        label('Your name'),
        TextFormField(controller: _owner, decoration: dec('Full name'), textCapitalization: TextCapitalization.words, validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null).reveal(2),
        label('Phone or WhatsApp'),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: dec('03xx xxxxxxx'),
          validator: (v) => RegExp(r'^(\+92|0)3\d{9}$').hasMatch((v ?? '').replaceAll(RegExp(r'[\s-]'), '')) ? null : 'Use a mobile number like 0300 1234567',
        ).reveal(3),
        label('City'),
        DropdownButtonFormField<String>(
          initialValue: _city,
          items: [for (final c in cities) DropdownMenuItem(value: c, child: Text(c))],
          onChanged: (v) => setState(() => _city = v ?? _city),
        ).reveal(4),
        label('What do you sell?'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in _cats)
            Pressable(
              onTap: () => setState(() {
                _picked.contains(c) ? _picked.remove(c) : _picked.add(c);
                _catsError = false;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: _picked.contains(c) ? GColors.burgundy : Colors.white,
                  borderRadius: BorderRadius.circular(kMinimal ? 30 : 6),
                  border: Border.all(color: _picked.contains(c) ? GColors.burgundy : GColors.border),
                ),
                child: Text(c, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _picked.contains(c) ? Colors.white : GColors.ink)),
              ),
            ),
        ]).reveal(5),
        if (_catsError) const Padding(padding: EdgeInsets.only(top: 6), child: Text('Pick at least one', style: TextStyle(color: GColors.red, fontSize: 12))),
        label('Delivery charge in your city (PKR)'),
        TextFormField(controller: _fee, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: dec('200')).reveal(6),
        const SizedBox(height: 22),
        AppButton('Send application', onTap: _submit).reveal(7),
        const SizedBox(height: 10),
        const Center(child: Text('Demo only. Nothing is sent yet.', style: TextStyle(color: GColors.muted, fontSize: 11.5))),
      ]),
    );
  }
}

/// Dashboard demo for one boutique (sample numbers, real pieces from the catalogue).
class _Dashboard extends StatefulWidget {
  final String? shopName;
  const _Dashboard({super.key, this.shopName});
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  static const _week = [('Mon', 9200), ('Tue', 14400), ('Wed', 6800), ('Thu', 17600), ('Fri', 12000), ('Sat', 22400), ('Sun', 14000)];
  static const _steps = ['New', 'Packed', 'Shipped', 'Delivered'];
  static final _orders = [('GS-2041', 'Karachi', 2, 9200), ('GS-2038', 'Hyderabad', 1, 4400), ('GS-2035', 'Lahore', 3, 13600), ('GS-2029', 'Karachi', 1, 4800)];
  final _status = <String, int>{'GS-2041': 0, 'GS-2038': 1, 'GS-2035': 2, 'GS-2029': 3};
  final _live = <String, bool>{};
  late final Seller _seller = sellers.first;
  late final Map<String, int?> _rates = Map.of(_seller.delivery.rates);

  Color _stColor(int i) => const [Color(0xFF8A5A00), Color(0xFF2747A8), Color(0xFF6B2FA8), Color(0xFF15803D)][i];
  Color _stBg(int i) => const [Color(0xFFFFF1D6), Color(0xFFE6EEFF), Color(0xFFF3E8FF), Color(0xFFE3F5EA)][i];

  @override
  Widget build(BuildContext context) {
    final mine = products.where((p) => p.seller == _seller.slug).toList();
    bool live(Product p) => _live[p.id] ?? p.inStock;
    final max = _week.map((w) => w.$2).reduce((a, b) => a > b ? a : b);
    final total = _week.fold(0, (a, w) => a + w.$2);
    Widget box({required Widget child, EdgeInsets padding = const EdgeInsets.all(14)}) => Container(
          padding: padding,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kMinimal ? 18 : 12), border: Border.all(color: GColors.border)),
          child: child,
        );
    Widget kpi(String l, String v, [String? note]) => Expanded(
          child: box(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l, style: const TextStyle(fontSize: 11, color: GColors.muted)),
              const SizedBox(height: 3),
              FittedBox(child: Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
              if (note != null) Text(note, style: const TextStyle(fontSize: 10, color: GColors.green)),
            ]),
          ),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), physics: const BouncingScrollPhysics(), children: [
      Text('Sample numbers and pieces for ${widget.shopName ?? _seller.name}.', style: const TextStyle(fontSize: 11.5, color: GColors.muted)),
      const SizedBox(height: 10),
      Row(children: [
        kpi('Orders this week', '18', '+4 on last week'),
        const SizedBox(width: 8),
        kpi('Sales this week', money(total), '+12%'),
        const SizedBox(width: 8),
        kpi('Live pieces', '${mine.where(live).length} of ${mine.length}'),
      ]).reveal(1),
      const SizedBox(height: 12),
      box(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Sales by day (PKR)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (final (i, (d, v)) in _week.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Text('${(v / 1000).toStringAsFixed(1)}k', style: const TextStyle(fontSize: 9, color: GColors.muted)),
                      const SizedBox(height: 4),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: v / max),
                        duration: Duration(milliseconds: 700 + i * 80),
                        curve: Curves.easeOutBack,
                        builder: (_, t, _) => Container(
                          height: (96 * t).clamp(0, 110).toDouble(),
                          decoration: BoxDecoration(color: v == max ? GColors.burgundy : GColors.rose, borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4))),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(d, style: const TextStyle(fontSize: 10, color: GColors.muted)),
                    ]),
                  ),
                ),
            ]),
          ),
        ]),
      ).reveal(2),
      const SectionHeader('Orders', subtitle: 'Tap a status to move it on', padding: EdgeInsets.fromLTRB(4, 22, 4, 10)),
      for (final (i, (id, city, n, t)) in _orders.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: box(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(id, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  Text('$city · $n item${n > 1 ? 's' : ''} · ${money(t)}', style: const TextStyle(fontSize: 11.5, color: GColors.muted)),
                ]),
              ),
              Pressable(
                onTap: () => setState(() => _status[id] = (_status[id]! + 1) % _steps.length),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: _stBg(_status[id]!), borderRadius: BorderRadius.circular(30)),
                  child: Text(_steps[_status[id]!], style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _stColor(_status[id]!))),
                ),
              ),
            ]),
          ).reveal(3 + i),
        ),
      const SectionHeader('My pieces', subtitle: 'Turn off to hide from the shop', padding: EdgeInsets.fromLTRB(4, 14, 4, 10)),
      for (final (i, p) in mine.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: box(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(10), child: gImage(p.images.first, width: 50, height: 60, fit: BoxFit.cover)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  Text('${money(p.price)} · ${p.inStock ? '${p.stock} in stock' : 'Out of stock'}', style: const TextStyle(fontSize: 11.5, color: GColors.muted)),
                ]),
              ),
              Switch(
                value: live(p),
                activeThumbColor: Colors.white,
                activeTrackColor: GColors.burgundy,
                onChanged: (v) {
                  setState(() => _live[p.id] = v);
                  toast(context, v ? 'Shown in shop' : 'Hidden from shop');
                },
              ),
            ]),
          ).reveal(7 + i),
        ),
      const SectionHeader('Delivery rates', subtitle: 'Shoppers see these per city', padding: EdgeInsets.fromLTRB(4, 14, 4, 10)),
      box(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(children: [
          for (final c in _rates.keys)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Expanded(child: Text(c, style: const TextStyle(fontSize: 13.5))),
                SizedBox(
                  width: 110,
                  child: TextFormField(
                    initialValue: '${_rates[c] ?? ''}',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.right,
                    decoration: const InputDecoration(prefixText: 'PKR ', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                    onFieldSubmitted: (v) {
                      _rates[c] = int.tryParse(v);
                      toast(context, 'Delivery rate saved');
                    },
                  ),
                ),
              ]),
            ),
        ]),
      ).reveal(10),
    ]);
  }
}
