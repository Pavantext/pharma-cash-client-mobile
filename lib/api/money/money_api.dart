import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/money.dart';

/// Staff balances, the ledger and the owner's report.
class MoneyApi extends ApiBase {
  const MoneyApi({required super.dio});

  Future<MyWallet> myWallet() async =>
      MyWallet.fromJson(await getMap(Endpoints.myWallet));

  Future<Program> program() async =>
      Program.fromJson(await getMap(Endpoints.program));

  Future<Program> setMaxGive(int? maxGivePaise) async => Program.fromJson(
    await patchMap(
      Endpoints.program,
      body: <String, dynamic>{'max_give_paise': maxGivePaise},
    ),
  );

  Future<List<StaffWallet>> staffWallets() async => (await getList(
    Endpoints.staffWallets,
  )).map(StaffWallet.fromJson).toList();

  Future<MoveResult> issue({
    required String userId,
    required int amountPaise,
    required String requestId,
    String? note,
  }) => _move(Endpoints.issue(userId), amountPaise, requestId, note);

  Future<MoveResult> recall({
    required String userId,
    required int amountPaise,
    required String requestId,
    String? note,
  }) => _move(Endpoints.recall(userId), amountPaise, requestId, note);

  Future<MoveResult> _move(
    String path,
    int amountPaise,
    String requestId,
    String? note,
  ) async {
    final String? trimmed = note?.trim();
    return MoveResult.fromJson(
      await postMap(
        path,
        body: <String, dynamic>{
          'amount_paise': amountPaise,
          'request_id': requestId,
          if (trimmed != null && trimmed.isNotEmpty) 'note': trimmed,
        },
      ),
    );
  }

  Future<LedgerPage> ledger({
    LedgerKind? kind,
    String? staffUserId,
    String? branchId,
    String? before,
    int limit = 30,
  }) async => LedgerPage.fromJson(
    await getMap(
      Endpoints.ledger,
      query: <String, dynamic>{
        if (kind != null) 'kind': kind.toJson(),
        'staff_user_id': ?staffUserId,
        'branch_id': ?branchId,
        'before': ?before,
        'limit': limit,
      },
    ),
  );

  Future<ReportSummary> summary({int days = 30}) async =>
      ReportSummary.fromJson(
        await getMap(
          Endpoints.reportSummary,
          query: <String, dynamic>{'days': days},
        ),
      );
}
