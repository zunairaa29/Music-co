import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/foundation.dart';

/// Tracks which unverified email IDs have already had an initial verification
/// code sent during the current app session.
class VerificationSessionTracker {
  VerificationSessionTracker._();

  static final Set<String> _initialCodeSentForEmailIds = <String>{};

  static bool hasSentInitialCode(String emailId) =>
      _initialCodeSentForEmailIds.contains(emailId);

  static void markInitialCodeSent(String emailId) {
    _initialCodeSentForEmailIds.add(emailId);
  }

  static void clear() {
    _initialCodeSentForEmailIds.clear();
  }
}

/// Returns the user's primary email, falling back to the first email.
clerk.Email? primaryEmailOf(clerk.User? user) {
  if (user == null) return null;

  final emails = user.emailAddresses;

  if (emails == null || emails.isEmpty) return null;

  final primaryId = user.primaryEmailAddressId;

  if (primaryId != null) {
    for (final email in emails) {
      if (email.id == primaryId) return email;
    }
  }

  return emails.first;
}

/// Returns true only when the primary email is verified by Clerk.
bool isPrimaryEmailVerified(clerk.User? user) {
  final email = primaryEmailOf(user);
  return email != null && email.isVerified;
}

/// Checks whether an error contains a specific Clerk error code.
bool hasClerkErrorCode(Object error, String code) {
  if (error is clerk.ClerkError) {
    return error.errors?.errors?.any((item) => item.code == code) ?? false;
  }

  return false;
}

bool isDuplicateEmailError(Object error) =>
    hasClerkErrorCode(error, 'form_identifier_exists');

bool isIncorrectPasswordError(Object error) =>
    hasClerkErrorCode(error, 'form_password_incorrect');

bool isAccountNotFoundError(Object error) =>
    hasClerkErrorCode(error, 'form_identifier_not_found');

bool isPasswordFieldError(Object error) =>
    hasClerkErrorCode(error, 'form_password_pwned') ||
    hasClerkErrorCode(error, 'form_password_length_too_short') ||
    hasClerkErrorCode(error, 'form_password_validation_failed') ||
    hasClerkErrorCode(error, 'form_password_not_strong_enough') ||
    hasClerkErrorCode(error, 'form_password_size_in_bytes_exceeded');

bool isInvalidVerificationCodeError(Object error) =>
    hasClerkErrorCode(error, 'form_code_incorrect') ||
    hasClerkErrorCode(error, 'verification_failed') ||
    hasClerkErrorCode(error, 'form_param_format_invalid') ||
    hasClerkErrorCode(error, 'form_param_nil');

/// Returns true when Clerk reports that the sign-up session no longer exists
/// server-side (expired or was never created for this ID).
bool isSignUpSessionExpiredError(Object error) =>
    hasClerkErrorCode(error, 'resource_not_found') ||
    hasClerkErrorCode(error, 'not_found') ||
    hasClerkErrorCode(error, 'sign_up_not_found') ||
    hasClerkErrorCode(error, 'client_state_invalid') ||
    _errorMessageContains(error, 'sign_up') ||
    _errorMessageContains(error, 'sign up');

/// Checks whether the raw error message contains [fragment] (case-insensitive).
/// Used as a last-resort fallback when Clerk returns non-standard error codes.
bool _errorMessageContains(Object error, String fragment) {
  if (error is clerk.ClerkError) {
    final msg = error.message.toLowerCase();
    return msg.contains(fragment.toLowerCase());
  }
  final msg = error.toString().toLowerCase();
  return msg.contains(fragment.toLowerCase());
}

/// Extracts a Clerk error from an API response.
clerk.ClerkError? clerkErrorFromResponse(clerk.ApiResponse response) {
  if (!response.isError) return null;

  final collection = response.errorCollection;

  return clerk.ClerkError.from(collection);
}

/// Maps signup errors to user-friendly messages.
String friendlySignUpError(Object error) {
  if (isDuplicateEmailError(error)) {
    return 'This email is already registered. Please use another email.';
  }

  if (hasClerkErrorCode(error, 'form_password_pwned')) {
    return 'This password has appeared in a data breach. Please choose another.';
  }

  if (hasClerkErrorCode(error, 'form_password_length_too_short')) {
    return 'Password must be at least 8 characters.';
  }

  if (hasClerkErrorCode(error, 'form_password_not_strong_enough') ||
      hasClerkErrorCode(error, 'form_password_validation_failed')) {
    return 'Please choose a stronger password.';
  }

  if (hasClerkErrorCode(error, 'form_param_format_invalid')) {
    return 'Please enter a valid email address.';
  }

  if (hasClerkErrorCode(error, 'too_many_requests')) {
    return 'Too many attempts. Please try again in a moment.';
  }

  if (hasClerkErrorCode(error, 'socket_exception')) {
    return 'Network error. Please check your internet connection.';
  }

  return 'Unable to create your account right now. Please try again.';
}

