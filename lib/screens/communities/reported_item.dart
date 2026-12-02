import 'package:flutter/material.dart';

/// Whether an item was lost by someone, or found by someone.
enum ItemStatus { lost, found }

/// Category of an item. Each category knows its own label and icon.
enum ItemCategory {
  wallets('Wallets', Icons.account_balance_wallet_outlined),
  phones('Phones', Icons.smartphone_rounded),
  keys('Keys', Icons.vpn_key_outlined),
  bags('Bags', Icons.shopping_bag_outlined),
  accessories('Accessories', Icons.category_outlined),
  tech('Tech', Icons.power_outlined);

  final String label;
  final IconData icon;

  const ItemCategory(this.label, this.icon);
}

/// One lost or found item reported inside a community.
class ReportedItem {
  final String id;
  final String title;
  final ItemCategory category;
  final String location;
  final DateTime reportedAt;
  final ItemStatus status;
  final String? description;
  final String? contactName;
  final String? contactPhone;

  const ReportedItem({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.reportedAt,
    required this.status,
    this.description,
    this.contactName,
    this.contactPhone,
  });

  String get subtitle => '${category.label} · $location';

  String get timeAgo {
    final diff = DateTime.now().difference(reportedAt);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}
