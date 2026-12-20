import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'models/laptop.dart';
import 'models/laptop_repository.dart';
import 'services/marketplace_logic.dart';
import 'services/storage_service.dart';
import 'widgets/laptop_image.dart';

class AddProductScreen extends StatefulWidget {
  final Laptop? laptopToEdit;

  const AddProductScreen({
    super.key,
    this.laptopToEdit,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _ramController = TextEditingController();
  final TextEditingController _storageController = TextEditingController();
  final TextEditingController _conditionController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  String _selectedCategory = 'Business';
  bool _isFlashSale = false;
  bool _isSaving = false;

  final List<String> _categories = [
    'Business',
    'MacBooks',
    'Gaming Laptops',
    'Refurbished',
  ];

  Uint8List? _selectedImageBytes;
  String? _existingImageUrl;

  bool get _isEditing => widget.laptopToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final item = widget.laptopToEdit!;
      _nameController.text = item.name;
      _brandController.text = item.brand;
      _priceController.text = item.price.replaceAll('Rs.', '').trim();
      _ramController.text = item.ram;
      _storageController.text = item.storage;
      _conditionController.text = item.condition;
      _phoneController.text = item.sellerPhone ?? '';
      _cityController.text = item.location ?? '';
      _selectedCategory = _categories.contains(item.category)
          ? item.category
          : _categories.first;
      _isFlashSale = item.isFlash;
      _selectedImageBytes = item.imageBytes;
      _existingImageUrl = item.image;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _ramController.dispose();
    _storageController.dispose();
    _conditionController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    if (!_isEditing && (currentUserId == null || currentUserId.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Guests cannot create listings. Please log in first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final nameText = _nameController.text.trim();
      final brandText = _brandController.text.trim();
      final rawPrice = _priceController.text.trim();
      final priceText = rawPrice.startsWith('Rs') ? rawPrice : 'Rs. $rawPrice';
      final ramText = _ramController.text.trim();
      final storageText = _storageController.text.trim();
      final conditionText = _conditionController.text.trim();

      String imagePath = _existingImageUrl ?? 'assets/images/L1.jpg';

      if (_selectedImageBytes != null) {
        try {
          final fileName =
              '${DateTime.now().millisecondsSinceEpoch}_${nameText.replaceAll(RegExp(r'\s+'), '_')}';
          final uploadedUrl = await StorageService.uploadLaptopImage(
            _selectedImageBytes!,
            fileName,
          );
          if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
            imagePath = uploadedUrl;
          } else {
            imagePath =
                'data:image/jpeg;base64,${base64Encode(_selectedImageBytes!)}';
          }
        } catch (storageErr) {
          debugPrint('Firebase Storage Upload Warning: $storageErr');
          imagePath =
              'data:image/jpeg;base64,${base64Encode(_selectedImageBytes!)}';
        }
      }

      // Preserve original userId on editing, or set currentUser.uid on creation
      final ownerUserId =
          widget.laptopToEdit?.userId ?? currentUserId;
      final currentUserEmail = FirebaseAuth.instance.currentUser?.email;

      final laptopData = Laptop(
        id: widget.laptopToEdit?.id,
        userId: ownerUserId,
        sellerEmail: widget.laptopToEdit?.sellerEmail ?? currentUserEmail,
        sellerPhone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        location: _cityController.text.trim().isEmpty
            ? null
            : _cityController.text.trim(),
        name: nameText,
        brand: brandText,
        price: priceText,
        ram: ramText,
        storage: storageText,
        condition: conditionText,
        specs: '$ramText | $storageText',
        processor: widget.laptopToEdit?.processor ?? 'Intel Core i7',
        category: _selectedCategory,
        isFlash: _isFlashSale,
        badge: _isFlashSale ? 'FLASH' : 'New Listing',
        image: imagePath,
        imageBytes: _selectedImageBytes,
        description: widget.laptopToEdit?.description ??
            '$nameText by $brandText featuring $ramText RAM and $storageText storage in $conditionText condition.',
      );

      if (_isEditing) {
        await LaptopRepository.updateLaptop(laptopData);
      } else {
        await LaptopRepository.addLaptop(laptopData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? '${laptopData.name} updated successfully!'
                  : '${laptopData.name} added successfully!',
            ),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
        Navigator.pop(context, laptopData);
      }
    } catch (e) {
      debugPrint('Error saving laptop: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save laptop: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleText = _isEditing ? 'Edit Product' : 'Add Product';
    final headingText =
        _isEditing ? 'Update Laptop Listing' : 'Sell Your Laptop';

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
                  Color(0xFF1B263B)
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
            titleText,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
      body: _isSaving
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Color(0xFF173B63),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Saving product details to Firestore...',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B63),
                    ),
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
                    Text(
                      headingText,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF173B63),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Enter your laptop details below to reach thousands of buyers.',
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                    const SizedBox(height: 20),

                    // Photo Upload Box Showcase with Preview
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                const Color(0xFF173B63).withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _selectedImageBytes != null ||
                                (_existingImageUrl != null &&
                                    _existingImageUrl!.isNotEmpty)
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  LaptopImageWidget(
                                    imagePath: _existingImageUrl ?? '',
                                    imageBytes: _selectedImageBytes,
                                    fit: BoxFit.cover,
                                  ),
                                  Container(
                                    color: Colors.black26,
                                    child: const Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.edit_rounded,
                                              color: Colors.white, size: 18),
                                          SizedBox(width: 6),
                                          Text(
                                            'Tap to Change Image',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF173B63),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.add_a_photo_rounded,
                                        size: 30,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Tap to Upload Laptop Images',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF173B63),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    ProductTextField(
                      controller: _nameController,
                      label: 'Laptop Name',
                      hint: 'e.g. MacBook Air M2',
                      icon: Icons.laptop_mac_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter laptop name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _brandController,
                      label: 'Brand',
                      hint: 'e.g. Apple, Dell, HP, Lenovo',
                      icon: Icons.business_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter brand';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _priceController,
                      label: 'Price (Rs.)',
                      hint: 'e.g. 145000',
                      icon: Icons.payments_rounded,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter price';
                        }
                        final cleaned =
                            value.trim().replaceAll(RegExp(r'[^0-9.]'), '');
                        final price = double.tryParse(cleaned);
                        if (price == null || price <= 0) {
                          return 'Please enter a valid positive number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _ramController,
                      label: 'RAM',
                      hint: 'e.g. 8GB or 16GB',
                      icon: Icons.memory_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter RAM';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _storageController,
                      label: 'Storage',
                      hint: 'e.g. 256GB SSD',
                      icon: Icons.storage_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter storage';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _conditionController,
                      label: 'Condition',
                      hint: 'e.g. New / Used - Good / Excellent',
                      icon: Icons.verified_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter condition';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _phoneController,
                      label: 'Your Phone Number (optional)',
                      hint: 'e.g. 03001234567 — buyers can call/WhatsApp you',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return null;
                        if (!MarketplaceLogic.isValidPakistaniMobile(text)) {
                          return 'Enter a valid mobile number like 03001234567';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ProductTextField(
                      controller: _cityController,
                      label: 'City (optional)',
                      hint: 'e.g. Lahore, Karachi, Islamabad',
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 16),

                    // Category Selection
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 5,
                              height: 14,
                              decoration: BoxDecoration(
                                color: const Color(0xFF173B63),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Category',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF173B63),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0A173B63),
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              isExpanded: true,
                              icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Color(0xFF173B63)),
                              items: _categories.map((cat) {
                                return DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(
                                    cat,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF173B63),
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedCategory = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Flash Sale Checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _isFlashSale,
                          activeColor: const Color(0xFF173B63),
                          onChanged: (val) {
                            setState(() {
                              _isFlashSale = val ?? false;
                            });
                          },
                        ),
                        const Text(
                          'Feature as Flash Sale',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xFF173B63),
                          ),
                        ),
                      ],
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
                          onPressed: _submitProduct,
                          icon: Icon(
                            _isEditing
                                ? Icons.save_rounded
                                : Icons.add_circle_rounded,
                            size: 22,
                          ),
                          label: Text(
                            _isEditing
                                ? 'Save Product Listing'
                                : 'Add Product Listing',
                            style: const TextStyle(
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
                  ],
                ),
              ),
            ),
    );
  }
}

class ProductTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const ProductTextField({
    super.key,
    this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 5,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF173B63),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF173B63),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A173B63),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 13,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF3FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF173B63),
                  size: 20,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF173B63),
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Colors.red, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Colors.red, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
