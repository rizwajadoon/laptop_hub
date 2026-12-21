import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'cart_screen.dart';
import 'chat_screen.dart';
import 'login_screen.dart';
import 'models/laptop.dart';
import 'models/laptop_repository.dart';
import 'services/cart_service.dart';
import 'services/marketplace_logic.dart';
import 'widgets/laptop_image.dart';
import 'widgets/favourite_heart_button.dart';
import 'widgets/reviews_section.dart';
import 'order_confirmation_screen.dart';
import 'add_product_screen.dart';

class LaptopDetailsScreen extends StatelessWidget {
  final Laptop laptop;

  const LaptopDetailsScreen({super.key, required this.laptop});

  static const Color navy = Color(0xFF173B63);

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete Laptop'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${laptop.name}"?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && laptop.id != null) {
      try {
        await LaptopRepository.deleteLaptop(laptop.id!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${laptop.name} deleted successfully.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete laptop: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final isOwner =
        currentUid != null &&
        laptop.userId != null &&
        laptop.userId == currentUid;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          centerTitle: true,
          elevation: 6,
          shadowColor: const Color(0x40000000),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0D1B2A),
                  Color(0xFF173B63),
                  Color(0xFF1B263B),
                ],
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
            laptop.name,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          actions: [
            LaptopFavouriteButton(laptop: laptop),
            if (laptop.id != null && isOwner) ...[
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                tooltip: 'Edit Product',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddProductScreen(laptopToEdit: laptop),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.white,
                ),
                tooltip: 'Delete Product',
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Explore Laptop Specifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'View details of our featured laptops.',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            LaptopDetailCard(laptop: laptop),
          ],
        ),
      ),
    );
  }
}

class LaptopDetailCard extends StatelessWidget {
  final Laptop laptop;

  const LaptopDetailCard({super.key, required this.laptop});

  static const Color navy = Color(0xFF173B63);