/// Maps login errors to user-friendly messages.
String friendlyLoginError(Object error) {
  if (isIncorrectPasswordError(error)) {
    return 'Incorrect password. Please try again.';
  }

  if (isAccountNotFoundError(error)) {
    return 'No account found with this email.';
  }

  if (hasClerkErrorCode(error, 'user_locked')) {
    return 'Your account is temporarily locked. Please try again later.';
  }

  if (hasClerkErrorCode(error, 'too_many_requests')) {
    return 'Too many attempts. Please try again in a moment.';
  }

  if (hasClerkErrorCode(error, 'form_param_format_invalid')) {
    return 'Please enter a valid email address.';
  }

  if (hasClerkErrorCode(error, 'socket_exception')) {
    return 'Network error. Please check your internet connection.';
  }

  return 'Incorrect email or password. Please try again.';
}

/// Maps verification errors to user-friendly messages.
String friendlyVerificationError(Object error) {
  if (hasClerkErrorCode(error, 'verification_expired')) {
    return 'This verification code has expired. Please request a new code.';
  }

  if (hasClerkErrorCode(error, 'too_many_requests')) {
    return 'Too many attempts. Please try again in a moment.';
  }

  if (hasClerkErrorCode(error, 'socket_exception')) {
    return 'Network error. Please check your internet connection.';
  }

  return 'Invalid verification code. Please try again.';
}

/// Maps resend errors to user-friendly messages.
String friendlyResendError(Object error) {
  if (isSignUpSessionExpiredError(error)) {
    return 'Your session has expired. Please go back and sign up again.';
  }

  if (hasClerkErrorCode(error, 'too_many_requests')) {
    return 'Too many code requests. Please try again shortly.';
  }

  if (hasClerkErrorCode(error, 'socket_exception')) {
    return 'Network error. Please check your internet connection.';
  }

  return 'Unable to send a new code right now. Please try again.';
}

/// Result of attempting to send or resend a verification code.
class SendCodeResult {
  const SendCodeResult._({required this.success, this.errorMessage});

  const SendCodeResult.ok() : this._(success: true);

  const SendCodeResult.failure(String message)
    : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
}

/// Sends or resends an email verification code through Clerk.
Future<SendCodeResult> sendEmailVerificationCode(
  ClerkAuthState authState, {
  bool isInitialSend = false,
}) async {
  try {
    final user = authState.client.user;

    // Case 1: Signed-in user with an unverified primary email.
    if (user != null) {
      final email = primaryEmailOf(user);

      if (email == null) {
        return const SendCodeResult.failure(
          'No email address found for this account.',
        );
      }

      if (email.isVerified) {
        return const SendCodeResult.ok();
      }

      if (isInitialSend &&
          VerificationSessionTracker.hasSentInitialCode(email.id)) {
        return const SendCodeResult.ok();
      }

      final resp = await authState.fetchApiResponse(
        '/me/email_addresses/${email.id}/prepare_verification',
        withSession: true,
        params: const {'strategy': 'email_code'},
      );

      if (resp.isError) {
        final err = clerkErrorFromResponse(resp);

        debugPrint('SEND USER EMAIL CODE ERROR: $err');

        return SendCodeResult.failure(
          err != null
              ? friendlyResendError(err)
              : 'Unable to send a new code right now. Please try again.',
        );
      }

      VerificationSessionTracker.markInitialCodeSent(email.id);

      return const SendCodeResult.ok();
    }

    // Case 2: Pending signup awaiting email verification.
    final signUp = authState.client.signUp;

    if (signUp == null) {
      // The pending sign-up session is no longer present in the client state.
      // This happens when the app is restarted, the session expired, or the
      // user navigated away. Direct them to restart the signup flow.
      return const SendCodeResult.failure(
        'Your session has expired. Please go back and sign up again.',
      );
    }

    final resp = await authState.fetchApiResponse(
      '/client/sign_ups/${signUp.id}/prepare_verification',
      params: const {'strategy': 'email_code'},
    );

    if (resp.isError) {
      final err = clerkErrorFromResponse(resp);

      debugPrint('SEND SIGNUP CODE ERROR: $err');

      // If the sign-up session no longer exists server-side, give a clear
      // actionable message rather than a generic "unable to send" error.
      if (err != null && isSignUpSessionExpiredError(err)) {
        return const SendCodeResult.failure(
          'Your session has expired. Please go back and sign up again.',
        );
      }

      return SendCodeResult.failure(
        err != null
            ? friendlyResendError(err)
            : 'Unable to send a new code right now. Please try again.',
      );
    }

    final updatedSignUp = authState.client.signUp;

    if (updatedSignUp == null ||
        !updatedSignUp.isVerifying(clerk.Strategy.emailCode)) {
      return const SendCodeResult.failure(
        'Unable to send a new code right now. Please try again.',
      );
    }

    VerificationSessionTracker.markInitialCodeSent(signUp.id);

    return const SendCodeResult.ok();
  } catch (error, stackTrace) {
    debugPrint('SEND CODE EXCEPTION: $error');
    debugPrint('$stackTrace');

    return SendCodeResult.failure(friendlyResendError(error));
  }
}
