import 'package:flutter/material.dart';
import '../models/order_record.dart';
import '../services/marketplace_logic.dart';
import 'laptop_image.dart';

/// Shared order summary card used by My Orders and Notifications.
class OrderCard extends StatelessWidget {
  final OrderRecord order;
  final String? heading;

  /// Shows the status timeline and (when cancellable) a Cancel button.
  final bool showTimeline;
  final VoidCallback? onCancel;

  const OrderCard({
    super.key,
    required this.order,
    this.heading,
    this.showTimeline = false,
    this.onCancel,
  });

  static const Color navy = Color(0xFF173B63);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(5),
              child: LaptopImageWidget(
                imagePath: order.laptopImage,
                fit: BoxFit.contain,
                iconSize: 32,
                label: order.laptopName,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (heading != null) ...[
                    Text(
                      heading!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF059669),
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    order.laptopName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${order.laptopPrice}  •  Order ${order.shortId}'
                    '${order.formattedDate.isEmpty ? '' : '  •  ${order.formattedDate}'}',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Payment: ${order.paymentMethod}'
                    '${order.cardLast4 == null ? '' : ' •••• ${order.cardLast4}'}'
                    ' (${order.paymentStatus})',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: MarketplaceLogic.isCancelled(order.status)
                          ? const Color(0xFFFEF2F2)
                          : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: MarketplaceLogic.isCancelled(order.status)
                            ? const Color(0xFFFECACA)
                            : const Color(0xFFA7F3D0),
                      ),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: MarketplaceLogic.isCancelled(order.status)
                            ? Colors.red
                            : const Color(0xFF059669),
                      ),
                    ),
                  ),
                  if (showTimeline) ...[
                    const SizedBox(height: 12),
                    _OrderTimeline(status: order.status),
                    if (onCancel != null &&
                        MarketplaceLogic.isCancellable(order.status)) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(Icons.cancel_outlined,
                              size: 17, color: Colors.red),
                          label: const Text('Cancel Order',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFFECACA), width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placed → Confirmed → Shipped → Delivered progress timeline.
class _OrderTimeline extends StatelessWidget {
  final String status;

  const _OrderTimeline({required this.status});

  @override
  Widget build(BuildContext context) {
    if (MarketplaceLogic.isCancelled(status)) {
      return const Row(
        children: [
          Icon(Icons.cancel_rounded, size: 18, color: Colors.red),
          SizedBox(width: 6),
          Text('This order was cancelled.',
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.red)),
        ],
      );
    }
    final current = MarketplaceLogic.orderStatusStep(status);
    return Row(
      children: [
        for (var i = 0; i < MarketplaceLogic.orderSteps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(bottom: 16),
                color: i <= current
                    ? const Color(0xFF14B8A6)
                    : const Color(0xFFE2E8F0),
              ),
            ),
          Column(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: i <= current
                    ? const Color(0xFF14B8A6)
                    : const Color(0xFFE2E8F0),
                child: Icon(
                  i < current
                      ? Icons.check_rounded
                      : i == current
                          ? Icons.radio_button_checked_rounded
                          : Icons.circle_outlined,
                  size: 13,
                  color: i <= current ? Colors.white : Colors.grey,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                MarketplaceLogic.orderSteps[i],
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight:
                      i <= current ? FontWeight.bold : FontWeight.normal,
                  color: i <= current ? OrderCard.navy : Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Gradient app bar matching the rest of the app, for simple list screens.
PreferredSizeWidget laptopHubAppBar(String title) {
  return PreferredSize(
    preferredSize: const Size.fromHeight(60),
    child: AppBar(
      centerTitle: true,
      elevation: 6,
      shadowColor: const Color(0x40000000),
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF173B63), Color(0xFF1B263B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    ),
  );
}
