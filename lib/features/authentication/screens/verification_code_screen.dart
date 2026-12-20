import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:jugnu/core/app_colors.dart';

import '../services/auth_helpers.dart';

class VerificationCodeScreen extends StatefulWidget {
  final String email;
  final bool sendCodeOnInit;
  final bool isSignedInVerification;

  const VerificationCodeScreen({
    super.key,
    required this.email,
    this.sendCodeOnInit = false,
    this.isSignedInVerification = false,
  });

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  final TextEditingController codeController = TextEditingController();

  bool isLoading = false;
  bool isResending = false;
  bool codeHasError = false;
  bool codeSentMessageVisible = false;

  String? errorMessage;

  static const Color _errorColor = Color(0xFFD93025);

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();

    if (widget.sendCodeOnInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _sendInitialCodeIfNeeded();
      });
    }
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> _sendInitialCodeIfNeeded() async {
    final authState = ClerkAuth.of(context, listen: false);
    final result = await sendEmailVerificationCode(
      authState,
      isInitialSend: true,
    );

    if (!mounted) return;

    if (!result.success) {
      setState(() {
        errorMessage = result.errorMessage;
      });
    }
  }

  Future<void> verifyCode() async {
    final code = codeController.text.trim();

    if (code.length != 6) {
      setState(() {
        codeHasError = true;
        errorMessage = 'Please enter the complete 6-digit code.';
        codeSentMessageVisible = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      codeHasError = false;
      errorMessage = null;
      codeSentMessageVisible = false;
    });

    try {
      final authState = ClerkAuth.of(context, listen: false);
      final user = authState.client.user;

      // Case 1: Signed-in user whose primary email still needs verification.
      if (user != null) {
        final primaryEmail = primaryEmailOf(user);
        if (primaryEmail == null) {
          setState(() {
            codeHasError = true;
            errorMessage = 'No email address found for this account.';
          });
          return;
        }

        final resp = await authState.fetchApiResponse(
          '/me/email_addresses/${primaryEmail.id}/attempt_verification',
          withSession: true,
          params: {'code': code},
        );

        if (!mounted) return;

        if (resp.isError) {
          final err = clerkErrorFromResponse(resp);
          debugPrint('VERIFY USER EMAIL ERROR: $err');

          setState(() {
            codeHasError = true;
            errorMessage = err != null
                ? friendlyVerificationError(err)
                : 'Invalid verification code. Please try again.';
          });
          return;
        }

        await authState.refreshClient();

        if (!mounted) return;

        if (!isPrimaryEmailVerified(authState.client.user)) {
          setState(() {
            codeHasError = true;
            errorMessage = 'Invalid verification code. Please try again.';
          });
          return;
        }

        VerificationSessionTracker.clear();
        authState.update();
        return;
      }

      // Case 2: Pending sign-up waiting for email verification.
      final signUp = authState.client.signUp;
      if (signUp == null) {
        setState(() {
          codeHasError = true;
          errorMessage =
              'Your session has expired. Please go back and sign up again.';
        });
        return;
      }

      final resp = await authState.fetchApiResponse(
        '/client/sign_ups/${signUp.id}/attempt_verification',
        params: {
          'strategy': 'email_code',
          'code': code,
        },
      );

      if (!mounted) return;

      if (resp.isError) {
        final err = clerkErrorFromResponse(resp);
        debugPrint('VERIFY SIGNUP CODE ERROR: $err');

        setState(() {
          codeHasError = true;
          errorMessage = err != null
              ? friendlyVerificationError(err)
              : 'Invalid verification code. Please try again.';
        });
        return;
      }

      // The API call succeeded — verify the account is actually in a complete,
      // verified state before proceeding. An incorrect code must never reach
      // this point (Clerk returns an error), but we double-check defensively.

      // After a successful attempt_verification, Clerk converts the pending
      // sign-up into a full User session. If that hasn't happened, the code
      // was not actually accepted.
      final verifiedUser = authState.client.user;
      if (verifiedUser == null) {
        setState(() {
          codeHasError = true;
          errorMessage = 'Invalid verification code. Please try again.';
        });
        return;
      }

      // Hard gate: the primary email must be marked verified by Clerk before
      // we allow the user to proceed. If it isn't, the verification did not
      // complete successfully — show an error and do NOT navigate.
      if (!isPrimaryEmailVerified(verifiedUser)) {
        setState(() {
          codeHasError = true;
          errorMessage = 'Invalid verification code. Please try again.';
        });
        return;
      }

      // All checks passed — the account is verified. Clear the tracker, notify
      // ClerkAuthBuilder, and return to AuthGate which will show HomeScreen.
      VerificationSessionTracker.clear();
      authState.update();

      if (!mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error, stackTrace) {
      debugPrint('VERIFY CODE EXCEPTION: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        codeHasError = true;
        errorMessage = friendlyVerificationError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> resendCode() async {
    setState(() {
      isResending = true;
      codeHasError = false;
      errorMessage = null;
      codeSentMessageVisible = false;
    });

    try {
      final authState = ClerkAuth.of(context, listen: false);
      final result = await sendEmailVerificationCode(authState);

      if (!mounted) return;

      if (!result.success) {
        setState(() {
          errorMessage =
              result.errorMessage ??
              'Unable to send a new code right now. Please try again.';
        });
        return;
      }

      codeController.clear();

      setState(() {
        codeSentMessageVisible = true;
      });
    } catch (error, stackTrace) {
      debugPrint('RESEND CODE EXCEPTION: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        errorMessage = friendlyResendError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isResending = false;
        });
      }
    }
  }

  Future<void> handleBack() async {
    final authState = ClerkAuth.of(context, listen: false);

    if (widget.isSignedInVerification || authState.client.user != null) {
      VerificationSessionTracker.clear();
      await authState.signOut();
      return;
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isDarkMode ? Colors.white : AppColors.darkText;
    final secondaryColor = isDarkMode ? Colors.white70 : AppColors.lightText;
    final backgroundColor = isDarkMode
        ? AppColors.darkBackground
        : const Color(0xFFF1ECFA);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 27, vertical: 25),
          child: Column(
            children: [
              const SizedBox(height: 35),

              SvgPicture.asset(
                'assets/images/music_co_logo.svg',
                height: 90,
                width: 90,
              ),

              const SizedBox(height: 25),

              Text(
                'Verify Your Email',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'We have sent a 6-digit verification code to:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: secondaryColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.email,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 38),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Verification Code',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Container(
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
                child: TextField(
                  controller: codeController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 12,
                    color: textColor,
                  ),
                  onChanged: (_) {
                    if (codeHasError || errorMessage != null) {
                      setState(() {
                        codeHasError = false;
                        errorMessage = null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '000000',
                    hintStyle: TextStyle(
                      color: secondaryColor.withValues(alpha: 0.5),
                      letterSpacing: 12,
                    ),
                    filled: true,
                    fillColor: isDarkMode
                        ? AppColors.darkSurface
                        : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 19,
                      horizontal: 15,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: codeHasError
                            ? _errorColor
                            : (isDarkMode
                                  ? Colors.white54
                                  : const Color(0xFF292633)),
                        width: codeHasError ? 1.5 : 1.1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: codeHasError ? _errorColor : AppColors.primary,
                        width: codeHasError ? 1.5 : 2,
                      ),
                    ),
                  ),
                ),
              ),

              if (errorMessage != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        height: 1.35,
                        color: _errorColor,
                      ),
                    ),
                  ),
                ),
              ],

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
                  onPressed: isLoading ? null : verifyCode,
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
                          'Verify Email',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 25),

              Text(
                "Didn't receive the code?",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: secondaryColor,
                ),
              ),

              const SizedBox(height: 8),

              TextButton(
                onPressed: isResending ? null : resendCode,
                child: isResending
                    ? const SizedBox(
                        height: 19,
                        width: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Text(
                        'Resend Code',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
              ),

              if (codeSentMessageVisible) ...[
                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.green.withValues(alpha: 0.15)
                        : const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.green.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'A new verification code has been sent to your email.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            height: 1.4,
                            color: isDarkMode
                                ? Colors.greenAccent
                                : const Color(0xFF27632A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              TextButton(
                onPressed: handleBack,
                child: Text(
                  widget.isSignedInVerification
                      ? 'Back to Log in'
                      : 'Back to Create Account',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: secondaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
