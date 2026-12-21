import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/laptop.dart';
import 'services/payment_validation.dart';
import 'services/cart_service.dart';
import 'services/user_preferences.dart';
import 'widgets/laptop_image.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final Laptop? laptop;

  /// When checking out from the cart: one order document is created per
  /// laptop and the cart is cleared after a successful order.
  final List<Laptop> cartLaptops;
  final String name;
  final String image;
  final String price;
  final String brand;
  final String ram;
  final String storage;
  final String condition;

  const OrderConfirmationScreen({
    super.key,
    this.laptop,
    this.cartLaptops = const [],
    this.name = 'MacBook Air',
    this.image = 'assets/images/L1.jpg',
    this.price = 'Rs. 145,000',
    this.brand = 'Apple',
    this.ram = '8GB',
    this.storage = '256GB SSD',
    this.condition = 'Used - Excellent',
  });

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _walletController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardExpiryController = TextEditingController();
  final TextEditingController _cardCvvController = TextEditingController();
  final TextEditingController _bankAccountController = TextEditingController();

  String _selectedPaymentMethod = 'Cash on Delivery / Pay on Meetup';
  bool _isSubmitting = false;

  static const Color navy = Color(0xFF173B63);

  String get _name => _isCart
      ? '${widget.cartLaptops.first.name}'
            '${widget.cartLaptops.length > 1 ? ' + ${widget.cartLaptops.length - 1} more' : ''}'
      : (widget.laptop?.name ?? widget.name);
  String get _image => _isCart
      ? widget.cartLaptops.first.image
      : (widget.laptop?.image ?? widget.image);
  String get _price =>
      _isCart ? _totalPrice : (widget.laptop?.price ?? widget.price);
  String get _brand => widget.laptop?.brand ?? widget.brand;
  String get _ram => widget.laptop?.ram ?? widget.ram;
  String get _storage => widget.laptop?.storage ?? widget.storage;
  String get _condition => widget.laptop?.condition ?? widget.condition;
  bool get _isCart => widget.cartLaptops.isNotEmpty;
  int get _cartSubtotal => CartLogic.subtotal(widget.cartLaptops);
  String get _totalPrice =>
      _isCart ? CartLogic.formatRs(_cartSubtotal) : _price;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final savedName = await UserPreferences.getUserName();
    final user = FirebaseAuth.instance.currentUser;
    if (mounted) {
      setState(() {
        if (savedName.isNotEmpty && savedName != 'Jane Doe') {
          _nameController.text = savedName;
        } else if (user?.displayName != null && user!.displayName!.isNotEmpty) {
          _nameController.text = user.displayName!;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _walletController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _bankAccountController.dispose();
    super.dispose();
  }

  bool get _isWallet => PaymentValidation.isWallet(_selectedPaymentMethod);
  bool get _isCard => _selectedPaymentMethod == 'Debit / Credit Card';
  bool get _isBank => _selectedPaymentMethod == 'Bank Transfer';

  String get _paymentStatus =>
      PaymentValidation.paymentStatusFor(_selectedPaymentMethod);

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final buyerName = _nameController.text.trim();
      final buyerPhone = _phoneController.text.trim();
      final buyerCity = _cityController.text.trim();
      final buyerAddress = _addressController.text.trim();
      final currentUser = FirebaseAuth.instance.currentUser;

      // Create one order document per laptop (single buy or cart).
      final items = _isCart ? widget.cartLaptops : <Laptop?>[widget.laptop];
      String firstOrderId = '';
      for (final item in items) {
        final orderRef = await FirebaseFirestore.instance
            .collection('orders')
            .add({
              'laptopId': item?.id ?? '',
              'laptopName': item?.name ?? _name,
              'laptopPrice': item?.price ?? _price,
              'laptopImage': item?.image ?? _image,
              'brand': item?.brand ?? _brand,
              'sellerUserId': item?.userId ?? '',
              'sellerEmail': item?.sellerEmail ?? '',
              'buyerUserId': currentUser?.uid ?? 'guest',
              'buyerEmail': currentUser?.email ?? '',
              'buyerName': buyerName,
              'buyerPhone': buyerPhone,
              'buyerCity': buyerCity,
              'buyerAddress': buyerAddress,
              'paymentMethod': _selectedPaymentMethod,
              'paymentStatus': _paymentStatus,
              // Wallet/bank account the buyer paid from (never full card details).
              if (_isWallet)
                'paymentAccount': PaymentValidation.normalizeMobile(
                  _walletController.text,
                ),
              if (_isBank) 'paymentAccount': _bankAccountController.text.trim(),
              // Only the last 4 digits are stored; full number and CVV never
              // leave this screen.
              if (_isCard)
                'cardLast4': PaymentValidation.cardLast4(
                  _cardNumberController.text,
                ),
              'status': 'Confirmed',
              'createdAt': FieldValue.serverTimestamp(),
            });
        if (firstOrderId.isEmpty) firstOrderId = orderRef.id;
      }
      if (_isCart) await CartStore.clear();

      if (mounted) {
        _showSuccessDialog(firstOrderId, buyerName, buyerPhone, buyerAddress);
      }
    } catch (e) {
      debugPrint('Error placing order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSuccessDialog(
    String orderId,
    String name,
    String phone,
    String address,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFECFDF5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF10B981),
                size: 50,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Order Placed Successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: navy,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thank you, $name! Your order for "$_name" has been confirmed.',
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order ID: ${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length).toUpperCase()}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Phone: $phone',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(
                    'Delivery Address: $address, ${_cityController.text}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(
                    'Payment: $_selectedPaymentMethod ($_paymentStatus)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF059669),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'The seller will contact you shortly to dispatch your shipment.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'Back to Store',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          title: const Text(
            'Checkout & Shipping',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
      body: _isSubmitting
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: navy),
                  SizedBox(height: 16),
                  Text(
                    'Placing your order...',
                    style: TextStyle(fontWeight: FontWeight.bold, color: navy),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 75,
                        height: 75,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF173B63), Color(0xFF24476A)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33173B63),
                              blurRadius: 12,
                              offset: Offset(0, 5),
                            ),
                          ],
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text(
                        'Complete Your Purchase',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Center(
                      child: Text(
                        'Please fill in your delivery address and contact information below.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Product Summary Card
                    Card(
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.all(6),
                              child: LaptopImageWidget(
                                imagePath: _image,
                                imageBytes: widget.laptop?.imageBytes,
                                fit: BoxFit.contain,
                                iconSize: 40,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: navy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$_brand • $_ram RAM • $_storage',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _price,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF059669),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Shipping & Delivery Details',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Buyer Full Name
                    _buildTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      icon: Icons.person_outline_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Buyer Phone Number
                    _buildTextField(
                      controller: _phoneController,
                      label: 'Phone / WhatsApp Number',
                      hint: 'e.g. 0300-1234567',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your phone number';
                        }
                        if (val.trim().length < 10) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // City Name
                    _buildTextField(
                      controller: _cityController,
                      label: 'City',
                      hint: 'e.g. Islamabad, Lahore, Karachi',
                      icon: Icons.location_city_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your city';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Full Delivery Address
                    _buildTextField(
                      controller: _addressController,
                      label: 'Complete Shipping Address',
                      hint: 'House/Apartment #, Street, Sector, Area',
                      icon: Icons.home_outlined,
                      maxLines: 2,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your delivery address';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          _paymentOptionTile(
                            title: 'Cash on Delivery / Pay on Meetup',
                            subtitle:
                                'Check the laptop first, then pay cash in hand',
                            icon: Icons.payments_outlined,
                            value: 'Cash on Delivery / Pay on Meetup',
                          ),
                          const Divider(height: 1),
                          _paymentOptionTile(
                            title: 'JazzCash',
                            subtitle: 'Pay via JazzCash mobile account',
                            icon: Icons.account_balance_wallet_outlined,
                            value: 'JazzCash',
                          ),
                          if (_selectedPaymentMethod == 'JazzCash')
                            _paymentDetailField(
                              controller: _walletController,
                              label: 'JazzCash Mobile Number',
                              hint: '03xxxxxxxxx',
                              icon: Icons.phone_android_rounded,
                              keyboardType: TextInputType.phone,
                              validator: _walletValidator,
                            ),
                          const Divider(height: 1),
                          _paymentOptionTile(
                            title: 'EasyPaisa',
                            subtitle: 'Pay via EasyPaisa mobile account',
                            icon: Icons.account_balance_wallet_outlined,
                            value: 'EasyPaisa',
                          ),
                          if (_selectedPaymentMethod == 'EasyPaisa')
                            _paymentDetailField(
                              controller: _walletController,
                              label: 'EasyPaisa Mobile Number',
                              hint: '03xxxxxxxxx',
                              icon: Icons.phone_android_rounded,
                              keyboardType: TextInputType.phone,
                              validator: _walletValidator,
                            ),
                          const Divider(height: 1),
                          _paymentOptionTile(
                            title: 'Debit / Credit Card',
                            subtitle:
                                'Demo card payment — no real money is charged',
                            icon: Icons.credit_card_rounded,
                            value: 'Debit / Credit Card',
                          ),
                          if (_isCard) ...[
                            _paymentDetailField(
                              controller: _cardNumberController,
                              label: 'Card Number (Demo)',
                              hint: '4242 4242 4242 4242',
                              icon: Icons.credit_card_rounded,
                              keyboardType: TextInputType.number,
                              inputFormatters: [_CardNumberFormatter()],
                              validator: (val) {
                                if (!PaymentValidation.isValidCardNumber(
                                  val ?? '',
                                )) {
                                  return 'Enter a valid card number';
                                }
                                return null;
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _cardExpiryController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [_ExpiryFormatter()],
                                      validator: (val) {
                                        if (!PaymentValidation.isValidExpiry(
                                          val ?? '',
                                        )) {
                                          return 'Use a future MM/YY';
                                        }
                                        return null;
                                      },
                                      decoration: _paymentFieldDecoration(
                                        'Expiry (MM/YY)',
                                        '12/28',
                                        Icons.calendar_month_outlined,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _cardCvvController,
                                      keyboardType: TextInputType.number,
                                      obscureText: true,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(3),
                                      ],
                                      validator: (val) {
                                        if (!PaymentValidation.isValidCvv(
                                          val ?? '',
                                        )) {
                                          return '3-digit CVV';
                                        }
                                        return null;
                                      },
                                      decoration: _paymentFieldDecoration(
                                        'CVV',
                                        '123',
                                        Icons.lock_outline_rounded,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                              child: Text(
                                'Demo/test payment only — no real charge. '
                                'Only the last 4 digits are saved with your order.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                          const Divider(height: 1),
                          _paymentOptionTile(
                            title: 'Bank Transfer',
                            subtitle: 'Direct online bank account transfer',
                            icon: Icons.account_balance_outlined,
                            value: 'Bank Transfer',
                          ),
                          if (_isBank)
                            _paymentDetailField(
                              controller: _bankAccountController,
                              label: 'Your Bank Account / IBAN',
                              hint: 'Account number you transferred from',
                              icon: Icons.account_balance_outlined,
                              validator: (val) {
                                if (val == null || val.trim().length < 8) {
                                  return 'Enter the account number you paid from';
                                }
                                return null;
                              },
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Safety tips for buyers
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFF59E0B)),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: Color(0xFFD97706),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Stay Safe — Laptop Hub Tips',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF92400E),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            '• Meet the seller in a public place.\n'
                            '• Check the laptop properly before paying.\n'
                            '• Never pay in advance to an unknown seller.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.5,
                              color: Color(0xFF78350F),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          if (_isCart)
                            for (final item in widget.cartLaptops)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: OrderSummaryRow(
                                  title: item.name,
                                  amount: item.price,
                                ),
                              ),
                          OrderSummaryRow(
                            title: _isCart ? 'Subtotal' : 'Product Price',
                            amount: _totalPrice,
                          ),
                          const Divider(height: 20),
                          const OrderSummaryRow(
                            title: 'Delivery Charges',
                            amount: 'Free Delivery',
                          ),
                          const Divider(height: 20),
                          OrderSummaryRow(
                            title: 'Total Payable',
                            amount: _totalPrice,
                            bold: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF173B63), Color(0xFF24476A)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x29173B63),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: _placeOrder,
                          icon: const Icon(
                            Icons.check_circle_rounded,
                            size: 22,
                          ),
                          label: const Text(
                            'Confirm & Place Order',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: navy),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: navy, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  String? _walletValidator(String? val) {
    if (!PaymentValidation.isValidPakistaniMobile(val ?? '')) {
      return 'Enter a valid mobile number like 03001234567';
    }
    return null;
  }

  InputDecoration _paymentFieldDecoration(
    String label,
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: navy),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: navy, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  Widget _paymentDetailField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        decoration: _paymentFieldDecoration(label, hint, icon),
      ),
    );
  }

  Widget _paymentOptionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _selectedPaymentMethod == value;
    return RadioGroup<String>(
      groupValue: _selectedPaymentMethod,
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedPaymentMethod = val;
          });
        }
      },
      child: RadioListTile<String>(
        value: value,
        activeColor: navy,
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? navy : Colors.black87,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        secondary: Icon(icon, color: isSelected ? navy : Colors.grey),
      ),
    );
  }
}

/// Formats card input as groups of four digits while typing.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = PaymentValidation.formatCardNumber(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formats expiry input as MM/YY while typing.
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = PaymentValidation.formatExpiry(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class OrderSummaryRow extends StatelessWidget {
  final String title;
  final String amount;
  final bool bold;

  const OrderSummaryRow({
    super.key,
    required this.title,
    required this.amount,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            amount,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: bold ? const Color(0xFF173B63) : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
