import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/money.dart';

/// What the owner's Money tab needs from the server.
abstract interface class MoneyRepository {
  Future<ReportSummary> summary({required int days});

  Future<List<StaffWallet>> staffWallets();

  Future<Program> program();

  Future<Program> setMaxGive(int? maxGivePaise);

  Future<MoveResult> issue({
    required String userId,
    required int amountPaise,
    required String requestId,
    String? note,
  });

  Future<MoveResult> recall({
    required String userId,
    required int amountPaise,
    required String requestId,
    String? note,
  });

  Future<LedgerPage> ledger({LedgerKind? kind, String? before});

  Future<Redemption> reverse(String redemptionId, String reason);

  Future<CancelGiveResult> cancelGive(String creditId);
}

class ApiMoneyRepository implements MoneyRepository {
  ApiMoneyRepository(this._api);

  final PharmaCashApiClient _api;

  @override
  Future<ReportSummary> summary({required int days}) =>
      _api.money.summary(days: days);

  @override
  Future<List<StaffWallet>> staffWallets() => _api.money.staffWallets();

  @override
  Future<Program> program() => _api.money.program();

  @override
  Future<Program> setMaxGive(int? maxGivePaise) =>
      _api.money.setMaxGive(maxGivePaise);

  @override
  Future<MoveResult> issue({
    required String userId,
    required int amountPaise,
    required String requestId,
    String? note,
  }) => _api.money.issue(
    userId: userId,
    amountPaise: amountPaise,
    requestId: requestId,
    note: note,
  );

  @override
  Future<MoveResult> recall({
    required String userId,
    required int amountPaise,
    required String requestId,
    String? note,
  }) => _api.money.recall(
    userId: userId,
    amountPaise: amountPaise,
    requestId: requestId,
    note: note,
  );

  @override
  Future<LedgerPage> ledger({LedgerKind? kind, String? before}) =>
      _api.money.ledger(kind: kind, before: before);

  @override
  Future<Redemption> reverse(String redemptionId, String reason) =>
      _api.counter.reverse(redemptionId, reason);

  @override
  Future<CancelGiveResult> cancelGive(String creditId) =>
      _api.counter.cancelGive(creditId);
}
