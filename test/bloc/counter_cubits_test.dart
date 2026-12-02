import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/bloc/collect/collect_cubit.dart';
import 'package:pharmacash_mobile/bloc/give/give_cubit.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/models/money.dart';

import '../rewards_fixtures.dart';

const String knownPhone = '+919900112233';
const String newPhone = '+919811122233';

/// In-memory counter API. Queue errors to make the next call fail.
class FakeCounterRepository implements CounterRepository {
  int balancePaise = 150000;
  int walletCalls = 0;
  final List<String> giveIds = <String>[];
  final List<String> redeemIds = <String>[];
  final List<String> confirmIds = <String>[];
  final List<String?> confirmCodes = <String?>[];
  final List<String> scanned = <String>[];
  final List<ApiException> giveErrors = <ApiException>[];
  final List<ApiException> qrErrors = <ApiException>[];
  final List<ApiException> redeemErrors = <ApiException>[];
  final List<ApiException> confirmErrors = <ApiException>[];
  ConfirmChannel channel = ConfirmChannel.whatsapp;

  @override
  Future<MyWallet> myWallet() async {
    walletCalls++;
    return walletFixture(balance: balancePaise);
  }

  @override
  Future<CustomerLookup> lookup(String phone) async => CustomerLookup(
    activationEnabled: true,
    customer: phone == knownPhone ? customerSummary() : null,
  );

  @override
  Future<GiveResult> give({
    required String phone,
    required int amountPaise,
    required String requestId,
    String? customerName,
  }) async {
    giveIds.add(requestId);
    if (giveErrors.isNotEmpty) throw giveErrors.removeAt(0);
    balancePaise -= amountPaise;
    return giveResult(amount: amountPaise, balance: balancePaise);
  }

  @override
  Future<CancelGiveResult> cancelGive(String creditId) async {
    balancePaise += 5000;
    return CancelGiveResult.fromJson(<String, dynamic>{
      'credit': creditJson(),
      'staff_balance_paise': balancePaise,
    });
  }

  @override
  Future<ActivationCode> activationCode(String phone) async =>
      ActivationCode.fromJson(<String, dynamic>{
        'code': 'ABCD-2345',
        'expires_at': '2026-12-02T10:00:00Z',
        'customer': customerSummaryJson(activated: false),
      });

  @override
  Future<QrLookup> qrLookup(String qrToken) async {
    scanned.add(qrToken);
    if (qrErrors.isNotEmpty) throw qrErrors.removeAt(0);
    return QrLookup(
      customer: customerSummary(),
      qrExpiresAt: DateTime.utc(2026, 12, 1, 10, 3),
    );
  }

  @override
  Future<Redemption> redeemQr({
    required String qrToken,
    required int amountPaise,
    required String requestId,
  }) async {
    redeemIds.add(requestId);
    if (redeemErrors.isNotEmpty) throw redeemErrors.removeAt(0);
    return redemption(amount: amountPaise, left: 12000 - amountPaise);
  }

  @override
  Future<PhoneRedeemStart> startPhone({
    required String phone,
    required int amountPaise,
  }) async => PhoneRedeemStart(
    challengeId: 'ch-1',
    channel: channel,
    expiresIn: 300,
    customer: customerSummary(),
  );

  @override
  Future<Redemption> confirmPhone({
    required String challengeId,
    required String requestId,
    String? code,
    String? pin,
  }) async {
    confirmIds.add(requestId);
    confirmCodes.add(code ?? pin);
    if (confirmErrors.isNotEmpty) throw confirmErrors.removeAt(0);
    return redemption();
  }
}

