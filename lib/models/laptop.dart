import 'dart:typed_data';

class Laptop {
  final String? id;
  final String? userId;
  final String? sellerEmail;
  final String? sellerPhone;
  final String? location;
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
    this.id,
    this.userId,
    this.sellerEmail,
    this.sellerPhone,
    this.location,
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
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      if (sellerEmail != null) 'sellerEmail': sellerEmail,
      'email': sellerEmail ?? '',
      if (sellerPhone != null && sellerPhone!.isNotEmpty)
        'sellerPhone': sellerPhone,
      if (location != null && location!.isNotEmpty) 'location': location,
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
      'isFlash': isFlash,
      'badge': badge,
      'description': description,
    };
  }

  factory Laptop.fromMap(Map<String, dynamic> map, {String? id}) {
    return Laptop(
      id: id ?? map['id'],
      userId: map['userId'],
      sellerEmail: map['sellerEmail'] ?? map['email'] ?? map['emaik'],
      sellerPhone: map['sellerPhone'] ?? map['phone'],
      location: map['location'] ?? map['city'],
      name: map['name'] ?? '',
      specs: specsFromMap(map),
      originalPrice: map['originalPrice'],
      price: map['price'] ?? '',
      image: map['image'] ?? 'assets/images/L1.jpg',
      brand: map['brand'] ?? '',
      ram: map['ram'] ?? '',
      storage: map['storage'] ?? '',
      processor: map['processor'] ?? '',
      condition: map['condition'] ?? '',
      category: map['category'] ?? '',
      isFlash: map['isFlash'] == true || map['isFlash'] == 'true',
      badge: map['badge'],
      description: map['description'] ?? '',
    );
  }

  static String specsFromMap(Map<String, dynamic> map) {
    if (map['specs'] != null && map['specs'].toString().isNotEmpty) {
      return map['specs'].toString();
    }
    final ram = map['ram'] ?? '';
    final storage = map['storage'] ?? '';
    if (ram.isNotEmpty && storage.isNotEmpty) {
      return '$ram RAM | $storage SSD';
    }
    return ram.isNotEmpty ? ram : storage;
  }

  Laptop copyWith({
    String? id,
    String? userId,
    String? sellerEmail,
    String? sellerPhone,
    String? location,
    String? name,
    String? specs,
    String? originalPrice,
    String? price,
    String? image,
    Uint8List? imageBytes,
    String? brand,
    String? ram,
    String? storage,
    String? processor,
    String? condition,
    String? category,
    bool? isFlash,
    String? badge,
    String? description,
  }) {
    return Laptop(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sellerEmail: sellerEmail ?? this.sellerEmail,
      sellerPhone: sellerPhone ?? this.sellerPhone,
      location: location ?? this.location,
      name: name ?? this.name,
      specs: specs ?? this.specs,
      originalPrice: originalPrice ?? this.originalPrice,
      price: price ?? this.price,
      image: image ?? this.image,
      imageBytes: imageBytes ?? this.imageBytes,
      brand: brand ?? this.brand,
      ram: ram ?? this.ram,
      storage: storage ?? this.storage,
      processor: processor ?? this.processor,
      condition: condition ?? this.condition,
      category: category ?? this.category,
      isFlash: isFlash ?? this.isFlash,
      badge: badge ?? this.badge,
      description: description ?? this.description,
    );
  }
}
