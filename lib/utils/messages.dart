import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

const Set<String> _sessionEndedCodes = <String>{
  'session_revoked',
  'session_expired',
  'invalid_refresh_token',
  'missing_refresh_token',
  'refresh_token_reused',
  'token_expired',
  'invalid_token',
  'not_authenticated',
};

const Set<String> _googleFailureCodes = <String>{
  'invalid_google_token',
  'google_not_configured',
};

/// Server error codes the app has its own wording for.
String? knownErrorMessage(String code, AppLocalizations l) => switch (code) {
  'invalid_credentials' => l.errorsInvalidCredentials,
  'account_locked' => l.errorsAccountLocked,
  'account_disabled' => l.errorsAccountDisabled,
  'rate_limited' => l.errorsRateLimited,
  'no_branch_access' => l.errorsNoBranchAccess,
  'branch_access_denied' => l.errorsBranchAccessDenied,
  'branch_not_selected' => l.errorsBranchNotSelected,
  'password_change_required' => l.errorsPasswordChangeRequired,
  'invalid_current_password' => l.errorsInvalidCurrentPassword,
  'weak_password' => l.errorsWeakPassword,
  'no_password_set' => l.errorsNoPasswordSet,
  'phone_taken' => l.errorsPhoneTaken,
  'email_taken' => l.errorsEmailTaken,
  'branch_code_taken' => l.errorsBranchCodeTaken,
  'last_admin' => l.errorsLastAdmin,
  'cannot_modify_self' => l.errorsCannotModifySelf,
  'admin_required' => l.errorsAdminRequired,
  'google_account_not_registered' => l.errorsGoogleAccountNotRegistered,
  'google_email_not_verified' => l.errorsGoogleEmailNotVerified,
  'google_failed' => l.errorsGoogleFailed,
  'session_ended' => l.errorsSessionEnded,
  'origin_not_allowed' => l.errorsOriginNotAllowed,
  'validation_error' => l.errorsValidationError,
  'not_found' => l.errorsNotFound,
  'network' => l.errorsNetwork,
  'generic' => l.errorsGeneric,
  // Rewards
  'insufficient_float' => l.errorsInsufficientFloat,
  'amount_too_large' => l.errorsAmountTooLarge,
  'cannot_give_to_self' => l.errorsCannotGiveToSelf,
  'insufficient_balance' => l.errorsInsufficientBalance,
  'qr_invalid' => l.errorsQrInvalid,
  'qr_expired' => l.errorsQrExpired,
  'qr_used' => l.errorsQrUsed,
  'otp_invalid' => l.errorsOtpInvalid,
  'otp_expired' => l.errorsOtpExpired,
  'otp_too_many_attempts' => l.errorsOtpTooManyAttempts,
  'otp_rate_limited' => l.errorsOtpRateLimited,
  'otp_send_failed' => l.errorsOtpSendFailed,
  'pin_invalid' => l.errorsPinInvalid,
  'pin_locked' => l.errorsPinLocked,
  'pin_not_set' => l.errorsPinNotSet,
  'customer_not_found' => l.errorsCustomerNotFound,
  'channel_disabled' => l.errorsChannelDisabled,
  'credit_not_cancellable' => l.errorsCreditNotCancellable,
  'credit_already_cancelled' => l.errorsCreditAlreadyCancelled,
  'redemption_already_reversed' => l.errorsRedemptionAlreadyReversed,
  'duplicate_request' => l.errorsDuplicateRequest,
  'activation_invalid' => l.errorsActivationInvalid,
  'activation_expired' => l.errorsActivationExpired,
  'weak_pin' => l.errorsWeakPin,
  _ => null,
};

/// User-facing text for any failure, in the current language.
/// Same mapping as the web client's lib/errors/messages.ts.
String errorMessage(Object? error, AppLocalizations l) {
  if (error is! ApiException) return l.errorsGeneric;
  final String? code = error.code;
  if (error.isNetwork) return l.errorsNetwork;
  if (code != null) {
    final String? known = knownErrorMessage(code, l);
    if (known != null) return known;
    if (_sessionEndedCodes.contains(code)) return l.errorsSessionEnded;
    if (_googleFailureCodes.contains(code)) return l.errorsGoogleFailed;
  }
  return switch (error.statusCode) {
    404 => l.errorsNotFound,
    422 => l.errorsValidationError,
    429 => l.errorsRateLimited,
    _ => l.errorsGeneric,
  };
}

/// Same as [errorMessage], with customer sign-in wording: a wrong PIN
/// sign-in says "number and PIN don't match" rather than the staff text.
String customerErrorMessage(Object? error, AppLocalizations l) {
  if (error is ApiException && error.code == 'invalid_credentials') {
    return l.customerPinLoginFailed;
  }
  return errorMessage(error, l);
}

/// Client-side validation keys (from utils/validation.dart) → text.
String validationMessage(String key, AppLocalizations l) => switch (key) {
  'phone' => l.validationPhone,
  'name' => l.validationName,
  'email' => l.validationEmail,
  'branchCode' => l.validationBranchCode,
  'branchesRequired' => l.validationBranchesRequired,
  'weakPassword' => l.errorsWeakPassword,
  'pin' => l.validationPin,
  'weakPin' => l.errorsWeakPin,
  'amount' => l.validationAmount,
  'otp' => l.validationOtp,
  'activationCode' => l.validationActivationCode,
  _ => l.validationRequired,
};

String passwordRuleLabel(PasswordRuleId id, AppLocalizations l) => switch (id) {
  PasswordRuleId.length => l.passwordRulesLength,
  PasswordRuleId.notDigits => l.passwordRulesNotDigits,
  PasswordRuleId.noPhone => l.passwordRulesNoPhone,
  PasswordRuleId.noSpaces => l.passwordRulesNoSpaces,
  PasswordRuleId.different => l.passwordRulesDifferent,
  PasswordRuleId.matches => l.passwordRulesMatches,
};

/// [errorMessage] for an optional error (null when there is none).
String? errorTextOrNull(Object? error, AppLocalizations l) =>
    error == null ? null : errorMessage(error, l);
