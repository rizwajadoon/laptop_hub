import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'services/user_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true;
  bool isLoading = false;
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
      if (password.length < 6) {
        setState(() {
          _errorMessage = 'Password must be at least 6 characters long.';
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
            _successMessage =
                'Account created successfully! Please log in with your email and password.';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Account created! Now log in to continue.'),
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
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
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
        msg = 'Password must be at least 6 characters long.';
      } else if (code == 'invalid-email') {
        msg = 'The email address format is invalid.';
      } else if (code == 'operation-not-allowed') {
        msg =
            'Email/Password sign-in is disabled in Firebase Console. Please enable Email/Password in Firebase Console > Authentication > Sign-in method.';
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
        msg =
            'Firebase Auth error: Email/Password sign-in is disabled in Firebase Console. Please go to Firebase Console > Authentication > Sign-in method and enable Email/Password.';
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
      isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      final provider = GoogleAuthProvider();
      final credential = kIsWeb
          ? await FirebaseAuth.instance.signInWithPopup(provider)
          : await FirebaseAuth.instance.signInWithProvider(provider);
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
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Google sign-in error [${e.code}]: ${e.message}');
      final code = e.code.toLowerCase().replaceAll('auth/', '');
      String msg = 'Google sign-in failed. Please try again.';
      if (code == 'popup-closed-by-user' || code == 'cancelled-popup-request') {
        msg = 'Google sign-in was cancelled. Please try again.';
      } else if (code == 'unauthorized-domain') {
        msg =
            'This website domain is not authorized for Google sign-in. Add it in Firebase Console > Authentication > Settings > Authorized domains.';
      } else if (code == 'operation-not-allowed') {
        msg =
            'Google sign-in is disabled. Enable Google in Firebase Console > Authentication > Sign-in method.';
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
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      if (mounted) {
        setState(() {
          _errorMessage =
              'Google sign-in failed. Make sure Google is enabled in Firebase Console > Authentication > Sign-in method.';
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
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF173B63), Color(0xFF1B263B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 15),
                  // Laptop Hub Logo
                  Container(
                    height: 85,
                    width: 85,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 15,
                          offset: Offset(0, 6),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.cyanAccent.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.laptop_mac_rounded,
                      size: 48,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Laptop',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.cyanAccent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'HUB',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0D1B2A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your Trusted Used Laptop Marketplace',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Login / Sign Up Card
                  Card(
                    color: Colors.white,
                    elevation: 8,
                    shadowColor: const Color(0x40000000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Login and Sign Up Tabs
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          isLogin = true;
                                          _errorMessage = null;
                                          _successMessage = null;
                                        });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isLogin
                                            ? navy
                                            : Colors.transparent,
                                        foregroundColor: isLogin
                                            ? Colors.white
                                            : navy,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        'Login',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          isLogin = false;
                                          _errorMessage = null;
                                          _successMessage = null;
                                        });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: !isLogin
                                            ? navy
                                            : Colors.transparent,
                                        foregroundColor: !isLogin
                                            ? Colors.white
                                            : navy,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        'Sign Up',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              isLogin ? 'Welcome Back!' : 'Create Account',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: navy,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isLogin
                                  ? 'Login to your account using Firebase Auth'
                                  : 'Create your Laptop Hub account with Firebase Auth',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Full Name: Sign Up Only
                            if (!isLogin) ...[
                              _buildLoginTextField(
                                controller: _nameController,
                                label: 'Full Name',
                                hint: 'Enter your full name',
                                icon: Icons.person_outline_rounded,
                              ),
                              const SizedBox(height: 14),
                            ],

                            _buildLoginTextField(
                              controller: _emailController,
                              label: 'Email Address',
                              hint: 'Enter your email',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 14),

                            _buildLoginTextField(
                              controller: _passwordController,
                              label: 'Password',
                              hint: 'Enter your password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: navy,
                                  size: 20,
                                ),
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            if (isLogin)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed:
                                      isLoading ? null : _forgotPassword,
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

                            // Confirm Password: Sign Up Only
                            if (!isLogin) ...[
                              const SizedBox(height: 14),
                              _buildLoginTextField(
                                controller: _confirmPasswordController,
                                label: 'Confirm Password',
                                hint: 'Confirm your password',
                                icon: Icons.lock_outline_rounded,
                                obscureText: _obscureConfirmPassword,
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
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                              ),
                            ],

                            // Success Message Banner
                            if (_successMessage != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFF10B981),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: Color(0xFF059669),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _successMessage!,
                                        style: const TextStyle(
                                          color: Color(0xFF065F46),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Error Message Banner (Visible directly inside card)
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFEF4444),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: Color(0xFFDC2626),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: const TextStyle(
                                          color: Color(0xFF991B1B),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 22),

                            // Main Button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF173B63),
                                      Color(0xFF24476A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x29173B63),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _handleAuth,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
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
                                      : Text(
                                          isLogin ? 'Login' : 'Create Account',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Expanded(child: Divider()),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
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
                            const SizedBox(height: 14),

                            // Continue with Google
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                onPressed:
                                    isLoading ? null : _continueWithGoogle,
                                icon: const Text(
                                  'G',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFEA4335),
                                  ),
                                ),
                                label: const Text(
                                  'Continue with Google',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: navy,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFCBD5E1),
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Guest Login Option
                            Center(
                              child: TextButton(
                                onPressed: _continueAsGuest,
                                child: const Text(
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
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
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
                color: navy,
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
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A173B63),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 13,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF3FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: navy,
                  size: 20,
                ),
              ),
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: navy,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