  Future<void> _copyToClipboard(
    BuildContext context,
    String text,
    String message,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message), backgroundColor: navy));
    }
  }

  /// Real share sheet (WhatsApp, etc. selectable) with the live app link.
  /// Clipboard copy is only a fallback if sharing fails/is unavailable.
  Future<void> _shareListing(BuildContext context) async {
    final text =
        '${laptop.name} — ${laptop.price} on Laptop Hub\n'
        '${laptop.specs} • ${laptop.condition}\n'
        'View it here: https://laptop-766b8.web.app';
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: text, subject: '${laptop.name} on Laptop Hub'),
      );
      if (result.status == ShareResultStatus.unavailable && context.mounted) {
        await _copyToClipboard(
          context,
          text,
          'Sharing is not available here. Listing copied — paste it anywhere to share.',
        );
      }
    } catch (_) {
      if (context.mounted) {
        await _copyToClipboard(
          context,
          text,
          'Could not open the share sheet. Listing copied — paste it anywhere to share.',
        );
      }
    }
  }

  void _snack(BuildContext context, String message, [Color color = navy]) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  Future<void> _openChat(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _snack(context, 'Please log in to chat with the seller.', Colors.orange);
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    // Featured/seed listings have no seller account: chat with the
    // Laptop Hub seller inbox instead of dead-ending.
    final sellerId = (laptop.userId?.trim().isNotEmpty ?? false)
        ? laptop.userId!.trim()
        : 'laptop_hub_seller';
    if (sellerId == user.uid) {
      _snack(context, 'This is your own listing.', Colors.orange);
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          laptop: laptop,
          buyerId: user.uid,
          sellerId: sellerId,
          buyerEmail: user.email,
          sellerEmail: (laptop.sellerEmail?.trim().isNotEmpty ?? false)
              ? laptop.sellerEmail
              : 'Laptop Hub Seller',
        ),
      ),
    );
  }

  Future<void> _launch(
    BuildContext context,
    Uri uri, {
    required String fallbackCopy,
    required String fallbackMessage,
  }) async {
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
    if (!launched && context.mounted) {
      await _copyToClipboard(context, fallbackCopy, fallbackMessage);
    }
  }

  Future<void> _emailSeller(BuildContext context) async {
    final email = laptop.sellerEmail?.trim() ?? '';
    if (email.isEmpty) return;
    await _launch(
      context,
      Uri(
        scheme: 'mailto',
        path: email,
        queryParameters: {
          'subject': 'Enquiry about ${laptop.name} on Laptop Hub',
          'body':
              'Assalam o Alaikum, I am interested in your ${laptop.name} '
              '(${laptop.price}) listed on Laptop Hub. Is it still available?',
        },
      ),
      fallbackCopy: email,
      fallbackMessage: 'Could not open email app. Seller email copied — $email',
    );
  }

  Future<void> _contactSeller(BuildContext context, String channel) async {
    final phone = laptop.sellerPhone?.trim() ?? '';
    final international = MarketplaceLogic.toInternationalPkPhone(phone);
    if (international != null) {
      if (channel == 'Call') {
        await _launch(
          context,
          Uri(scheme: 'tel', path: '+$international'),
          fallbackCopy: phone,
          fallbackMessage:
              'Could not start the call. Seller number copied — $phone',
        );
      } else {
        await _launch(
          context,
          Uri.parse(
            'https://wa.me/$international?text='
            '${Uri.encodeComponent('Assalam o Alaikum, I am interested in your ${laptop.name} (${laptop.price}) listed on Laptop Hub. Is it still available?')}',
          ),
          fallbackCopy: phone,
          fallbackMessage:
              'Could not open WhatsApp. Seller number copied — $phone',
        );
      }
      return;
    }
    await _showNoPhoneDialog(context);
  }

  void _placeOrder(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(laptop: laptop),
      ),
    );
  }

  /// Call/WhatsApp on a listing with no seller phone: explain clearly and
  /// offer working alternatives instead of a dead-end message.
  Future<void> _showNoPhoneDialog(BuildContext context) async {
    final email = laptop.sellerEmail?.trim() ?? '';
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.phone_disabled_outlined, color: navy),
            SizedBox(width: 8),
            Expanded(child: Text('Seller phone not listed')),
          ],
        ),
        content: const Text(
          'Seller phone is not listed for this featured listing, so calling '
          'and WhatsApp are not available. You can still chat with the '
          'seller here, email them, or place an order and the seller will '
          'contact you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          if (email.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'email'),
              child: const Text('Email seller'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'order'),
            child: const Text('Place an order'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, 'chat'),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
            label: const Text('Chat with seller'),
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 'chat':
        await _openChat(context);
      case 'email':
        await _emailSeller(context);
      case 'order':
        _placeOrder(context);
    }
  }

  Future<void> _reportListing(BuildContext context) async {
    const reasons = [
      'Fake or misleading listing',
      'Wrong price or bait pricing',
      'Seller is not responding',
      'Suspected fraud / advance payment demand',
      'Inappropriate content',
      'Other',
    ];
    String selected = reasons.first;
    final detailsController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.flag_outlined, color: Colors.red),
              SizedBox(width: 8),
              Expanded(child: Text('Report Listing')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Why are you reporting this listing?'),
                const SizedBox(height: 8),
                for (final reason in reasons)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected == reason
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: navy,
                    ),
                    title: Text(reason, style: const TextStyle(fontSize: 13.5)),
                    onTap: () => setDialogState(() => selected = reason),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: detailsController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Add details (optional)...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit Report'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'laptopKey': MarketplaceLogic.laptopKey(
          id: laptop.id,
          name: laptop.name,
        ),
        'laptopId': laptop.id ?? '',
        'laptopName': laptop.name,
        'sellerId': laptop.userId ?? '',
        'sellerEmail': laptop.sellerEmail ?? '',
        'reporterId': user?.uid ?? 'guest',
        'reporterEmail': user?.email ?? '',
        'reason': selected,
        'details': detailsController.text.trim(),
        'status': 'Open',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (context.mounted) {
        _snack(
          context,
          'Report submitted. Thank you for keeping Laptop Hub safe.',
          const Color(0xFF059669),
        );
      }
    } catch (e) {
      if (context.mounted) {
        _snack(
          context,
          'Report could not be submitted right now: $e',
          Colors.red,
        );
      }
    }
  }

  Widget _contactButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16, color: navy),
        // Scale down on narrow phones so 'WhatsApp' never overflows its
        // quarter-width button.
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 11),
          side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Laptop Image Display Showcase
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.width > 700 ? 380 : 300,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF0F4F8), Color(0xFFE2E8F0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: LaptopImageWidget(
                        imagePath: laptop.image,
                        imageBytes: laptop.imageBytes,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                        iconSize: 90,
                        label: laptop.brand,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: navy,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        laptop.condition,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    laptop.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: navy,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (laptop.originalPrice != null) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            laptop.originalPrice!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B00),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'FLASH SALE',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        laptop.price,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Divider(height: 28, thickness: 1),

            const Row(
              children: [
                Icon(Icons.tune_rounded, size: 18, color: navy),
                SizedBox(width: 6),
                Text(
                  'Specifications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            _specificationRow('Brand', laptop.brand, Icons.business_rounded),
            _specificationRow('RAM', laptop.ram, Icons.memory_rounded),
            _specificationRow('Storage', laptop.storage, Icons.storage_rounded),
            _specificationRow(
              'Processor',
              laptop.processor,
              Icons.speed_rounded,
            ),
            _specificationRow(
              'Condition',
              laptop.condition,
              Icons.verified_rounded,
            ),

            const SizedBox(height: 14),

            const Row(
              children: [
                Icon(Icons.description_outlined, size: 18, color: navy),
                SizedBox(width: 6),
                Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                laptop.description,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF334155),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Seller contact actions
            if (laptop.sellerEmail != null &&
                laptop.sellerEmail!.trim().isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.storefront_outlined, size: 18, color: navy),
                  const SizedBox(width: 6),
                  Expanded(
                    child: InkWell(
                      onTap: () => _emailSeller(context),
                      child: Text(
                        'Seller: ${laptop.sellerEmail}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: navy,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            if ((laptop.sellerPhone ?? '').trim().isNotEmpty ||
                (laptop.location ?? '').trim().isNotEmpty) ...[
              Row(
                children: [
                  if ((laptop.location ?? '').trim().isNotEmpty) ...[
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: navy,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      laptop.location!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(width: 14),
                  ],
                  if ((laptop.sellerPhone ?? '').trim().isNotEmpty) ...[
                    const Icon(Icons.phone_outlined, size: 16, color: navy),
                    const SizedBox(width: 4),
                    Text(
                      laptop.sellerPhone!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                _contactButton(
                  context,
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Chat',
                  onPressed: () => _openChat(context),
                ),
                const SizedBox(width: 8),
                _contactButton(
                  context,
                  icon: Icons.call_outlined,
                  label: 'Call',
                  onPressed: () => _contactSeller(context, 'Call'),
                ),
                const SizedBox(width: 8),
                _contactButton(
                  context,
                  icon: Icons.message_outlined,
                  label: 'WhatsApp',
                  onPressed: () => _contactSeller(context, 'WhatsApp'),
                ),
                const SizedBox(width: 8),
                _contactButton(
                  context,
                  icon: Icons.share_outlined,
                  label: 'Share',
                  onPressed: () => _shareListing(context),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Add to Cart
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final added = await CartStore.add(laptop);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        added
                            ? '${laptop.name} added to cart.'
                            : '${laptop.name} is already in your cart.',
                      ),
                      backgroundColor: navy,
                      action: SnackBarAction(
                        label: 'View Cart',
                        textColor: Colors.white,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CartScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
                label: const Text(
                  'Add to Cart',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: navy,
                  side: const BorderSide(color: navy, width: 1.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Place Order Gradient Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF173B63), Color(0xFF24476A)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x29173B63),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _placeOrder(context),
                  icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                  label: const Text(
                    'Place Order Now',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _reportListing(context),
                icon: const Icon(
                  Icons.flag_outlined,
                  size: 17,
                  color: Colors.red,
                ),
                label: const Text(
                  'Report Listing',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),

            const Divider(height: 28, thickness: 1),

            ReviewsSection(laptop: laptop),
          ],
        ),
      ),
    );
  }

  static Widget _specificationRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: navy),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const Spacer(),
            Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
