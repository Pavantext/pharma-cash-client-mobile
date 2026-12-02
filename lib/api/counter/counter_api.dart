import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/money.dart';

/// Counter work: give rupees, take payments, activation codes.
class CounterApi extends ApiBase {
  const CounterApi({required super.dio});

  Future<CustomerLookup> lookup(String phone) async => CustomerLookup.fromJson(
    await postMap(
      Endpoints.customerLookup,
      body: <String, dynamic>{'phone': phone},
    ),
  );

  Future<GiveResult> give({
    required String phone,
    required int amountPaise,
    required String requestId,
    String? customerName,
  }) async {
    final String? name = customerName?.trim();
    return GiveResult.fromJson(
      await postMap(
        Endpoints.credits,
        body: <String, dynamic>{
          'phone': phone,
          'amount_paise': amountPaise,
          'request_id': requestId,
          if (name != null && name.length >= 2) 'customer_name': name,
        },
      ),
    );
  }

  Future<CancelGiveResult> cancelGive(String creditId) async =>
      CancelGiveResult.fromJson(
        await postMap(Endpoints.cancelCredit(creditId)),
      );

  Future<ActivationCode> activationCode(String phone) async =>
      ActivationCode.fromJson(
        await postMap(
          Endpoints.activationCode,
          body: <String, dynamic>{'phone': phone},
        ),
      );

  Future<QrLookup> qrLookup(String qrToken) async => QrLookup.fromJson(
    await postMap(
      Endpoints.qrLookup,
      body: <String, dynamic>{'qr_token': qrToken},
    ),
  );

  Future<Redemption> redeemQr({
    required String qrToken,
    required int amountPaise,
    required String requestId,
  }) async => Redemption.fromJson(
    await postMap(
      Endpoints.redeemQr,
      body: <String, dynamic>{
        'qr_token': qrToken,
        'amount_paise': amountPaise,
        'request_id': requestId,
      },
    ),
  );

  Future<PhoneRedeemStart> startPhone({
    required String phone,
    required int amountPaise,
  }) async => PhoneRedeemStart.fromJson(
    await postMap(
      Endpoints.phoneStart,
      body: <String, dynamic>{'phone': phone, 'amount_paise': amountPaise},
    ),
  );

  Future<Redemption> confirmPhone({
    required String challengeId,
    required String requestId,
    String? code,
    String? pin,
  }) async => Redemption.fromJson(
    await postMap(
      Endpoints.phoneConfirm,
      body: <String, dynamic>{
        'challenge_id': challengeId,
        'request_id': requestId,
        'code': ?code,
        'pin': ?pin,
      },
    ),
  );

  Future<Redemption> reverse(String redemptionId, String reason) async =>
      Redemption.fromJson(
        await postMap(
          Endpoints.reverseRedemption(redemptionId),
          body: <String, dynamic>{'reason': reason},
        ),
      );
}