void main() {
  late FakeCounterRepository repo;

  setUp(() => repo = FakeCounterRepository());

  group('GiveCubit', () {
    test('phone → amount → give: stamped result and new balance', () async {
      final GiveCubit cubit = GiveCubit(repository: repo);
      await cubit.loadWallet();
      expect(cubit.state.balancePaise, 150000);
      expect(cubit.state.limitPaise, 50000, reason: 'owner limit is lower');

      await cubit.findCustomer(knownPhone);
      expect(cubit.state.step, GiveStep.amount);
      expect(cubit.state.lookup?.customer?.fullName, 'Ravi Kumar');

      cubit.setAmount(5000);
      await cubit.give();
      expect(cubit.state.step, GiveStep.done);
      expect(cubit.state.result?.credit.amountPaise, 5000);
      expect(cubit.state.balancePaise, 145000);
      expect(cubit.state.error, isNull);
      expect(repo.giveIds, hasLength(1));
      await cubit.close();
    });

    test('insufficient_float: stays on the amount step, refreshes the '
        'balance, and a retry reuses the request id', () async {
      final GiveCubit cubit = GiveCubit(repository: repo);
      repo.giveErrors.add(
        const ApiException(statusCode: 409, code: 'insufficient_float'),
      );
      await cubit.findCustomer(knownPhone);
      cubit.setAmount(5000);
      await cubit.give();
      await pumpEventQueue();

      expect(cubit.state.step, GiveStep.amount);
      expect(cubit.state.error?.code, 'insufficient_float');
      expect(repo.walletCalls, 1, reason: 'balance re-checked');

      await cubit.give();
      expect(cubit.state.step, GiveStep.done);
      expect(repo.giveIds, hasLength(2));
      expect(repo.giveIds[1], repo.giveIds[0], reason: 'same submission');
      await cubit.close();
    });

    test('changing the amount after a failure is a new request id', () async {
      final GiveCubit cubit = GiveCubit(repository: repo);
      repo.giveErrors.add(const ApiException(statusCode: 0, code: 'network'));
      await cubit.findCustomer(knownPhone);
      cubit.setAmount(5000);
      await cubit.give();
      cubit.setAmount(2000);
      await cubit.give();
      expect(repo.giveIds[1], isNot(repo.giveIds[0]));
      await cubit.close();
    });

    test('new customer: app code offered after the give; undo goes back '
        'to the amount step', () async {
      final GiveCubit cubit = GiveCubit(repository: repo);
      await cubit.findCustomer(newPhone);
      expect(cubit.state.lookup?.customer, isNull);
      cubit.setAmount(5000);
      await cubit.give(customerName: 'Asha');
      expect(cubit.state.canShareAppCode, isTrue);

      await cubit.requestAppCode();
      expect(cubit.state.appCode?.code, 'ABCD-2345');

      expect(await cubit.undo(), isTrue);
      expect(cubit.state.step, GiveStep.amount);
      expect(cubit.state.result, isNull);
      expect(cubit.state.balancePaise, 150000);
      await cubit.close();
    });
  });

  group('CollectCubit', () {
    test('QR: scan → amount → take → paid, with what is left', () async {
      final CollectCubit cubit = CollectCubit(repository: repo);
      await cubit.scanned('qr-token-1');
      expect(cubit.state.step, CollectStep.amount);
      expect(cubit.state.customer?.availablePaise, 12000);

      cubit.setAmount(2000);
      await cubit.take();
      expect(cubit.state.step, CollectStep.done);
      expect(cubit.state.result?.amountPaise, 2000);
      expect(cubit.state.result?.customer.availablePaise, 10000);
      expect(repo.redeemIds, hasLength(1));
      await cubit.close();
    });

    test('a bad scan pauses scanning until the error is cleared', () async {
      final CollectCubit cubit = CollectCubit(repository: repo);
      repo.qrErrors.add(
        const ApiException(statusCode: 422, code: 'qr_invalid'),
      );
      await cubit.scanned('garbage');
      expect(cubit.state.error?.code, 'qr_invalid');

      await cubit.scanned('garbage'); // camera keeps seeing it: ignored
      expect(repo.scanned, hasLength(1));

      cubit.clearError();
      await cubit.scanned('qr-token-2');
      expect(cubit.state.step, CollectStep.amount);
      await cubit.close();
    });

    test('an expired QR at payment time goes back to the camera', () async {
      final CollectCubit cubit = CollectCubit(repository: repo);
      repo.redeemErrors.add(
        const ApiException(statusCode: 422, code: 'qr_expired'),
      );
      await cubit.scanned('qr-token-1');
      cubit.setAmount(2000);
      await cubit.take();
      expect(cubit.state.step, CollectStep.identify);
      expect(cubit.state.mode, CollectMode.qr);
      expect(cubit.state.error?.code, 'qr_expired');
      await cubit.close();
    });

    test('phone + WhatsApp code: lookup → amount → code → paid; a wrong '
        'code retried keeps the request id', () async {
      final CollectCubit cubit = CollectCubit(repository: repo)
        ..setMode(CollectMode.phone);
      await cubit.findByPhone(knownPhone);
      expect(cubit.state.step, CollectStep.amount);

      cubit.setAmount(2000);
      await cubit.take();
      expect(cubit.state.step, CollectStep.verify);
      expect(cubit.state.challenge?.channel, ConfirmChannel.whatsapp);
      expect(cubit.state.challengeExpiresAt, isNotNull);

      repo.confirmErrors.add(
        const ApiException(statusCode: 400, code: 'otp_invalid'),
      );
      await cubit.confirm(code: '111111');
      expect(cubit.state.step, CollectStep.verify);
      expect(cubit.state.error?.code, 'otp_invalid');

      await cubit.confirm(code: '123456');
      expect(cubit.state.step, CollectStep.done);
      expect(repo.confirmCodes, <String?>['111111', '123456']);
      expect(repo.confirmIds[1], repo.confirmIds[0]);
      await cubit.close();
    });

    test('phone + PIN: too many wrong PINs ends the attempt', () async {
      repo.channel = ConfirmChannel.pin;
      final CollectCubit cubit = CollectCubit(repository: repo)
        ..setMode(CollectMode.phone);
      await cubit.findByPhone(knownPhone);
      cubit.setAmount(2000);
      await cubit.take();
      expect(cubit.state.challenge?.channel, ConfirmChannel.pin);

      repo.confirmErrors.add(
        const ApiException(statusCode: 429, code: 'pin_locked'),
      );
      await cubit.confirm(pin: '2580');
      expect(cubit.state.step, CollectStep.amount);
      expect(cubit.state.challenge, isNull);
      expect(cubit.state.error?.code, 'pin_locked');
      await cubit.close();
    });

    test('an unknown number says there is no wallet yet', () async {
      final CollectCubit cubit = CollectCubit(repository: repo)
        ..setMode(CollectMode.phone);
      await cubit.findByPhone(newPhone);
      expect(cubit.state.step, CollectStep.identify);
      expect(cubit.state.error?.code, 'customer_not_found');
      await cubit.close();
    });
  });
}
