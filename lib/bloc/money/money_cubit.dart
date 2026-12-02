import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/data/money_repository.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/utils/request_id.dart';

part 'money_state.dart';

/// The owner's Money tab: report slips, staff balances (send / take back)
/// and the "most per give" setting.
class MoneyCubit extends Cubit<MoneyState> {
  MoneyCubit({required this._repository}) : super(const MoneyState());

  final MoneyRepository _repository;

  /// One request id per send / take back, reused if that one is retried.
  final RequestIdKeeper _keeper = RequestIdKeeper();

  Future<void> load() async {
    emit(state.copyWith(status: MoneyStatus.loading));
    try {
      final Future<ReportSummary> summary = _repository.summary(
        days: state.days,
      );
      final Future<List<StaffWallet>> wallets = _repository.staffWallets();
      final Future<Program> program = _repository.program();
      await Future.wait<Object>(<Future<Object>>[summary, wallets, program]);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MoneyStatus.ready,
          summary: await summary,
          wallets: await wallets,
          program: await program,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) {
        emit(state.copyWith(status: MoneyStatus.failure, error: error));
      }
    }
  }

  /// Just the report (Home's small summary uses this).
  Future<void> loadSummary() async {
    emit(state.copyWith(status: MoneyStatus.loading));
    try {
      final ReportSummary summary = await _repository.summary(days: state.days);
      if (!isClosed) {
        emit(state.copyWith(status: MoneyStatus.ready, summary: summary));
      }
    } on ApiException catch (error) {
      if (!isClosed) {
        emit(state.copyWith(status: MoneyStatus.failure, error: error));
      }
    }
  }

  Future<void> setDays(int days) async {
    if (days == state.days) return;
    emit(state.copyWith(days: days));
    await loadSummary();
  }

  /// Send rupees to a staff member. Throws [ApiException] for the sheet.
  Future<MoveResult> issue({
    required StaffWallet to,
    required int amountPaise,
    String? note,
  }) => _move(
    kind: LedgerKind.issue,
    wallet: to,
    amountPaise: amountPaise,
    note: note,
  );

  /// Take rupees back from a staff member. Throws [ApiException].
  Future<MoveResult> recall({
    required StaffWallet from,
    required int amountPaise,
    String? note,
  }) => _move(
    kind: LedgerKind.recall,
    wallet: from,
    amountPaise: amountPaise,
    note: note,
  );

  Future<MoveResult> _move({
    required LedgerKind kind,
    required StaffWallet wallet,
    required int amountPaise,
    String? note,
  }) async {
    final String userId = wallet.user.id;
    final String requestId = _keeper.idFor((
      kind,
      userId,
      amountPaise,
      note ?? '',
    ));
    final MoveResult result = kind == LedgerKind.issue
        ? await _repository.issue(
            userId: userId,
            amountPaise: amountPaise,
            requestId: requestId,
            note: note,
          )
        : await _repository.recall(
            userId: userId,
            amountPaise: amountPaise,
            requestId: requestId,
            note: note,
          );
    _keeper.reset();
    if (!isClosed) {
      emit(
        state.copyWith(
          wallets: <StaffWallet>[
            for (final StaffWallet item in state.wallets)
              item.user.id == userId ? result.wallet : item,
          ],
        ),
      );
      unawaited(loadSummary());
    }
    return result;
  }

  /// null clears the limit. Throws [ApiException].
  Future<void> setMaxGive(int? maxGivePaise) async {
    final Program program = await _repository.setMaxGive(maxGivePaise);
    if (!isClosed) emit(state.copyWith(program: program));
  }
}
