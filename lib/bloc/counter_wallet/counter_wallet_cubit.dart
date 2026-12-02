import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/models/money.dart';

part 'counter_wallet_state.dart';

/// The staff member's own balance and recent movements (Home chip and the
/// "Your PharmaCash" screen), with Undo on gives still on hold.
class CounterWalletCubit extends Cubit<CounterWalletState> {
  CounterWalletCubit({required this._repository})
    : super(const CounterWalletState());

  final CounterRepository _repository;

  Future<void> load() async {
    emit(
      CounterWalletState(
        status: CounterWalletStatus.loading,
        wallet: state.wallet,
      ),
    );
    try {
      final MyWallet wallet = await _repository.myWallet();
      if (isClosed) return;
      emit(
        CounterWalletState(status: CounterWalletStatus.ready, wallet: wallet),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        CounterWalletState(
          status: CounterWalletStatus.failure,
          wallet: state.wallet,
          error: error,
        ),
      );
    }
  }

  /// Cancels a give that is still on hold. Throws [ApiException] so the
  /// screen can say why it couldn't.
  Future<CancelGiveResult> undo(LedgerEntry entry) async {
    final String? creditId = entry.lotId;
    if (creditId == null) {
      throw const ApiException(statusCode: 409, code: 'credit_not_cancellable');
    }
    emit(
      CounterWalletState(
        status: state.status,
        wallet: state.wallet,
        undoingId: entry.id,
      ),
    );
    try {
      final CancelGiveResult result = await _repository.cancelGive(creditId);
      await load();
      return result;
    } finally {
      if (!isClosed && state.undoingId != null) {
        emit(CounterWalletState(status: state.status, wallet: state.wallet));
      }
    }
  }
}
