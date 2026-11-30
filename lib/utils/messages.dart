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

/// Client-side validation keys (from utils/validation.dart) → text.
String validationMessage(String key, AppLocalizations l) => switch (key) {
  'phone' => l.validationPhone,
  'name' => l.validationName,
  'email' => l.validationEmail,
  'branchCode' => l.validationBranchCode,
  'branchesRequired' => l.validationBranchesRequired,
  'weakPassword' => l.errorsWeakPassword,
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
