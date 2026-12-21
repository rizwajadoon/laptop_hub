/// Pure marketplace helpers (chat ids, ratings, order status) extracted so
/// they can be unit-tested without Firestore.
class MarketplaceLogic {
  /// Deterministic chat document id for one buyer, one seller and one laptop.
  /// The same three ids always produce the same chat, so reopening Chat from
  /// the listing continues the existing conversation instead of creating a
  /// duplicate.
  static String chatIdFor({
    required String laptopId,
    required String buyerId,
    required String sellerId,
  }) {
    String clean(String value) =>
        value.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return '${clean(laptopId)}__${clean(buyerId)}__${clean(sellerId)}';
  }

  /// Stable key used to attach reviews/reports to a listing even when a seed
  /// listing has no Firestore document id yet.
  static String laptopKey({String? id, required String name}) {
    final raw = (id != null && id.trim().isNotEmpty) ? id.trim() : name.trim();
    return raw.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  }

  /// Average of star ratings, 0 when there are no reviews.
  static double ratingAverage(Iterable<num> ratings) {
    final values = ratings.where((r) => r > 0).toList();
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  /// Order progress steps shown in the My Orders timeline.
  static const List<String> orderSteps = [
    'Placed',
    'Confirmed',
    'Shipped',
    'Delivered',
  ];

  /// Index into [orderSteps] for a stored status, or -1 for cancelled /
  /// unknown statuses.
  static int orderStatusStep(String status) {
    switch (status.trim().toLowerCase()) {
      case 'placed':
      case 'pending':
        return 0;
      case 'confirmed':
        return 1;
      case 'shipped':
      case 'on the way':
      case 'out for delivery':
        return 2;
      case 'delivered':
      case 'completed':
        return 3;
      default:
        return -1;
    }
  }

  static bool isCancelled(String status) =>
      status.trim().toLowerCase() == 'cancelled' ||
      status.trim().toLowerCase() == 'canceled';

  /// A buyer can cancel until the order ships.
  static bool isCancellable(String status) {
    final step = orderStatusStep(status);
    return step == 0 || step == 1;
  }

  /// Pakistani mobile number check for the optional seller phone field.
  static bool isValidPakistaniMobile(String value) {
    final digits = value.replaceAll(RegExp(r'[\s-]'), '');
    return RegExp(r'^03\d{9}$').hasMatch(digits);
  }

  /// Converts a Pakistani mobile number to international digits for
  /// tel:/wa.me links: 03001234567 -> 923001234567.
  /// Returns null when the number is not a valid Pakistani mobile.
  static String? toInternationalPkPhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^\d+]'), '');
    if (RegExp(r'^03\d{9}$').hasMatch(digits)) {
      return '92${digits.substring(1)}';
    }
    if (RegExp(r'^\+?92\d{10}$').hasMatch(digits)) {
      return digits.replaceAll('+', '');
    }
    return null;
  }

  /// Unread in-app notifications: orders created after [lastSeen].
  /// When the user has never opened Notifications ([lastSeen] null) every
  /// order counts; orders without a timestamp only count then.
  static int unreadNotificationCount(
    Iterable<DateTime?> orderTimes,
    DateTime? lastSeen,
  ) {
    if (lastSeen == null) return orderTimes.length;
    return orderTimes.where((t) => t != null && t.isAfter(lastSeen)).length;
  }

  /// Badge label capped like real apps: 1..99, then "99+".
  static String badgeLabel(int count) => count > 99 ? '99+' : '$count';

  /// The one Laptop Hub admin account. The dashboard entry and screen are
  /// gated on this email (client-side UI gate; Firestore rules must also
  /// protect admin data in production).
  static const String adminEmail = 'rizwajadoon16@gmail.com';

  static bool isAdminEmail(String? email) =>
      email != null && email.trim().toLowerCase() == adminEmail;

  /// Seller id used for featured/seed listings that have no seller
  /// account. Their chats land in this inbox, which the admin reads and
  /// replies to from the Admin Dashboard Chats tab.
  static const String featuredSellerId = 'laptop_hub_seller';

  /// The one contact email for a listing: the seller's own email when it
  /// is a real address, otherwise the Laptop Hub admin email, so
  /// featured-listing enquiries always reach one inbox.
  static String contactEmailFor(String? sellerEmail) {
    final email = sellerEmail?.trim() ?? '';
    return email.contains('@') ? email : adminEmail;
  }

  /// Order statuses an admin can set from the dashboard.
  static const List<String> orderStatuses = [
    'Placed',
    'Confirmed',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];
}
