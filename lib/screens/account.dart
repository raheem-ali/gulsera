import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'orders.dart';
import 'seller.dart';
import 'shop.dart';
import 'wishlist.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _web(String path) => launchUrl(Uri.parse('$websiteUrl$path'), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    final a = s.savedAddress;
    return Scaffold(
      backgroundColor: GColors.bg,
      body: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: BrandHeader(
            title: 'Account',
            bottom: Row(children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), shape: BoxShape.circle, border: Border.all(color: GColors.rose, width: 2)),
                alignment: Alignment.center,
                child: a != null && a.name.isNotEmpty ? Text(a.name[0].toUpperCase(), style: serif(24)) : const Icon(Icons.person_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a?.name.isNotEmpty == true ? 'Hi, ${a!.name.split(' ').first}' : 'Welcome to Gulsera', style: serif(21)),
                  const SizedBox(height: 3),
                  Text(a?.phone ?? 'Shop from independent boutiques', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                ]),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(children: [
              _Stat('${s.orders.length}', 'Orders', Icons.receipt_long_outlined, () => push(context, const OrdersScreen())),
              const SizedBox(width: 10),
              _Stat('${s.wishlist.length}', 'Wishlist', Icons.favorite_border_rounded, () => push(context, const WishlistScreen())),
              const SizedBox(width: 10),
              _Stat('${s.bagCount}', 'In bag', Icons.shopping_bag_outlined, null),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: _Group('Shopping', [
            _Item(Icons.receipt_long_outlined, 'My orders', () => push(context, const OrdersScreen())),
            _Item(Icons.favorite_border_rounded, 'Wishlist', () => push(context, const WishlistScreen())),
            _Item(Icons.location_on_outlined, 'Delivery city', () => pickCity(context), trailing: s.city),
            _Item(Icons.storefront_outlined, 'Boutiques', () => push(context, const _ShopsScreen())),
          ]),
        ),
        SliverToBoxAdapter(
          child: _Group('Sell on Gulsera', [
            _Item(Icons.add_business_outlined, 'Become a seller', () => push(context, const SellerHubScreen())),
            _Item(Icons.space_dashboard_outlined, 'Seller dashboard', () => push(context, const SellerHubScreen(start: 1))),
          ]),
        ),
        SliverToBoxAdapter(
          child: _Group('Help', [
            _Item(Icons.info_outline_rounded, 'About us', () => _web('/about-us')),
            _Item(Icons.mail_outline_rounded, 'Contact us', () => _web('/contact-us')),
            _Item(Icons.language_rounded, 'Open website', () => _web('')),
          ]),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
            child: Column(children: [
              const GulseraLogo(height: 26, white: false),
              const SizedBox(height: 6),
              const Text('Version 1.0.0', style: TextStyle(fontSize: 12, color: GColors.muted)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String n, label;
  final IconData icon;
  final VoidCallback? onTap;
  const _Stat(this.n, this.label, this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Pressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: GColors.border)),
            child: Column(children: [
              Icon(icon, color: GColors.burgundy, size: 22),
              const SizedBox(height: 6),
              Text(n, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(fontSize: 11.5, color: GColors.muted)),
            ]),
          ),
        ),
      );
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _Group(this.title, this.items);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: GColors.muted))),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: GColors.border)),
            child: Column(children: [
              for (final (i, w) in items.indexed) ...[if (i > 0) const Divider(height: 1, indent: 56), w],
            ]),
          ),
        ]),
      );
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final String? trailing;
  const _Item(this.icon, this.text, this.onTap, {this.trailing});
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: GColors.blush, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 19, color: GColors.burgundy),
        ),
        title: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (trailing != null) Text(trailing!, style: const TextStyle(color: GColors.muted, fontSize: 13)),
          const Icon(Icons.chevron_right_rounded, color: GColors.muted),
        ]),
      );
}

class _ShopsScreen extends StatelessWidget {
  const _ShopsScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GColors.bg,
        body: CustomScrollView(slivers: [
          const SliverToBoxAdapter(child: BrandHeader(canGoBack: true, title: 'Boutiques')),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.separated(
              itemCount: sellers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => ShopCard(sellers[i]),
            ),
          ),
        ]),
      );
}
