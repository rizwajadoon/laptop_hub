import 'dart:typed_data';

class Laptop {
  final String name;
  final String specs;
  final String? originalPrice;
  final String price;
  final String image;
  final Uint8List? imageBytes;
  final String brand;
  final String ram;
  final String storage;
  final String processor;
  final String condition;
  final String category;
  final bool isFlash;
  final String? badge;
  final String description;

  const Laptop({
    required this.name,
    required this.specs,
    this.originalPrice,
    required this.price,
    required this.image,
    this.imageBytes,
    required this.brand,
    required this.ram,
    required this.storage,
    required this.processor,
    required this.condition,
    required this.category,
    this.isFlash = false,
    this.badge,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specs': specs,
      'originalPrice': originalPrice,
      'price': price,
      'image': image,
      'brand': brand,
      'ram': ram,
      'storage': storage,
      'processor': processor,
      'condition': condition,
      'category': category,
      'isFlash': isFlash ? 'true' : 'false',
      'badge': badge,
      'description': description,
    };
  }

  factory Laptop.fromMap(Map<String, dynamic> map) {
    return Laptop(
      name: map['name'] ?? '',
      specs: map['specs'] ?? '',
      originalPrice: map['originalPrice'],
      price: map['price'] ?? '',
      image: map['image'] ?? 'assets/images/L1.jpg',
      brand: map['brand'] ?? '',
      ram: map['ram'] ?? '',
      storage: map['storage'] ?? '',
      processor: map['processor'] ?? '',
      condition: map['condition'] ?? '',
      category: map['category'] ?? '',
      isFlash: map['isFlash'] == 'true' || map['isFlash'] == true,
      badge: map['badge'],
      description: map['description'] ?? '',
    );
  }
}
