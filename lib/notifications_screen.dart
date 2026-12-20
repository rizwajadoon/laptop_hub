import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'models/order_record.dart';
import 'services/marketplace_logic.dart';
import 'widgets/order_card.dart';

/// Order updates for the signed-in user: orders they placed and orders
/// received on their own listings, newest first.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const Color navy = Color(0xFF173B63);

  Stream<List<OrderRecord>> _ordersFor(String field, String uid) {
    return FirebaseFirestore.instance
        .collection('orders')
        .where(field, isEqualTo: uid)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => OrderRecord.fromMap(d.data(), id: d.id)).toList());
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: laptopHubAppBar('Notifications'),
      body: user == null
          ? _empty(
              'Log in to see notifications',
              'Order updates for your purchases and listings will appear here.',
            )
          : StreamBuilder<List<OrderRecord>>(
              stream: _ordersFor('buyerUserId', user.uid),
              builder: (context, buyerSnap) {
                return StreamBuilder<List<OrderRecord>>(
                  stream: _ordersFor('sellerUserId', user.uid),
                  builder: (context, sellerSnap) {
                    if (buyerSnap.connectionState ==
                            ConnectionState.waiting &&
                        sellerSnap.connectionState ==
                            ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: navy),
                      );
                    }
                    if (buyerSnap.hasError || sellerSnap.hasError) {
                      return _empty(
                        'Could not load notifications',
                        '${buyerSnap.error ?? sellerSnap.error}',
                      );
                    }
                    final items = <({OrderRecord order, String heading})>[
                      for (final o in buyerSnap.data ?? const <OrderRecord>[])
                        (
                          order: o,
                          heading: MarketplaceLogic.isCancelled(o.status)
                              ? 'Your order was cancelled'
                              : 'Your order: ${o.status}'
                        ),
                      for (final o in sellerSnap.data ?? const <OrderRecord>[])
                        (
                          order: o,
                          heading: MarketplaceLogic.isCancelled(o.status)
                              ? 'Order on your listing was cancelled'
                              : 'New order on your listing${o.buyerName.isEmpty ? '' : ' from ${o.buyerName}'} (${o.status})'
                        ),
                    ]..sort((a, b) =>
                        (b.order.createdAt ?? DateTime(2000))
                            .compareTo(a.order.createdAt ?? DateTime(2000)));
                    if (items.isEmpty) {
                      return _empty(
                        'No notifications yet',
                        'Order updates will appear here when you buy or sell a laptop.',
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (context, index) => OrderCard(
                        order: items[index].order,
                        heading: items[index].heading,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _empty(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_none_rounded,
                size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
