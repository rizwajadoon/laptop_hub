import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'chat_screen.dart';
import 'models/laptop.dart';
import 'models/order_record.dart';
import 'services/marketplace_logic.dart';
import 'widgets/laptop_image.dart';
import 'widgets/order_card.dart';

/// Admin-only dashboard: totals, all listings (delete), all orders
/// (status change), listing reports (delete) and every buyer chat —
/// including featured-listing chats sent to the Laptop Hub seller
/// inbox, which the admin can read and reply to here as the seller.
///
/// Access is gated on the signed-in email matching
/// [MarketplaceLogic.adminEmail]. This is a client-side UI gate; real
/// protection also needs Firestore rules (currently open test-mode).
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const Color navy = Color(0xFF173B63);
  static const Color teal = Color(0xFF14B8A6);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (!MarketplaceLogic.isAdminEmail(user?.email)) {
      return Scaffold(
        appBar: laptopHubAppBar('Admin Dashboard'),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, size: 56, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'Admin access only',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'This dashboard opens only on the Laptop Hub admin login.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F8),
        appBar: laptopHubAppBar('Admin Dashboard'),
        body: Column(
          children: [
            _summaryRow(),
            const TabBar(
              labelColor: navy,
              unselectedLabelColor: Colors.black54,
              indicatorColor: teal,
              tabs: [
                Tab(icon: Icon(Icons.laptop_mac_rounded), text: 'Listings'),
                Tab(icon: Icon(Icons.shopping_bag_rounded), text: 'Orders'),
                Tab(icon: Icon(Icons.flag_rounded), text: 'Reports'),
                Tab(icon: Icon(Icons.chat_bubble_rounded), text: 'Chats'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _listingsTab(),
                  _ordersTab(),
                  _reportsTab(),
                  _chatsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Summary -----------------------------------------------------------

  Widget _summaryRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          _summaryCard('Listings', 'laptops', Icons.laptop_mac_rounded),
          _summaryCard('Orders', 'orders', Icons.shopping_bag_rounded),
          _summaryCard('Reports', 'reports', Icons.flag_rounded),
          _summaryCard('Reviews', 'reviews', Icons.star_rounded),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, String collection, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, color: teal, size: 20),
              const SizedBox(height: 4),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _db.collection(collection).snapshots(),
                builder: (context, snap) {
                  final text = snap.hasError
                      ? '—'
                      : snap.hasData
                      ? '${snap.data!.docs.length}'
                      : '…';
                  return Text(
                    text,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: navy,
                    ),
                  );
                },
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Shared states -----------------------------------------------------

  Widget _state(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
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

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String message,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  void _snack(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  // --- Listings ----------------------------------------------------------

  Widget _listingsTab() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _db.collection('laptops').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: navy));
        }
        if (snap.hasError) {
          return _state(
            Icons.error_outline_rounded,
            'Could not load listings',
            '${snap.error}',
          );
        }
        final docs = snap.data?.docs ?? const [];
        if (docs.isEmpty) {
          return _state(
            Icons.laptop_mac_rounded,
            'No listings yet',
            'Laptops posted by sellers will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final laptop = Laptop.fromMap(doc.data(), id: doc.id);
            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: SizedBox(
                  width: 56,
                  height: 44,
                  child: LaptopImageWidget(
                    imagePath: laptop.image,
                    fit: BoxFit.contain,
                    label: laptop.brand,
                  ),
                ),
                title: Text(
                  laptop.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${laptop.price} • ${laptop.condition}'
                  '${(laptop.sellerEmail ?? '').isEmpty ? '' : '\n${laptop.sellerEmail}'}',
                  style: const TextStyle(fontSize: 12),
                ),
                isThreeLine: (laptop.sellerEmail ?? '').isNotEmpty,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Colors.red),
                  tooltip: 'Delete listing',
                  onPressed: () async {
                    final ok = await _confirm(
                      context,
                      'Delete listing?',
                      '"${laptop.name}" will be removed from Laptop Hub.',
                    );
                    if (!ok) return;
                    try {
                      await doc.reference.delete();
                      if (context.mounted) {
                        _snack(
                          context,
                          'Listing deleted.',
                          const Color(0xFF059669),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        _snack(context, 'Delete failed: $e', Colors.red);
                      }
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Orders ------------------------------------------------------------

  Widget _ordersTab() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _db.collection('orders').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: navy));
        }
        if (snap.hasError) {
          return _state(
            Icons.error_outline_rounded,
            'Could not load orders',
            '${snap.error}',
          );
        }
        final orders =
            (snap.data?.docs ?? const [])
                .map(
                  (d) =>
                      (doc: d, order: OrderRecord.fromMap(d.data(), id: d.id)),
                )
                .toList()
              ..sort(
                (a, b) => (b.order.createdAt ?? DateTime(2000)).compareTo(
                  a.order.createdAt ?? DateTime(2000),
                ),
              );
        if (orders.isEmpty) {
          return _state(
            Icons.shopping_bag_rounded,
            'No orders yet',
            'Customer orders will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final (:doc, :order) = orders[index];
            final status = MarketplaceLogic.orderStatuses.contains(order.status)
                ? order.status
                : 'Placed';
            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.laptopName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          order.laptopPrice,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Order ${order.shortId}'
                      '${order.buyerName.isEmpty ? '' : ' • ${order.buyerName}'}'
                      '${order.formattedDate.isEmpty ? '' : ' • ${order.formattedDate}'}'
                      '\n${order.paymentMethod} • ${order.paymentStatus}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text(
                          'Status: ',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: navy,
                          ),
                        ),
                        DropdownButton<String>(
                          value: status,
                          items: [
                            for (final s in MarketplaceLogic.orderStatuses)
                              DropdownMenuItem(value: s, child: Text(s)),
                          ],
                          onChanged: (value) async {
                            if (value == null || value == order.status) return;
                            try {
                              await doc.reference.update({'status': value});
                              if (context.mounted) {
                                _snack(
                                  context,
                                  'Order ${order.shortId} marked $value.',
                                  const Color(0xFF059669),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                _snack(
                                  context,
                                  'Status update failed: $e',
                                  Colors.red,
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Reports -----------------------------------------------------------

  Widget _reportsTab() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _db.collection('reports').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: navy));
        }
        if (snap.hasError) {
          return _state(
            Icons.error_outline_rounded,
            'Could not load reports',
            '${snap.error}',
          );
        }
        final docs = [...(snap.data?.docs ?? const [])]
          ..sort((a, b) {
            DateTime timeOf(QueryDocumentSnapshot<Map<String, dynamic>> d) {
              final raw = d.data()['createdAt'];
              return raw is Timestamp ? raw.toDate() : DateTime(2000);
            }

            return timeOf(b).compareTo(timeOf(a));
          });
        if (docs.isEmpty) {
          return _state(
            Icons.flag_rounded,
            'No reports',
            'Listing reports from users will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final reason = (data['reason'] ?? 'Report').toString();
            final laptopName = (data['laptopName'] ?? 'Laptop').toString();
            final reporter = (data['reporterEmail'] ?? '').toString();
            final details = (data['details'] ?? '').toString();
            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(Icons.flag_rounded, color: Colors.red),
                title: Text(
                  reason,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '$laptopName'
                  '${reporter.isEmpty ? '' : '\nReported by $reporter'}'
                  '${details.isEmpty ? '' : '\n$details'}',
                  style: const TextStyle(fontSize: 12),
                ),
                isThreeLine: reporter.isNotEmpty || details.isNotEmpty,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Colors.red),
                  tooltip: 'Delete report',
                  onPressed: () async {
                    final ok = await _confirm(
                      context,
                      'Delete report?',
                      'This report about "$laptopName" will be removed.',
                    );
                    if (!ok) return;
                    try {
                      await doc.reference.delete();
                      if (context.mounted) {
                        _snack(
                          context,
                          'Report deleted.',
                          const Color(0xFF059669),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        _snack(context, 'Delete failed: $e', Colors.red);
                      }
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Chats -------------------------------------------------------------

  String _chatTimeLabel(dynamic raw) {
    if (raw is! Timestamp) return '';
    final date = raw.toDate();
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day}/${date.month}/${date.year} $hour:$minute $suffix';
  }

  /// Every conversation in the app, newest first. Featured-listing chats
  /// (sellerId `laptop_hub_seller`) have no seller account, so this tab
  /// is where the admin reads and replies to them as the seller.
  Widget _chatsTab() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _db.collection('chats').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: navy));
        }
        if (snap.hasError) {
          return _state(
            Icons.error_outline_rounded,
            'Could not load chats',
            '${snap.error}',
          );
        }
        final docs = [...(snap.data?.docs ?? const [])]
          ..sort((a, b) {
            DateTime timeOf(QueryDocumentSnapshot<Map<String, dynamic>> d) {
              final raw = d.data()['lastAt'];
              return raw is Timestamp ? raw.toDate() : DateTime(2000);
            }

            return timeOf(b).compareTo(timeOf(a));
          });
        if (docs.isEmpty) {
          return _state(
            Icons.chat_bubble_outline_rounded,
            'No chats yet',
            'Buyer messages, including featured-listing enquiries, '
                'will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final buyerName = (data['buyerName'] ?? '').toString().trim();
            final buyerEmail = (data['buyerEmail'] ?? '').toString().trim();
            final buyerLabel = buyerName.isNotEmpty
                ? buyerName
                : buyerEmail.isNotEmpty
                ? buyerEmail
                : 'Laptop Hub user';
            final laptopName = (data['laptopName'] ?? 'Laptop').toString();
            final lastMessage = (data['lastMessage'] ?? '').toString();
            final timeLabel = _chatTimeLabel(data['lastAt']);
            final isFeatured =
                data['sellerId'] == MarketplaceLogic.featuredSellerId;
            final waitingReply = data['lastSenderId'] == data['buyerId'];
            final laptop = Laptop(
              id: (data['laptopId'] ?? '').toString().isEmpty
                  ? null
                  : data['laptopId'].toString(),
              userId: data['sellerId']?.toString(),
              sellerEmail: data['sellerEmail']?.toString(),
              name: laptopName,
              specs: '',
              price: (data['laptopPrice'] ?? '').toString(),
              image: (data['laptopImage'] ?? 'assets/images/L1.jpg').toString(),
              brand: '',
              ram: '',
              storage: '',
              processor: '',
              condition: '',
              category: '',
              description: '',
            );
            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: navy,
                  child: Icon(Icons.person_rounded, color: Colors.white),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        buyerLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (waitingReply)
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: teal,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                subtitle: Text(
                  '$laptopName'
                  '${isFeatured ? ' • Featured listing' : ''}'
                  '${buyerName.isNotEmpty && buyerEmail.isNotEmpty ? '\n$buyerEmail' : ''}'
                  '${lastMessage.isEmpty ? '' : '\n$lastMessage'}'
                  '${timeLabel.isEmpty ? '' : '\n$timeLabel'}',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                isThreeLine: true,
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.grey,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      laptop: laptop,
                      buyerId: (data['buyerId'] ?? '').toString(),
                      sellerId: (data['sellerId'] ?? '').toString(),
                      buyerEmail: data['buyerEmail']?.toString(),
                      sellerEmail: data['sellerEmail']?.toString(),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
