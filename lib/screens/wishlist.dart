import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shell.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = context.watch<Store>().wishedProducts;
    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        const SliverToBoxAdapter(child: BrandHeader(canGoBack: true, title: 'Wishlist')),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No saved items',
              message: 'Tap the heart on any product to save it here.',
              actionLabel: 'Browse',
              onAction: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                MainShell.goTab(0);
              },
            ),
          )
        else ...[
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ProductGrid(items, tag: 'wish'),
        ],
      ]),
    );
  }
}
