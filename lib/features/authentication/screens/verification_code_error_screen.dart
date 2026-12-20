import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:jugnu/core/app_colors.dart';

import '../services/auth_helpers.dart';

class VerificationCodeErrorScreen extends StatefulWidget {
  final String email;
  final String errorMessage;

  const VerificationCodeErrorScreen({
    super.key,
    required this.email,
    required this.errorMessage,
  });

  @override
  State<VerificationCodeErrorScreen> createState() =>
      _VerificationCodeErrorScreenState();
}

class _VerificationCodeErrorScreenState
    extends State<VerificationCodeErrorScreen> {
  bool isLoading = false;
  String? resendErrorMessage;

  Future<void> resendCode() async {
    setState(() {
      isLoading = true;
      resendErrorMessage = null;
    });

    try {
      final authState = ClerkAuth.of(context, listen: false);
      final result = await sendEmailVerificationCode(authState);

      if (!mounted) return;

      if (!result.success) {
        setState(() {
          resendErrorMessage =
              result.errorMessage ??
              'Unable to send a new code right now. Please try again.';
        });
        return;
      }

      Navigator.pop(context, true);
    } catch (error, stackTrace) {
      debugPrint('RESEND CODE ERROR SCREEN EXCEPTION: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        resendErrorMessage = friendlyResendError(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDarkMode
        ? AppColors.darkBackground
        : const Color(0xFFF1ECFA);

    final textColor = isDarkMode ? Colors.white : AppColors.darkText;

    final secondaryTextColor = isDarkMode
        ? Colors.white70
        : AppColors.lightText;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 35),

                SvgPicture.asset('assets/images/music_co_logo.svg', height: 85),

                const SizedBox(height: 45),

                Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 55,
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  'Verification Failed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  'We couldn’t verify your email address.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    color: secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'The verification code may be incorrect or expired. '
                  'Please try again or request a new code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    height: 1.5,
                    color: secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  widget.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),

                if (resendErrorMessage != null) ...[
                  const SizedBox(height: 16),

                  Text(
                    resendErrorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: Color(0xFFD93025),
                      height: 1.4,
                    ),
                  ),
                ],

                const SizedBox(height: 38),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 5,
                      shadowColor: const Color(0xFFFFE56B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Try Again',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: isLoading ? null : resendCode,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Resend Verification Code',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 35),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
