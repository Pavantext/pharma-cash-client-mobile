import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/data/money_repository.dart';
import 'package:pharmacash_mobile/models/money.dart';

part 'ledger_state.dart';

/// Every money movement, newest first, with a kind filter and "Load more".
class LedgerCubit extends Cubit<LedgerState> {
  LedgerCubit({required this._repository}) : super(const LedgerState());

  final MoneyRepository _repository;

  Future<void> load() async {
    final LedgerKind? kind = state.kind;
    emit(LedgerState(status: LedgerStatus.loading, kind: kind));
    try {
      final LedgerPage page = await _repository.ledger(kind: kind);
      if (isClosed || state.kind != kind) return;
      emit(
        LedgerState(
          status: LedgerStatus.ready,
          kind: kind,
          entries: page.entries,
          nextBefore: page.nextBefore,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed || state.kind != kind) return;
      emit(LedgerState(status: LedgerStatus.failure, kind: kind, error: error));
    }
  }

  /// null shows every kind.
  Future<void> setKind(LedgerKind? kind) async {
    if (kind == state.kind && state.status != LedgerStatus.failure) return;
    emit(LedgerState(kind: kind));
    await load();
  }

  Future<void> loadMore() async {
    final String? before = state.nextBefore;
    if (before == null || state.loadingMore) return;
    final LedgerKind? kind = state.kind;
    emit(state.copyWith(loadingMore: true));
    try {
      final LedgerPage page = await _repository.ledger(
        kind: kind,
        before: before,
      );
      if (isClosed || state.kind != kind) return;
      emit(
        LedgerState(
          status: LedgerStatus.ready,
          kind: kind,
          entries: <LedgerEntry>[...state.entries, ...page.entries],
          nextBefore: page.nextBefore,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(loadingMore: false, error: error));
    }
  }

  /// Reverse a customer payment. Throws [ApiException] for the sheet.
  Future<void> reverse(LedgerEntry entry, String reason) async {
    final String? redemptionId = entry.redemptionId;
    if (redemptionId == null) return;
    await _busy(entry, () => _repository.reverse(redemptionId, reason));
  }

  /// Undo a give still on hold. Throws [ApiException].
  Future<void> undo(LedgerEntry entry) async {
    final String? creditId = entry.lotId;
    if (creditId == null) return;
    await _busy(entry, () => _repository.cancelGive(creditId));
  }

  Future<void> _busy(LedgerEntry entry, Future<Object> Function() call) async {
    emit(state.copyWith(busyId: entry.id));
    try {
      await call();
      await load();
    } finally {
      if (!isClosed && state.busyId != null) {
        emit(state.copyWith(clearBusy: true));
      }
    }
  }
}
