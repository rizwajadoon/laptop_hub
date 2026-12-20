import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/services/payment_validation.dart';

void main() {
  group('Pakistani mobile validation', () {
    test('accepts 03xxxxxxxxx', () {
      expect(PaymentValidation.isValidPakistaniMobile('03001234567'), isTrue);
      expect(
          PaymentValidation.isValidPakistaniMobile('0300-1234567'), isTrue);
    });
    test('rejects invalid numbers', () {
      expect(PaymentValidation.isValidPakistaniMobile('0300123456'), isFalse);
      expect(
          PaymentValidation.isValidPakistaniMobile('04001234567'), isFalse);
      expect(PaymentValidation.isValidPakistaniMobile(''), isFalse);
    });
  });

  group('Card validation', () {
    test('accepts Luhn-valid demo card', () {
      expect(
          PaymentValidation.isValidCardNumber('4242 4242 4242 4242'), isTrue);
    });
    test('rejects bad checksum and short numbers', () {
      expect(
          PaymentValidation.isValidCardNumber('4242 4242 4242 4241'), isFalse);
      expect(PaymentValidation.isValidCardNumber('4242'), isFalse);
    });
    test('formats in groups of four and extracts last4', () {
      expect(PaymentValidation.formatCardNumber('4242424242424242'),
          '4242 4242 4242 4242');
      expect(PaymentValidation.cardLast4('4242 4242 4242 4242'), '4242');
    });
  });

  group('Expiry and CVV', () {
    final now = DateTime(2026, 12, 20);
    test('future expiry valid, past invalid', () {
      expect(PaymentValidation.isValidExpiry('12/26', now: now), isTrue);
      expect(PaymentValidation.isValidExpiry('01/27', now: now), isTrue);
      expect(PaymentValidation.isValidExpiry('11/26', now: now), isFalse);
      expect(PaymentValidation.isValidExpiry('13/27', now: now), isFalse);
      expect(PaymentValidation.isValidExpiry('1227', now: now), isFalse);
    });
    test('formats expiry and validates CVV', () {
      expect(PaymentValidation.formatExpiry('1228'), '12/28');
      expect(PaymentValidation.isValidCvv('123'), isTrue);
      expect(PaymentValidation.isValidCvv('12'), isFalse);
    });
  });

  group('Payment methods and statuses', () {
    test('all five methods offered', () {
      expect(PaymentValidation.methods, [
        'Cash on Delivery / Pay on Meetup',
        'JazzCash',
        'EasyPaisa',
        'Debit / Credit Card',
        'Bank Transfer',
      ]);
    });
    test('status stored per method', () {
      expect(
        PaymentValidation.paymentStatusFor('Cash on Delivery / Pay on Meetup'),
        'Pending',
      );
      expect(PaymentValidation.paymentStatusFor('JazzCash'),
          'Pending Verification');
      expect(PaymentValidation.paymentStatusFor('EasyPaisa'),
          'Pending Verification');
      expect(PaymentValidation.paymentStatusFor('Bank Transfer'),
          'Pending Verification');
      expect(PaymentValidation.paymentStatusFor('Debit / Credit Card'),
          'Paid (Demo)');
    });
    test('wallet detection', () {
      expect(PaymentValidation.isWallet('JazzCash'), isTrue);
      expect(PaymentValidation.isWallet('EasyPaisa'), isTrue);
      expect(PaymentValidation.isWallet('Bank Transfer'), isFalse);
    });
  });
}
