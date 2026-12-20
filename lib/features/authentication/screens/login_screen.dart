import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../services/auth_helpers.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool showPassword = false;
  bool isLoading = false;

  String? emailError;
  String? passwordError;

  static const Color _errorColor = Color(0xFFD93025);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final email = emailController.text.trim();
    final password = passwordController.text;

    String? nextEmailError;
    String? nextPasswordError;

    if (email.isEmpty) {
      nextEmailError = 'Please enter your email address.';
    }

    if (password.isEmpty) {
      nextPasswordError = 'Please enter your password.';
    }

    setState(() {
      emailError = nextEmailError;
      passwordError = nextPasswordError;
    });

    return nextEmailError == null && nextPasswordError == null;
  }

  Future<void> login() async {
    if (!_validateInputs()) {
      return;
    }

    setState(() {
      isLoading = true;
      emailError = null;
      passwordError = null;
    });

    try {
      final authState = ClerkAuth.of(context, listen: false);
      final identifier = emailController.text.trim();
      final password = passwordController.text;

      // Create a fresh sign-in attempt directly so stale client.signIn state
      // cannot interfere and API errors can be inspected immediately.
      var resp = await authState.fetchApiResponse(
        '/client/sign_ins',
        params: {
          'identifier': identifier,
          'password': password,
        },
      );

      if (!mounted) return;

      if (resp.isError) {
        final err = clerkErrorFromResponse(resp);
        debugPrint('LOGIN ERROR: $err');

        final message = err != null
            ? friendlyLoginError(err)
            : 'Unable to log in right now. Please try again.';

        setState(() {
          if (err != null &&
              (isAccountNotFoundError(err) ||
                  hasClerkErrorCode(err, 'form_param_format_invalid'))) {
            emailError = message;
          } else {
            passwordError = message;
          }
        });
        return;
      }

      // Handle two-step password sign-in if Clerk returns needsFirstFactor.
      final signIn = authState.client.signIn;
      if (authState.client.user == null &&
          signIn != null &&
          signIn.status == clerk.Status.needsFirstFactor) {
        resp = await authState.fetchApiResponse(
          '/client/sign_ins/${signIn.id}/attempt_first_factor',
          params: {
            'strategy': 'password',
            'password': password,
          },
        );

        if (!mounted) return;

        if (resp.isError) {
          final err = clerkErrorFromResponse(resp);
          debugPrint('LOGIN FIRST FACTOR ERROR: $err');

          setState(() {
            passwordError = err != null
                ? friendlyLoginError(err)
                : 'Incorrect password. Please try again.';
          });
          return;
        }
      }

      if (authState.client.user == null) {
        setState(() {
          passwordError = 'Unable to log in right now. Please try again.';
        });
        return;
      }

      // Reset verification tracker so AuthGate sends a fresh code if this
      // account's email is still unverified.
      VerificationSessionTracker.clear();

      // Notify ClerkAuthBuilder. AuthGate will block HomeScreen and redirect
      // to VerificationCodeScreen if the email is not yet verified.
      authState.update();
    } catch (error, stackTrace) {
      debugPrint('LOGIN EXCEPTION: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        passwordError = friendlyLoginError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void openSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignUpScreen()),
    );
  }

  Widget _buildInlineError(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        message,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          height: 1.35,
          color: _errorColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE8FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SvgPicture.asset(
                    'assets/images/music_co_logo.svg',
                    width: 145,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Music Co',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1932),
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Listen to the same song at the same time, wherever you are.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B6585)),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Email or Music Co ID',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1932),
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (emailError != null) {
                      setState(() {
                        emailError = null;
                      });
                    }
                  },
                  decoration: inputDecoration(
                    hint: 'alex@example.com',
                    highlighted: true,
                    hasError: emailError != null,
                  ),
                ),

                if (emailError != null) _buildInlineError(emailError!),

                const SizedBox(height: 14),

                const Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1932),
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: passwordController,
                  obscureText: !showPassword,
                  onChanged: (_) {
                    if (passwordError != null) {
                      setState(() {
                        passwordError = null;
                      });
                    }
                  },
                  decoration: inputDecoration(
                    hint: 'Your password',
                    hasError: passwordError != null,
                    suffix: TextButton(
                      onPressed: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
                      child: Text(
                        showPassword ? 'Hide' : 'Show',
                        style: const TextStyle(
                          color: Color(0xFF7956D6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                if (passwordError != null) _buildInlineError(passwordError!),

                const SizedBox(height: 20),

                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5D95C),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  padding: const EdgeInsets.only(bottom: 4),
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7956D6),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFF7956D6),
                        disabledForegroundColor: Colors.white70,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(
                            color: Color(0xFF211B35),
                            width: 2,
                          ),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Log in',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'New to Music Co? ',
                      style: TextStyle(color: Color(0xFF6B6585), fontSize: 13),
                    ),

                    GestureDetector(
                      onTap: openSignUp,
                      child: const Text(
                        'Create account',
                        style: TextStyle(
                          color: Color(0xFF6B6585),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration({
    required String hint,
    Widget? suffix,
    bool highlighted = false,
    bool hasError = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF77718F), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: hasError
              ? _errorColor
              : (highlighted
                    ? const Color(0xFFF2A84B)
                    : const Color(0xFF211B35)),
          width: hasError ? 1.5 : (highlighted ? 3 : 2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: hasError ? _errorColor : const Color(0xFF7956D6),
          width: hasError ? 1.5 : 2,
        ),
      ),
    );
  }
}
