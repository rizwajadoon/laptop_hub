import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/services/password_validation.dart';

void main() {
  group('PasswordValidation', () {
    test('accepts a password meeting every rule', () {
      expect(PasswordValidation.isValid('Laptop@123'), isTrue);
      expect(PasswordValidation.validate('Laptop@123'), isNull);
      expect(PasswordValidation.satisfiedCount('Laptop@123'), 5);
      expect(PasswordValidation.strengthLabel('Laptop@123'), 'Strong');
    });

    test('rejects passwords shorter than 8 characters', () {
      expect(PasswordValidation.hasMinLength('Ab1@xyz'), isFalse);
      expect(PasswordValidation.isValid('Ab1@xyz'), isFalse);
      expect(
        PasswordValidation.validate('Ab1@xyz'),
        contains('at least 8 characters'),
      );
    });

    test('requires an uppercase letter', () {
      expect(PasswordValidation.hasUppercase('laptop@123'), isFalse);
      expect(
        PasswordValidation.validate('laptop@123'),
        contains('one uppercase letter (a-z)'),
      );
    });

    test('requires a lowercase letter', () {
      expect(PasswordValidation.hasLowercase('LAPTOP@123'), isFalse);
      expect(
        PasswordValidation.validate('LAPTOP@123'),
        contains('one lowercase letter (a-z)'),
      );
    });

    test('requires a number', () {
      expect(PasswordValidation.hasNumber('Laptop@hub'), isFalse);
      expect(
        PasswordValidation.validate('Laptop@hub'),
        contains('one number (0-9)'),
      );
    });

    test('requires a special character', () {
      expect(PasswordValidation.hasSpecialCharacter('Laptop123'), isFalse);
      expect(
        PasswordValidation.validate('Laptop123'),
        contains('one special character'),
      );
      for (final special in ['!', '@', '#', '\$', '%', '^', '&', '*', '_']) {
        expect(
          PasswordValidation.hasSpecialCharacter('Laptop1$special'),
          isTrue,
          reason: '$special should count as a special character',
        );
      }
    });

    test('empty password satisfies no rule and lists every requirement', () {
      expect(PasswordValidation.satisfiedCount(''), 0);
      expect(PasswordValidation.strengthLabel(''), 'Weak');
      final error = PasswordValidation.validate('')!;
      expect(error, contains('at least 8 characters'));
      expect(error, contains('uppercase'));
      expect(error, contains('lowercase'));
      expect(error, contains('number'));
      expect(error, contains('special character'));
    });

    test('evaluate returns rules in checklist order', () {
      final labels = PasswordValidation.evaluate('')
          .map((rule) => rule.label)
          .toList();
      expect(labels, [
        'At least 8 characters',
        'One uppercase letter (A-Z)',
        'One lowercase letter (a-z)',
        'One number (0-9)',
        'One special character (!@#\$%^&*)',
      ]);
    });
  });
}
