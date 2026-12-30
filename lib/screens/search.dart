import '../pic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'explore.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _c = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go(String q) {
    q = q.trim();
    if (q.isEmpty) return;
    context.read<Store>().addRecent(q);
    push(context, ExploreScreen(query: q));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final q = _q.trim().toLowerCase();
    final hits = q.length < 2
        ? <Product>[]
        : products.where((p) => '${p.name} ${p.fabric} ${p.shop.name} ${p.colors.map((c) => c.name).join(' ')}'.toLowerCase().contains(q)).take(8).toList();
    final catHits = q.length < 2 ? <Category>[] : categories.where((c) => c.name.toLowerCase().contains(q) || c.subs.any((x) => x.name.toLowerCase().contains(q))).toList();

    return Scaffold(
      backgroundColor: GColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 6),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
              Expanded(
                child: SearchBox(
                  controller: _c,
                  autofocus: true,
                  hint: 'Search kurtis, lawn, abayas…',
                  onChanged: (v) => setState(() => _q = v),
                  onSubmitted: _go,
                  trailing: _q.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => setState(() {
                            _c.clear();
                            _q = '';
                          }),
                        ),
                ),
              ),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
              if (q.length < 2) ...[
                if (s.recentSearches.isNotEmpty) ...[
                  Row(children: [
                    const Expanded(child: Text('Recent', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                    TextButton(onPressed: s.clearRecent, child: const Text('Clear', style: TextStyle(color: GColors.pink))),
                  ]),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final r in s.recentSearches)
                      ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 16),
                        label: Text(r),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: GColors.border),
                        shape: const StadiumBorder(),
                        onPressed: () => _go(r),
                      ),
                  ]),
                  const SizedBox(height: 20),
                ],
                const Text('Popular', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final t in ['Lawn', 'Kurti', 'Abaya', 'Embroidered', 'Co-ord', 'Chiffon', 'Unstitched', 'Burgundy'])
                    ActionChip(
                      label: Text(t),
                      backgroundColor: GColors.blush,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      labelStyle: const TextStyle(color: GColors.burgundy, fontWeight: FontWeight.w600),
                      onPressed: () => _go(t),
                    ),
                ]),
              ] else ...[
                for (final c in catHits)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: gImage(c.image, width: 44, height: 44, fit: BoxFit.cover)),
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Category'),
                    onTap: () => push(context, ExploreScreen(category: c.slug)),
                  ),
                for (final p in hits)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: gImage(p.images.first, width: 44, height: 52, fit: BoxFit.cover)),
                    title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(money(p.price), style: const TextStyle(color: GColors.pink, fontWeight: FontWeight.w700)),
                    onTap: () => openProduct(context, p, tag: 'search'),
                  ),
                if (hits.isEmpty && catHits.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: 40), child: EmptyState(icon: Icons.search_off_rounded, title: 'No matches', message: 'Try another word.'))
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AppButton('See all results for "${_q.trim()}"', outline: true, onTap: () => _go(_q)),
                  ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
