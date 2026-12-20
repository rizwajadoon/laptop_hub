import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'models/order_record.dart';
import 'widgets/order_card.dart';

/// Orders placed by the signed-in buyer, newest first.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  static const Color navy = Color(0xFF173B63);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: laptopHubAppBar('My Orders'),
      body: user == null
          ? _empty(
              Icons.shopping_bag_outlined,
              'Log in to see your orders',
              'Guest orders are not linked to an account. '
                  'Log in and your orders will appear here.',
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('buyerUserId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: navy),
                  );
                }
                if (snapshot.hasError) {
                  return _empty(
                    Icons.error_outline_rounded,
                    'Could not load orders',
                    '${snapshot.error}',
                  );
                }
                final orders = (snapshot.data?.docs ?? [])
                    .map((d) => OrderRecord.fromMap(d.data(), id: d.id))
                    .toList()
                  ..sort((a, b) => (b.createdAt ?? DateTime(2000))
                      .compareTo(a.createdAt ?? DateTime(2000)));
                if (orders.isEmpty) {
                  return _empty(
                    Icons.shopping_bag_outlined,
                    'No orders yet',
                    'When you buy a laptop, your order will appear here.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) => OrderCard(
                    order: orders[index],
                    showTimeline: true,
                    onCancel: () => _cancelOrder(context, orders[index]),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _cancelOrder(BuildContext context, OrderRecord order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: Text(
          'Cancel your order for "${order.laptopName}"?\n\n'
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Order'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id)
          .update({
        'status': 'Cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order cancelled.'),
            backgroundColor: Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order could not be cancelled: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _empty(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey),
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
