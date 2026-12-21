import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'home_screen.dart';
import 'services/password_validation.dart';
import 'services/user_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true;
  bool isLoading = false;
  bool _isGoogleLoading = false;

  bool get _busy => isLoading || _isGoogleLoading;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _successMessage;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  static const Color navy = Color(0xFF173B63);
  static const Color teal = Color(0xFF14B8A6);

  @override
  void initState() {
    super.initState();
    // Rebuild so the password checklist / strength meter update live.
    _passwordController.addListener(_onPasswordChanged);
    _confirmPasswordController.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter both email and password.';
      });
      return;
    }

    if (!isLogin) {
      if (name.isEmpty) {
        setState(() {
          _errorMessage = 'Please enter your full name.';
        });
        return;
      }
      final passwordError = PasswordValidation.validate(password);
      if (passwordError != null) {
        setState(() {
          _errorMessage = passwordError;
        });
        return;
      }
      if (password != confirmPassword) {
        setState(() {
          _errorMessage = 'Passwords do not match.';
        });
        return;
      }
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        // Firebase Auth Login
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        if (credential.user != null) {
          await UserPreferences.saveUserEmail(email);
          if (credential.user?.displayName != null &&
              credential.user!.displayName!.isNotEmpty) {
            await UserPreferences.saveUserName(credential.user!.displayName!);
          }
        }
      } else {
        // Firebase Auth Sign Up. Registering does NOT open the app:
        // the new user is signed out and must log in themselves.
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        if (credential.user != null) {
          await credential.user?.updateDisplayName(name);
        }
        await FirebaseAuth.instance.signOut();

        if (mounted) {
          setState(() {
            isLogin = true;
            _emailController.text = email;
            _passwordController.clear();
            _confirmPasswordController.clear();
            _successMessage = 'Account created successfully! Please log in with your email and password.';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created! Now log in to continue.'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        }
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged in successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException [${e.code}]: ${e.message}');
      final code = e.code.toLowerCase().replaceAll('auth/', '');
      String msg = 'Authentication failed. Please try again.';

      if (code == 'user-not-found' ||
          code == 'wrong-password' ||
          code == 'invalid-credential') {
        msg = 'Invalid email or password.';
      } else if (code == 'email-already-in-use') {
        msg = 'An account already exists for that email address.';
      } else if (code == 'weak-password') {
        msg = 'Password is too weak. Use at least 8 characters with uppercase, lowercase, a number and a special character.';
      } else if (code == 'invalid-email') {
        msg = 'The email address format is invalid.';
      } else if (code == 'operation-not-allowed') {
        msg = 'Email/Password sign-in is disabled in Firebase Console. Please enable Email/Password in Firebase Console > Authentication > Sign-in method.';
      } else if (code == 'unauthorized-domain') {
        msg = 'This domain is not authorized in Firebase Console for Auth.';
      } else if (code == 'network-request-failed') {
        msg = 'Network error. Please check your internet connection.';
      } else if (e.message != null &&
          e.message!.trim().isNotEmpty &&
          e.message!.trim().toLowerCase() != 'error') {
        msg = e.message!.replaceAll(RegExp(r'[\r\n]+'), ' ');
      } else {
        msg =
            'Firebase Auth error ($code): Email/Password sign-in is likely disabled in Firebase Console (Authentication > Sign-in method). Please enable it.';
      }

      if (mounted) {
        setState(() {
          _errorMessage = msg;
        });
      }
    } catch (e) {
      debugPrint('Auth Error: $e');
      String msg = e.toString().replaceAll(RegExp(r'[\r\n]+'), ' ');
      try {
        final dynamic err = e;
        if (err.message != null && err.message.toString().trim().isNotEmpty) {
          msg = err.message.toString().replaceAll(RegExp(r'[\r\n]+'), ' ');
        }
      } catch (_) {}

      final lowerMsg = msg.trim().toLowerCase();
      if (lowerMsg == 'error' ||
          lowerMsg.isEmpty ||
          lowerMsg.contains("instance of 'error'") ||
          lowerMsg.contains('operation-not-allowed')) {
        msg = 'Firebase Auth error: Email/Password sign-in is disabled in Firebase Console. Please go to Firebase Console > Authentication > Sign-in method and enable Email/Password.';
      }

      if (mounted) {
        setState(() {
          _errorMessage = msg;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _continueWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      final provider = GoogleAuthProvider();
      // Timeout guards against a cancelled popup whose close event the
      // browser never reports, which would otherwise spin forever.
      final credential =
          await (kIsWeb
                  ? FirebaseAuth.instance.signInWithPopup(provider)
                  : FirebaseAuth.instance.signInWithProvider(provider))
              .timeout(const Duration(minutes: 3));
      final user = credential.user;
      if (user != null) {
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          await UserPreferences.saveUserName(user.displayName!);
        }
        if (user.email != null && user.email!.isNotEmpty) {
          await UserPreferences.saveUserEmail(user.email!);
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged in with Google successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Google sign-in error [${e.code}]: ${e.message}');
      final code = e.code.toLowerCase().replaceAll('auth/', '');
      String msg = 'Google sign-in failed. Please try again.';
      if (code == 'popup-closed-by-user' || code == 'cancelled-popup-request') {
        msg = 'Google sign-in was cancelled. Please try again.';
      } else if (code == 'unauthorized-domain') {
        msg = 'This website domain is not authorized for Google sign-in. Add it in Firebase Console > Authentication > Settings > Authorized domains.';
      } else if (code == 'operation-not-allowed') {
        msg = 'Google sign-in is disabled. Enable Google in Firebase Console > Authentication > Sign-in method.';
      } else if (code == 'network-request-failed') {
        msg = 'Network error. Please check your internet connection.';
      } else if (e.message != null && e.message!.trim().isNotEmpty) {
        msg = e.message!.replaceAll(RegExp(r'[\r\n]+'), ' ');
      }
      if (mounted) {
        setState(() {
          _errorMessage = msg;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Google sign-in was cancelled or timed out. Please try again.';
        });
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Google sign-in failed. Make sure Google is enabled in Firebase Console > Authentication > Sign-in method.';
        });
      }
    } finally {
      // Always reset, including popup-cancelled and timeout paths.
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
          isLoading = false;
        });
      }
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _successMessage = null;
        _errorMessage =
            'Enter your email address above first, then tap Forgot Password.';
      });
      return;
    }
    setState(() {
      isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        setState(() {
          _successMessage =
              'Password reset email sent to $email. Check your inbox.';
        });
      }
    } on FirebaseAuthException catch (e) {
      final code = e.code.toLowerCase().replaceAll('auth/', '');
      String msg = 'Could not send reset email. Please try again.';
      if (code == 'user-not-found') {
        msg = 'No account found for that email address.';
      } else if (code == 'invalid-email') {
        msg = 'The email address format is invalid.';
      } else if (code == 'network-request-failed') {
        msg = 'Network error. Please check your internet connection.';
      }
      if (mounted) {
        setState(() {
          _errorMessage = msg;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not send reset email. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _continueAsGuest() {
    UserPreferences.saveUserName('Guest User');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  /// Phone-height screens get a compact layout so Login fits without
  /// scrolling (e.g. 360x740, 390x844).
  bool get _compact => MediaQuery.sizeOf(context).height < 900;

  /// Sign Up has two extra fields, so phone screens go extra tight there
  /// to still fit one screen without scrolling.
  bool get _tight => _compact && !isLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A1626), Color(0xFF173B63), Color(0xFF0F766E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Soft decorative glows behind the brand header.
            Positioned(
              top: -70,
              right: -50,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: teal.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              top: 130,
              left: -80,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.10),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    _tight ? 6 : (_compact ? 10 : 18),
                    20,
                    _tight ? 8 : (_compact ? 12 : 24),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        _buildBrandHeader(),
                        SizedBox(height: _compact ? 6 : 22),
                        _buildAuthCard(),
                        if (!_compact) ...[
                          const SizedBox(height: 16),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.lock_rounded,
                                size: 13,
                                color: Colors.white60,
                              ),
                              SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Your account is protected with secure Firebase Authentication',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        if (!_tight)
          Container(
            height: _tight ? 34 : (_compact ? 44 : 84),
            width: _tight ? 34 : (_compact ? 44 : 84),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.white, Color(0xFFE0F2F1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_compact ? 18 : 26),
              boxShadow: [
                BoxShadow(
                  color: teal.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.laptop_mac_rounded,
              size: _tight ? 22 : (_compact ? 30 : 46),
              color: navy,
            ),
          ),
        if (!_tight) SizedBox(height: _compact ? 8 : 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Laptop',
              style: TextStyle(
                fontSize: _tight ? 20 : (_compact ? 25 : 32),
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [teal, Color(0xFF00E5FF)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'HUB',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0A1626),
                ),
              ),
            ),
          ],
        ),
        if (!_tight) SizedBox(height: _compact ? 3 : 6),
        if (!_tight)
          Text(
            'Your Trusted Used Laptop Marketplace',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: _compact ? 12 : 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        if (!_compact) ...[
          SizedBox(height: _tight ? 6 : (_compact ? 10 : 14)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _trustChip(Icons.verified_rounded, 'Verified sellers'),
              _trustChip(Icons.payments_rounded, 'Secure payments'),
              _trustChip(Icons.fact_check_rounded, 'Quality checked'),
            ],
          ),
        ],
      ],
    );
  }

  Widget _trustChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF5EEAD4)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthCard() {
    return Card(
      color: Colors.white,
      elevation: 14,
      shadowColor: const Color(0x59000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          _tight ? 10 : (_compact ? 14 : 20),
          20,
          _tight ? 6 : (_compact ? 10 : 18),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTabs(),
              SizedBox(height: _tight ? 6 : (_compact ? 10 : 20)),
              Text(
                isLogin ? 'Welcome Back!' : 'Create Account',
                style: TextStyle(
                  fontSize: _tight ? 18 : (_compact ? 20 : 23),
                  fontWeight: FontWeight.w900,
                  color: navy,
                ),
              ),
              if (!_tight) ...[
                const SizedBox(height: 4),
                Text(
                  isLogin
                      ? 'Log in to buy, sell and manage your laptops.'
                      : 'Join Laptop Hub to buy and sell used laptops safely.',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
              SizedBox(height: _tight ? 6 : (_compact ? 10 : 18)),
              if (!isLogin) ...[
                _buildLoginTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: _tight ? 6 : (_compact ? 10 : 14)),
              ],
              _buildLoginTextField(
                controller: _emailController,
                label: 'Email Address',
                hint: 'Enter your email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: _tight ? 6 : (_compact ? 10 : 14)),
              _buildLoginTextField(
                controller: _passwordController,
                label: 'Password',
                hint: isLogin
                    ? 'Enter your password'
                    : 'Create a strong password',
                icon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                textInputAction: isLogin
                    ? TextInputAction.done
                    : TextInputAction.next,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: navy,
                    size: 20,
                  ),
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              if (!isLogin) _buildPasswordChecklist(),
              if (isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy ? null : _forgotPassword,
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              if (!isLogin) ...[
                SizedBox(height: _tight ? 6 : (_compact ? 10 : 14)),
                _buildLoginTextField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hint: 'Confirm your password',
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: navy,
                      size: 20,
                    ),
                    tooltip: _obscureConfirmPassword
                        ? 'Show password'
                        : 'Hide password',
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
                if (_confirmPasswordController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Icon(
                          _confirmPasswordController.text ==
                                  _passwordController.text
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          size: 15,
                          color:
                              _confirmPasswordController.text ==
                                  _passwordController.text
                              ? const Color(0xFF059669)
                              : const Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _confirmPasswordController.text ==
                                  _passwordController.text
                              ? 'Passwords match'
                              : 'Passwords do not match',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                _confirmPasswordController.text ==
                                    _passwordController.text
                                ? const Color(0xFF059669)
                                : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (_successMessage != null) ...[
                const SizedBox(height: 16),
                _buildBanner(
                  message: _successMessage!,
                  icon: Icons.check_circle_outline_rounded,
                  background: const Color(0xFFECFDF5),
                  border: const Color(0xFF10B981),
                  foreground: const Color(0xFF065F46),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                _buildBanner(
                  message: _errorMessage!,
                  icon: Icons.error_outline_rounded,
                  background: const Color(0xFFFEE2E2),
                  border: const Color(0xFFEF4444),
                  foreground: const Color(0xFF991B1B),
                ),
              ],
              SizedBox(height: _tight ? 6 : (_compact ? 10 : 20)),
              SizedBox(
                width: double.infinity,
                height: _tight ? 42 : (_compact ? 46 : 52),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [navy, Color(0xFF0F766E)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: navy.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _busy ? null : _handleAuth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  isLogin ? 'Login' : 'Create Account',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                  ),
                ),
              ),
              SizedBox(height: _tight ? 5 : (_compact ? 8 : 16)),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'OR',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              SizedBox(height: _tight ? 6 : (_compact ? 10 : 14)),
              SizedBox(
                width: double.infinity,
                height: _tight ? 42 : (_compact ? 46 : 52),
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _continueWithGoogle,
                  icon: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'G',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFEA4335),
                      ),
                    ),
                  ),
                  label: _isGoogleLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: navy,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Continue with Google',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFF8FAFC),
                    side: const BorderSide(
                      color: Color(0xFFCBD5E1),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton.icon(
                  onPressed: _continueAsGuest,
                  icon: const Icon(
                    Icons.person_outline_rounded,
                    size: 17,
                    color: navy,
                  ),
                  label: const Text(
                    'Continue as Guest',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _tabButton(label: 'Login', selected: isLogin, login: true),
          _tabButton(label: 'Sign Up', selected: !isLogin, login: false),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String label,
    required bool selected,
    required bool login,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isLogin = login;
            _errorMessage = null;
            _successMessage = null;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            vertical: _tight ? 6 : (_compact ? 8 : 11),
          ),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: [navy, Color(0xFF0F766E)])
                : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: navy.withValues(alpha: 0.30),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: selected ? Colors.white : navy,
            ),
          ),
        ),
      ),
    );
  }

  /// Compact password feedback (Sign Up only): one slim strength bar with
  /// a short label, plus small requirement chips that tick green when met.
  Widget _buildPasswordChecklist() {
    final password = _passwordController.text;
    final rules = PasswordValidation.evaluate(password);
    final satisfied = PasswordValidation.satisfiedCount(password);
    final strengthColor = switch (satisfied) {
      5 => const Color(0xFF059669),
      4 => teal,
      3 => const Color(0xFFF59E0B),
      _ => const Color(0xFFEF4444),
    };
    const shortLabels = ['8+ chars', 'A-Z', 'a-z', '0-9', 'Symbol'];

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: satisfied / rules.length,
                    minHeight: 4,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                password.isEmpty
                    ? 'Strength'
                    : PasswordValidation.strengthLabel(password),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: password.isEmpty
                      ? const Color(0xFF94A3B8)
                      : strengthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < rules.length; i++)
                _passwordRuleChip(shortLabels[i], rules[i].satisfied),
            ],
          ),
        ],
      ),
    );
  }

  Widget _passwordRuleChip(String label, bool satisfied) {
    const green = Color(0xFF059669);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: satisfied ? green.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: satisfied ? green : const Color(0xFFCBD5E1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            satisfied
                ? Icons.check_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 12,
            color: satisfied ? green : const Color(0xFF94A3B8),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: satisfied ? FontWeight.w800 : FontWeight.w600,
              color: satisfied
                  ? const Color(0xFF065F46)
                  : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner({
    required String message,
    required IconData icon,
    required Color background,
    required Color border,
    required Color foreground,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: border, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 5,
              height: 14,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [navy, teal]),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: navy,
              ),
            ),
          ],
        ),
        SizedBox(height: _tight ? 3 : 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          style: const TextStyle(fontSize: 14, color: Color(0xFF172B4D)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            prefixIcon: Container(
              margin: EdgeInsets.all(_tight ? 5 : 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF3FA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: navy, size: 20),
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: _tight ? 7 : (_compact ? 10 : 15),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: teal, width: 1.8),
            ),
          ),
        ),
      ],
    );
  }
}
