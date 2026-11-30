import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/utils/messages.dart';

void main() {
  final AppLocalizations l = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations kn = lookupAppLocalizations(const Locale('kn'));

  String message(int status, [String? code]) =>
      errorMessage(ApiException(statusCode: status, code: code), l);

  test('known server codes use their own wording', () {
    expect(message(401, 'invalid_credentials'), l.errorsInvalidCredentials);
    expect(message(429, 'account_locked'), l.errorsAccountLocked);
    expect(message(409, 'phone_taken'), l.errorsPhoneTaken);
    expect(message(403, 'branch_access_denied'), l.errorsBranchAccessDenied);
  });

  test('session codes all mean "sign in again"', () {
    for (final String code in <String>[
      'session_revoked',
      'refresh_token_reused',
      'token_expired',
      'missing_refresh_token',
    ]) {
      expect(message(401, code), l.errorsSessionEnded, reason: code);
    }
  });

  test('google failures, network, and status fallbacks', () {
    expect(message(401, 'invalid_google_token'), l.errorsGoogleFailed);
    expect(message(503, 'google_not_configured'), l.errorsGoogleFailed);
    expect(message(0, 'network'), l.errorsNetwork);
    expect(message(408), l.errorsNetwork);
    expect(message(422), l.errorsValidationError);
    expect(message(404), l.errorsNotFound);
    expect(message(429), l.errorsRateLimited);
    expect(message(500, 'something_new'), l.errorsGeneric);
    expect(errorMessage(Exception('x'), l), l.errorsGeneric);
  });

  test('messages are translated', () {
    expect(
      errorMessage(
        const ApiException(statusCode: 401, code: 'invalid_credentials'),
        kn,
      ),
      kn.errorsInvalidCredentials,
    );
    expect(kn.errorsInvalidCredentials, isNot(l.errorsInvalidCredentials));
  });

  test('every errors.* string from the web client has a code mapping', () {
    final Map<String, dynamic> arb =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    final Iterable<String> codes = arb.keys
        .where((String k) => k.startsWith('errors'))
        .map(
          (String k) => k
              .substring('errors'.length)
              .replaceAllMapped(
                RegExp('[A-Z]'),
                (Match m) => '_${m.group(0)!.toLowerCase()}',
              )
              .substring(1),
        );
    for (final String code in codes) {
      expect(knownErrorMessage(code, l), isNotNull, reason: code);
    }
  });

  test('validation keys map to text', () {
    expect(validationMessage('phone', l), l.validationPhone);
    expect(validationMessage('weakPassword', l), l.errorsWeakPassword);
    expect(validationMessage('unknown', l), l.validationRequired);
  });
}
