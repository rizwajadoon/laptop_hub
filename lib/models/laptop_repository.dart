import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'laptop.dart';

class LaptopRepository {
  static final CollectionReference<Map<String, dynamic>> _laptopsRef =
      FirebaseFirestore.instance.collection('laptops');

  // Initial Seed Data used when Firestore collection is empty (userId is null)
  static final List<Laptop> initialSeedLaptops = [
    const Laptop(
      name: 'MacBook Air M1',
      specs: '8GB RAM | 256GB SSD',
      originalPrice: 'Rs. 175,000',
      price: 'Rs. 145,000',
      image: 'assets/images/L1.jpg',
      brand: 'Apple',
      ram: '8GB',
      storage: '256GB SSD',
      processor: 'Apple M1',
      condition: 'Used - Excellent',
      category: 'MacBooks',
      isFlash: true,
      badge: 'M1 Chip',
      description:
          'Lightweight ultra-fast laptop for programming, design, studies and everyday productivity.',
    ),
    const Laptop(
      name: 'Dell Latitude 7420',
      specs: '16GB RAM | 512GB SSD',
      price: 'Rs. 95,000',
      image: 'assets/images/L2.jpg',
      brand: 'Dell',
      ram: '16GB',
      storage: '512GB SSD',
      processor: 'Intel Core i5',
      condition: 'Used - Good',
      category: 'Business',
      badge: 'Core i5',
      description:
          'Reliable enterprise business laptop with durable chassis for office work and multitasking.',
    ),
    const Laptop(
      name: 'ASUS ROG Zephyrus',
      specs: '16GB RAM | 1TB SSD',
      originalPrice: 'Rs. 280,000',
      price: 'Rs. 240,000',
      image: 'assets/images/L3.jpg',
      brand: 'ASUS',
      ram: '16GB DDR5',
      storage: '1TB SSD',
      processor: 'Ryzen 9 / RTX 4060',
      condition: 'Used - Like New',
      category: 'Gaming Laptops',
      isFlash: true,
      badge: 'RTX 4060',
      description:
          'High performance gaming beast with 165Hz ROG Nebula display and RGB backlit keyboard.',
    ),
    const Laptop(
      name: 'HP EliteBook 840',
      specs: '8GB RAM | 256GB SSD',
      price: 'Rs. 82,000',
      image: 'assets/images/L4.jpg',
      brand: 'HP',
      ram: '8GB',
      storage: '256GB SSD',
      processor: 'Intel Core i5',
      condition: 'Used - Good',
      category: 'Business',
      badge: 'Ultra-thin',
      description:
          'Practical premium laptop for university students, office assignments and video calls.',
    ),
    const Laptop(
      name: 'Lenovo ThinkPad X1',
      specs: '16GB RAM | 512GB SSD',
      price: 'Rs. 105,000',
      image: 'assets/images/L5.jpg',
      brand: 'Lenovo',
      ram: '16GB',
      storage: '512GB SSD',
      processor: 'Intel Core i7',
      condition: 'Used - Excellent',
      category: 'Business',
      badge: 'Core i7',
      description:
          'Iconic software developer laptop featuring legendary keyboard comfort and privacy shutter.',
    ),
    const Laptop(
      name: 'Acer Aspire 5',
      specs: '8GB RAM | 512GB SSD',
      price: 'Rs. 78,000',
      image: 'assets/images/L6.jpg',
      brand: 'Acer',
      ram: '8GB',
      storage: '512GB SSD',
      processor: 'AMD Ryzen 5',
      condition: 'Refurbished - Certified',
      category: 'Refurbished',
      badge: 'Ryzen 5',
      description:
          'Great budget laptop with full HD display for web browsing, streaming and home office.',
    ),
    const Laptop(
      name: 'MacBook Pro M2',
      specs: '16GB RAM | 512GB SSD',
      price: 'Rs. 215,000',
      image: 'assets/images/L7.webp',
      brand: 'Apple',
      ram: '16GB Unified',
      storage: '512GB SSD',
      processor: 'Apple M2 Pro',
      condition: 'Used - Excellent',
      category: 'MacBooks',
      badge: 'M2 Pro',
      description:
          'Pro workstation laptop with Liquid Retina XDR screen, high graphics power and stellar battery.',
    ),
    const Laptop(
      name: 'MSI Stealth 15',
      specs: '16GB RAM | 512GB SSD',
      originalPrice: 'Rs. 235,000',
      price: 'Rs. 195,000',
      image: 'assets/images/L8.webp',
      brand: 'MSI',
      ram: '16GB DDR4',
      storage: '512GB SSD',
      processor: 'Intel Core i7 12th Gen',
      condition: 'Used - Good',
      category: 'Gaming Laptops',
      isFlash: true,
      badge: 'RTX 3060',
      description:
          'Sleek thin-and-light gaming notebook built for eSports gaming and high performance computing.',
    ),
    const Laptop(
      name: 'Dell Alienware m15',
      specs: '32GB RAM | 1TB SSD',
      price: 'Rs. 310,000',
      image: 'assets/images/L9.webp',
      brand: 'Dell',
      ram: '32GB DDR5',
      storage: '1TB SSD',
      processor: 'AMD Ryzen 7 6800H',
      condition: 'Used - Excellent',
      category: 'Gaming Laptops',
      badge: 'RTX 3070',
      description:
          'Premium Alienware gaming chassis with Cryo-tech cooling and ultra-smooth QHD 240Hz screen.',
    ),
    const Laptop(
      name: 'HP ProBook 450',
      specs: '8GB RAM | 256GB SSD',
      price: 'Rs. 68,000',
      image: 'assets/images/L10.webp',
      brand: 'HP',
      ram: '8GB DDR4',
      storage: '256GB SSD',
      processor: 'Intel Core i5 10th Gen',
      condition: 'Refurbished - Certified',
      category: 'Refurbished',
      badge: 'Certified',
      description:
          'Certified refurbished workhorse laptop for university students and general office use.',
    ),
    const Laptop(
      name: 'Lenovo Legion 5 Pro',
      specs: '32GB RAM | 1TB SSD',
      originalPrice: 'Rs. 330,000',
      price: 'Rs. 285,000',
      image: 'assets/images/L11.webp',
      brand: 'Lenovo',
      ram: '32GB DDR5',
      storage: '1TB SSD',
      processor: 'Intel Core i7 13th Gen',
      condition: 'Used - Excellent',
      category: 'Gaming Laptops',
      isFlash: true,
      badge: 'RTX 4070',
      description:
          'Flagship Lenovo gaming beast featuring Coldfront thermal cooling and TrueStrike keyboard.',
    ),
    const Laptop(
      name: 'ASUS VivoBook Pro',
      specs: '16GB RAM | 512GB SSD',
      price: 'Rs. 110,000',
      image: 'assets/images/L12.webp',
      brand: 'ASUS',
      ram: '16GB',
      storage: '512GB SSD',
      processor: 'Intel Core i7',
      condition: 'Used - Excellent',
      category: 'Business',
      badge: 'OLED Display',
      description:
          'Stylish ultra-portable content creation laptop with vibrant display and snappy performance.',
    ),
    const Laptop(
      name: 'MacBook Pro 16" M3',
      specs: '18GB RAM | 512GB SSD',
      price: 'Rs. 420,000',
      image: 'assets/images/L13.webp',
      brand: 'Apple',
      ram: '18GB Unified',
      storage: '512GB SSD',
      processor: 'Apple M3 Pro',
      condition: 'Used - Like New',
      category: 'MacBooks',
      badge: 'M3 Pro',
      description:
          'Ultimate 16-inch workstation MacBook with Liquid Retina XDR screen and massive performance.',
    ),
    const Laptop(
      name: 'MacBook Air M3',
      specs: '16GB RAM | 256GB SSD',
      price: 'Rs. 275,000',
      image: 'assets/images/L14.webp',
      brand: 'Apple',
      ram: '16GB Unified',
      storage: '256GB SSD',
      processor: 'Apple M3 8-core',
      condition: 'Used - Like New',
      category: 'MacBooks',
      badge: 'M3 Chip',
      description:
          'Next-gen ultra-thin MacBook Air with M3 chip, Dual-display support and MagSafe 3 charging.',
    ),
  ];

