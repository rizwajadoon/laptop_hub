import 'package:cloud_firestore/cloud_firestore.dart';

/// Read model for an `orders` Firestore document.
class OrderRecord {
  final String id;
  final String laptopName;
  final String laptopPrice;
  final String laptopImage;
  final String buyerUserId;
  final String sellerUserId;
  final String buyerName;
  final String paymentMethod;
  final String paymentStatus;
  final String? paymentAccount;
  final String? cardLast4;
  final String status;
  final DateTime? createdAt;

  const OrderRecord({
    required this.id,
    required this.laptopName,
    required this.laptopPrice,
    required this.laptopImage,
    required this.buyerUserId,
    required this.sellerUserId,
    required this.buyerName,
    required this.paymentMethod,
    required this.paymentStatus,
    this.paymentAccount,
    this.cardLast4,
    required this.status,
    this.createdAt,
  });

  factory OrderRecord.fromMap(Map<String, dynamic> map, {required String id}) {
    DateTime? created;
    final raw = map['createdAt'];
    if (raw is Timestamp) {
      created = raw.toDate();
    } else if (raw is DateTime) {
      created = raw;
    } else if (raw is String) {
      created = DateTime.tryParse(raw);
    }
    return OrderRecord(
      id: id,
      laptopName: (map['laptopName'] ?? 'Laptop').toString(),
      laptopPrice: (map['laptopPrice'] ?? '').toString(),
      laptopImage: (map['laptopImage'] ?? 'assets/images/L1.jpg').toString(),
      buyerUserId: (map['buyerUserId'] ?? '').toString(),
      sellerUserId: (map['sellerUserId'] ?? '').toString(),
      buyerName: (map['buyerName'] ?? '').toString(),
      paymentMethod: (map['paymentMethod'] ?? '').toString(),
      paymentStatus: (map['paymentStatus'] ?? 'Pending').toString(),
      paymentAccount: map['paymentAccount']?.toString(),
      cardLast4: map['cardLast4']?.toString(),
      status: (map['status'] ?? 'Confirmed').toString(),
      createdAt: created,
    );
  }

  String get shortId =>
      id.substring(0, id.length > 8 ? 8 : id.length).toUpperCase();

  String get formattedDate {
    final d = createdAt;
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }
}
