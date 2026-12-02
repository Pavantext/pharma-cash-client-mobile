import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/money.dart';

/// What the counter screens (give, take payment, my wallet) need from the
/// server. An interface so tests can use a fake.
abstract interface class CounterRepository {
  Future<MyWallet> myWallet();

  Future<CustomerLookup> lookup(String phone);

  Future<GiveResult> give({
    required String phone,
    required int amountPaise,
    required String requestId,
    String? customerName,
  });

  Future<CancelGiveResult> cancelGive(String creditId);

  Future<ActivationCode> activationCode(String phone);

  Future<QrLookup> qrLookup(String qrToken);

  Future<Redemption> redeemQr({
    required String qrToken,
    required int amountPaise,
    required String requestId,
  });

  Future<PhoneRedeemStart> startPhone({
    required String phone,
    required int amountPaise,
  });

  Future<Redemption> confirmPhone({
    required String challengeId,
    required String requestId,
    String? code,
    String? pin,
  });
}

class ApiCounterRepository implements CounterRepository {
  ApiCounterRepository(this._api);

  final PharmaCashApiClient _api;

  @override
  Future<MyWallet> myWallet() => _api.money.myWallet();

  @override
  Future<CustomerLookup> lookup(String phone) => _api.counter.lookup(phone);

  @override
  Future<GiveResult> give({
    required String phone,
    required int amountPaise,
    required String requestId,
    String? customerName,
  }) => _api.counter.give(
    phone: phone,
    amountPaise: amountPaise,
    requestId: requestId,
    customerName: customerName,
  );

  @override
  Future<CancelGiveResult> cancelGive(String creditId) =>
      _api.counter.cancelGive(creditId);

  @override
  Future<ActivationCode> activationCode(String phone) =>
      _api.counter.activationCode(phone);

  @override
  Future<QrLookup> qrLookup(String qrToken) => _api.counter.qrLookup(qrToken);

  @override
  Future<Redemption> redeemQr({
    required String qrToken,
    required int amountPaise,
    required String requestId,
  }) => _api.counter.redeemQr(
    qrToken: qrToken,
    amountPaise: amountPaise,
    requestId: requestId,
  );

  @override
  Future<PhoneRedeemStart> startPhone({
    required String phone,
    required int amountPaise,
  }) => _api.counter.startPhone(phone: phone, amountPaise: amountPaise);

  @override
  Future<Redemption> confirmPhone({
    required String challengeId,
    required String requestId,
    String? code,
    String? pin,
  }) => _api.counter.confirmPhone(
    challengeId: challengeId,
    requestId: requestId,
    code: code,
    pin: pin,
  );
}