  /// Populates initial laptops in Firestore if the collection is currently empty
  static Future<void> seedInitialDataIfEmpty() async {
    try {
      final snapshot = await _laptopsRef
          .limit(1)
          .get()
          .timeout(const Duration(seconds: 15));
      if (snapshot.docs.isEmpty) {
        debugPrint('Seeding initial laptop data into Firestore...');
        final batch = FirebaseFirestore.instance.batch();
        for (final laptop in initialSeedLaptops) {
          final docRef = _laptopsRef.doc();
          batch.set(docRef, laptop.toMap());
        }
        await batch.commit();
        debugPrint('Successfully seeded initial laptops into Firestore!');
      }
    } catch (e) {
      debugPrint('Error seeding initial Firestore data: $e');
    }
  }

  /// Real-time stream of all public laptops from Firestore
  static Stream<List<Laptop>> getLaptopsStream() {
    return _laptopsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Laptop.fromMap(doc.data(), id: doc.id);
      }).toList();
    });
  }

  /// Real-time stream of laptops owned by a specific user (`userId`)
  static Stream<List<Laptop>> getUserLaptopsStream(String userId) {
    return _laptopsRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Laptop.fromMap(doc.data(), id: doc.id);
      }).toList();
    });
  }

  /// Single fetch of laptops from Firestore
  static Future<List<Laptop>> getLaptops() async {
    try {
      final snapshot = await _laptopsRef.get();
      return snapshot.docs.map((doc) {
        return Laptop.fromMap(doc.data(), id: doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching laptops from Firestore: $e');
      rethrow;
    }
  }

  /// Adds a new laptop document to Firestore
  static Future<String> addLaptop(Laptop laptop) async {
    try {
      final docRef = await _laptopsRef.add(laptop.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('Error adding laptop to Firestore: $e');
      rethrow;
    }
  }

  /// Updates an existing laptop document in Firestore
  static Future<void> updateLaptop(Laptop laptop) async {
    if (laptop.id == null || laptop.id!.isEmpty) {
      throw ArgumentError('Cannot update laptop without a valid document ID.');
    }
    try {
      await _laptopsRef.doc(laptop.id).update(laptop.toMap());
    } catch (e) {
      debugPrint('Error updating laptop in Firestore: $e');
      rethrow;
    }
  }

  /// Deletes a laptop document from Firestore
  static Future<void> deleteLaptop(String docId) async {
    try {
      await _laptopsRef.doc(docId).delete();
    } catch (e) {
      debugPrint('Error deleting laptop from Firestore: $e');
      rethrow;
    }
  }
}
