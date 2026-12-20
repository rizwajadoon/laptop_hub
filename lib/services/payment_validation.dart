/// Pure validation/formatting helpers for checkout payment fields.
/// Kept dependency-free so they can be unit tested without Firebase.
class PaymentValidation {
  /// Pakistani mobile number, e.g. 03001234567 (spaces/dashes tolerated).
  static bool isValidPakistaniMobile(String input) {
    final digits = input.replaceAll(RegExp(r'[\s-]'), '');
    return RegExp(r'^03\d{9}$').hasMatch(digits);
  }

  static String normalizeMobile(String input) =>
      input.replaceAll(RegExp(r'[\s-]'), '');

  /// Groups card digits in fours: 4242 4242 4242 4242 (max 19 digits).
  static String formatCardNumber(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 19 ? digits.substring(0, 19) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limited[i]);
    }
    return buffer.toString();
  }

  /// 13-19 digits passing the Luhn checksum.
  static bool isValidCardNumber(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 13 || digits.length > 19) return false;
    var sum = 0;
    var doubleDigit = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var d = int.parse(digits[i]);
      if (doubleDigit) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      doubleDigit = !doubleDigit;
    }
    return sum % 10 == 0;
  }

  static String cardLast4(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
  }

  /// MM/YY in the future (current month is still valid).
  static bool isValidExpiry(String input, {DateTime? now}) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(input.trim());
    if (match == null) return false;
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return false;
    final current = now ?? DateTime.now();
    if (year != current.year) return year > current.year;
    return month >= current.month;
  }

  /// Inserts the slash while typing: 1228 -> 12/28.
  static String formatExpiry(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    if (limited.length <= 2) return limited;
    return '${limited.substring(0, 2)}/${limited.substring(2)}';
  }

  static bool isValidCvv(String input) =>
      RegExp(r'^\d{3}$').hasMatch(input.trim());

  /// Every payment method offered at checkout, in display order.
  static const List<String> methods = [
    'Cash on Delivery / Pay on Meetup',
    'JazzCash',
    'EasyPaisa',
    'Debit / Credit Card',
    'Bank Transfer',
  ];

  static bool isWallet(String method) =>
      method == 'JazzCash' || method == 'EasyPaisa';

  /// Order payment status stored in Firestore for each method.
  /// Card is demo-only; wallet/bank need manual verification; cash is
  /// collected on delivery/meetup.
  static String paymentStatusFor(String method) {
    if (method == 'Debit / Credit Card') return 'Paid (Demo)';
    if (isWallet(method) || method == 'Bank Transfer') {
      return 'Pending Verification';
    }
    return 'Pending';
  }
}
