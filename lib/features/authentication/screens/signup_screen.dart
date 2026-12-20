import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:jugnu/core/app_colors.dart';

import '../services/auth_helpers.dart';
import 'verification_code_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool showPassword = false;
  bool isLoading = false;

  String? fullNameError;
  String? emailError;
  String? passwordError;

  static const Color _errorColor = Color(0xFFD93025);
  static const String duplicateEmailMessage =
      'This email is already registered. Please use another email.';

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    String? nextFullNameError;
    String? nextEmailError;
    String? nextPasswordError;

    if (fullName.isEmpty) {
      nextFullNameError = 'Please enter your full name.';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (email.isEmpty) {
      nextEmailError = 'Please enter your email address.';
    } else if (!emailRegex.hasMatch(email)) {
      nextEmailError = 'Please enter a valid email address.';
    }

    if (password.isEmpty) {
      nextPasswordError = 'Please enter a password.';
    } else if (password.length < 8) {
      nextPasswordError = 'Password must be at least 8 characters.';
    }

    setState(() {
      fullNameError = nextFullNameError;
      emailError = nextEmailError;
      passwordError = nextPasswordError;
    });

    return nextFullNameError == null &&
        nextEmailError == null &&
        nextPasswordError == null;
  }

  void _applySignUpError(Object error) {
    if (!mounted) return;

    final message = friendlySignUpError(error);
    setState(() {
      if (isDuplicateEmailError(error)) {
        emailError = duplicateEmailMessage;
      } else if (isPasswordFieldError(error)) {
        passwordError = message;
      } else {
        emailError = message;
      }
    });
  }

  Future<void> createAccount() async {
    if (!_validateInputs()) {
      return;
    }

    setState(() {
      isLoading = true;
      fullNameError = null;
      emailError = null;
      passwordError = null;
    });

    try {
      final fullName = fullNameController.text.trim();
      final nameParts = fullName.split(RegExp(r'\s+'));
      final firstName = nameParts.first;
      final lastName = nameParts.length > 1
          ? nameParts.sublist(1).join(' ')
          : '';
      final email = emailController.text.trim();
      final password = passwordController.text;

      final authState = ClerkAuth.of(context, listen: false);

      if (authState.client.user != null) {
        setState(() {
          emailError =
              'Please sign out of the current account before creating a new one.';
        });
        return;
      }

      // Always call POST /client/sign_ups directly so Clerk never reuses a
      // stale client.signUp from a previous attempt with a different email.
      final createResp = await authState.fetchApiResponse(
        '/client/sign_ups',
        params: {
          'email_address': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
        },
      );

      if (!mounted) return;

      if (createResp.isError) {
        final err = clerkErrorFromResponse(createResp);
        debugPrint('SIGNUP CREATE ERROR: $err');

        // Guard: if the email is already registered, show inline error and
        // stop completely — do NOT send a verification code, do NOT navigate.
        if (err != null && isDuplicateEmailError(err)) {
          setState(() {
            emailError = duplicateEmailMessage;
          });
          return;
        }

        // All other errors: map to the appropriate field and stop.
        if (err != null) {
          _applySignUpError(err);
        } else {
          setState(() {
            emailError =
                'Unable to create your account right now. Please try again.';
          });
        }
        return;
      }

      // Case A: Clerk Dashboard currently has verify_at_sign_up = false, so
      // Clerk created the User immediately with an unverified email.
      // Send a verification code on the user's email and block HomeScreen via
      // AuthGate until the code is verified.
      final createdUser = authState.client.user;
      if (createdUser != null) {
        if (!isPrimaryEmailVerified(createdUser)) {
          final sendResult = await sendEmailVerificationCode(
            authState,
            isInitialSend: true,
          );
          if (!sendResult.success) {
            debugPrint(
              'INITIAL USER EMAIL VERIFICATION SEND FAILED: '
              '${sendResult.errorMessage}',
            );
          }
        }

        authState.update();

        if (!mounted) return;

        // Return to AuthGate, which displays VerificationCodeScreen when the
        // email is unverified (and HomeScreen only after verification).
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }

      // Case B: Clerk created a pending SignUp awaiting email verification
      // (expected when verify_at_sign_up = true in Clerk Dashboard).
      final signUp = authState.client.signUp;
      if (signUp == null) {
        setState(() {
          emailError =
              'Unable to start email verification. Please try again.';
        });
        return;
      }

      // Clerk may have already initiated email verification during the
      // /client/sign_ups call if the dashboard has "verify at sign up" enabled.
      // If not yet verifying, explicitly send the verification code.
      if (!signUp.isVerifying(clerk.Strategy.emailCode)) {
        final sendResult = await sendEmailVerificationCode(
          authState,
          isInitialSend: true,
        );

        if (!mounted) return;

        if (!sendResult.success) {
          setState(() {
            emailError =
                sendResult.errorMessage ??
                'Unable to send verification code. Please try again.';
          });
          return;
        }

        // Re-check after sending
        final activeSignUp = authState.client.signUp;
        if (activeSignUp == null ||
            !activeSignUp.isVerifying(clerk.Strategy.emailCode)) {
          setState(() {
            emailError =
                'Unable to start email verification. Please try again.';
          });
          return;
        }
      }

      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => VerificationCodeScreen(
            email: email,
            sendCodeOnInit: false,
            isSignedInVerification: false,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('SIGNUP EXCEPTION: $error');
      debugPrint('$stackTrace');

      _applySignUpError(error);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
    bool hasError = false,
  }) {
    final borderColor = isDarkMode ? Colors.white54 : const Color(0xFF292633);

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: isDarkMode ? Colors.white54 : Colors.black45,
      ),
      prefixIcon: Icon(
        icon,
        color: hasError
            ? _errorColor
            : (isDarkMode ? Colors.white70 : AppColors.primary),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDarkMode ? AppColors.darkSurface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? _errorColor : borderColor,
          width: hasError ? 1.5 : 1.1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? _errorColor : borderColor,
          width: hasError ? 1.5 : 1.1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? _errorColor : AppColors.primary,
          width: hasError ? 1.5 : 2,
        ),
      ),
    );
  }

  Widget buildInputField({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withValues(alpha: 0.18)
                : const Color(0xFF292633).withValues(alpha: 0.13),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget buildInlineError(String message) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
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
      ),
    );
  }

  Widget buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDarkMode ? Colors.white : AppColors.darkText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkMode ? Colors.white : AppColors.darkText;
    final secondaryColor = isDarkMode ? Colors.white70 : AppColors.lightText;

    return Scaffold(
      backgroundColor: isDarkMode
          ? AppColors.darkBackground
          : const Color(0xFFF1ECFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 27, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 25),

              SvgPicture.asset(
                'assets/images/music_co_logo.svg',
                height: 85,
                width: 85,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 17),

              Text(
                'Create Account',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Join Music Co and enjoy music together!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: secondaryColor,
                ),
              ),

              const SizedBox(height: 32),

              buildLabel('Full Name'),

              const SizedBox(height: 9),

              buildInputField(
                child: TextField(
                  controller: fullNameController,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) {
                    if (fullNameError != null) {
                      setState(() {
                        fullNameError = null;
                      });
                    }
                  },
                  decoration: inputDecoration(
                    hint: 'Enter your full name',
                    icon: Icons.person_outline,
                    hasError: fullNameError != null,
                  ),
                ),
              ),

              if (fullNameError != null) buildInlineError(fullNameError!),

              const SizedBox(height: 21),

              buildLabel('Email Address'),

              const SizedBox(height: 9),

              buildInputField(
                child: TextField(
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
                    hint: 'Enter your email address',
                    icon: Icons.email_outlined,
                    hasError: emailError != null,
                  ),
                ),
              ),

              if (emailError != null) buildInlineError(emailError!),

              const SizedBox(height: 21),

              buildLabel('Password'),

              const SizedBox(height: 9),

              buildInputField(
                child: TextField(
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
                    hint: 'Create a password',
                    icon: Icons.lock_outline,
                    hasError: passwordError != null,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
                      icon: Icon(
                        showPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: isDarkMode
                            ? Colors.white70
                            : AppColors.lightText,
                      ),
                    ),
                  ),
                ),
              ),

              if (passwordError != null) buildInlineError(passwordError!),

              const SizedBox(height: 32),

              Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFE56B).withValues(alpha: 0.65),
                      blurRadius: 15,
                      spreadRadius: 1,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: isLoading ? null : createAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 23,
                          width: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Create Account',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: secondaryColor,
                      fontSize: 13,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Log in',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
