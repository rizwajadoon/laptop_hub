import 'package:flutter/material.dart';

import 'models/laptop.dart';
import 'models/laptop_repository.dart';
import 'order_confirmation_screen.dart';
import 'services/cart_service.dart';
import 'widgets/laptop_image.dart';
import 'widgets/order_card.dart';

/// Shopping cart: saved laptops, remove, totals and checkout into the
/// existing order/payment flow. Guests can use the cart too.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color navy = Color(0xFF173B63);
  static const Color teal = Color(0xFF14B8A6);

  @override
  void initState() {
    super.initState();
    CartStore.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: laptopHubAppBar('My Cart'),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: CartStore.keys,
        builder: (context, keys, _) {
          if (keys.isEmpty) return _empty(context);
          return StreamBuilder<List<Laptop>>(
            stream: LaptopRepository.getLaptopsStream(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: navy),
                );
              }
              if (snap.hasError) {
                return _message(
                  Icons.error_outline_rounded,
                  'Could not load cart',
                  '${snap.error}',
                );
              }
              final byKey = {
                for (final l in snap.data ?? const <Laptop>[])
                  CartLogic.keyFor(l): l,
              };
              final items = [
                for (final k in keys)
                  if (byKey[k] != null) byKey[k]!,
              ];
              if (items.isEmpty) return _empty(context);
              final subtotal = CartLogic.subtotal(items);
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: items.length,
                      itemBuilder: (context, index) => _itemCard(items[index]),
                    ),
                  ),
                  _summaryBar(context, items, subtotal),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _itemCard(Laptop laptop) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: SizedBox(
          width: 64,
          height: 48,
          child: LaptopImageWidget(
            imagePath: laptop.image,
            imageBytes: laptop.imageBytes,
            fit: BoxFit.contain,
            label: laptop.brand,
          ),
        ),
        title: Text(
          laptop.name,
          style: const TextStyle(fontWeight: FontWeight.bold, color: navy),
        ),
        subtitle: Text(
          '${laptop.brand} • ${laptop.ram} • ${laptop.storage}\n${laptop.price}',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete_rounded, color: Colors.red),
          tooltip: 'Remove from cart',
          onPressed: () async {
            await CartStore.remove(CartLogic.keyFor(laptop));
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${laptop.name} removed from cart.'),
                  backgroundColor: navy,
                ),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _summaryBar(BuildContext context, List<Laptop> items, int subtotal) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row(
            'Subtotal (${items.length} item${items.length == 1 ? '' : 's'})',
            CartLogic.formatRs(subtotal),
          ),
          const SizedBox(height: 4),
          _row('Delivery', 'Free Delivery'),
          const Divider(height: 16),
          _row('Total', CartLogic.formatRs(subtotal), bold: true),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OrderConfirmationScreen(cartLaptops: items),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_cart_checkout_rounded),
              label: const Text(
                'Checkout',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            color: navy,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 13,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
            color: bold ? const Color(0xFF059669) : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _empty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 12),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add a laptop to your cart and it will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.laptop_mac_rounded),
              label: const Text('Browse Laptops'),
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(IconData icon, String title, String subtitle) {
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
}

/// Cart icon with live item-count badge for the Home header.
class CartIconButton extends StatefulWidget {
  const CartIconButton({super.key});

  @override
  State<CartIconButton> createState() => _CartIconButtonState();
}

class _CartIconButtonState extends State<CartIconButton> {
  @override
  void initState() {
    super.initState();
    CartStore.load();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: CartStore.keys,
      builder: (context, keys, _) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white,
                  size: 19,
                ),
                tooltip: 'My Cart',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
              if (keys.isNotEmpty)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    constraints: const BoxConstraints(minWidth: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Text(
                      keys.length > 99 ? '99+' : '${keys.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
