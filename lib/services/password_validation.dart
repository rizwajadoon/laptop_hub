/// Strong-password policy for new Laptop Hub accounts.
///
/// Sign-up requires: at least 8 characters, one uppercase letter, one
/// lowercase letter, one number and one special character. Login does not
/// enforce this so existing accounts are never locked out.
class PasswordRule {
  final String label;
  final bool satisfied;

  const PasswordRule(this.label, this.satisfied);
}

class PasswordValidation {
  static const int minLength = 8;

  static bool hasMinLength(String password) => password.length >= minLength;

  static bool hasUppercase(String password) =>
      password.contains(RegExp(r'[A-Z]'));

  static bool hasLowercase(String password) =>
      password.contains(RegExp(r'[a-z]'));

  static bool hasNumber(String password) => password.contains(RegExp(r'[0-9]'));

  static bool hasSpecialCharacter(String password) =>
      password.contains(RegExp(r'[^A-Za-z0-9]'));

  /// Every rule with whether [password] currently satisfies it, in display
  /// order for the live checklist under the sign-up password field.
  static List<PasswordRule> evaluate(String password) => [
    PasswordRule('At least $minLength characters', hasMinLength(password)),
    PasswordRule('One uppercase letter (A-Z)', hasUppercase(password)),
    PasswordRule('One lowercase letter (a-z)', hasLowercase(password)),
    PasswordRule('One number (0-9)', hasNumber(password)),
    PasswordRule(
      'One special character (!@#\$%^&*)',
      hasSpecialCharacter(password),
    ),
  ];

  static bool isValid(String password) =>
      evaluate(password).every((rule) => rule.satisfied);

  /// Number of satisfied rules (0-5), used for the strength meter.
  static int satisfiedCount(String password) =>
      evaluate(password).where((rule) => rule.satisfied).length;

  static String strengthLabel(String password) {
    switch (satisfiedCount(password)) {
      case 5:
        return 'Strong';
      case 4:
        return 'Good';
      case 3:
        return 'Fair';
      default:
        return 'Weak';
    }
  }

  /// Human-readable error naming every missing requirement, or null when
  /// the password satisfies the whole policy.
  static String? validate(String password) {
    final missing = evaluate(password)
        .where((rule) => !rule.satisfied)
        .map((rule) => rule.label.toLowerCase())
        .toList();
    if (missing.isEmpty) return null;
    return 'Password must include: ${missing.join(', ')}.';
  }
}
