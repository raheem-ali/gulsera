import '../pic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

String fmtDate(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<Store>().orders;
    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(slivers: [
        const SliverToBoxAdapter(child: BrandHeader(canGoBack: true, title: 'My orders')),
        if (orders.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', message: 'Your orders will show here.', actionLabel: 'Start shopping', onAction: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              MainShell.goTab(0);
            }),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.separated(
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _OrderCard(orders[i]),
            ),
          ),
      ]),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order o;
  const _OrderCard(this.o);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: GColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(o.id, style: const TextStyle(fontWeight: FontWeight.w800))),
            const Pill('Placed', GColors.amber),
          ]),
          const SizedBox(height: 2),
          Text('${fmtDate(o.createdAt)} · ${o.payment == 'cod' ? 'Cash on delivery' : 'Card on delivery'}', style: const TextStyle(fontSize: 12, color: GColors.muted)),
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: o.lines.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final p = products.where((x) => x.id == o.lines[i].productId).firstOrNull;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: p == null ? Container(width: 52, color: GColors.ivory) : gImage(p.images.first, width: 52, height: 64, fit: BoxFit.cover),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text('${o.lines.fold(0, (a, l) => a + l.qty)} items to ${o.address.city}', style: const TextStyle(fontSize: 12.5, color: GColors.body))),
            Text(money(o.total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ]),
        ]),
      );
}
