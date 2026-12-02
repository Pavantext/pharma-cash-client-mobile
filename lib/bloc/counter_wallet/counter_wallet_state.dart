part of 'counter_wallet_cubit.dart';

enum CounterWalletStatus { initial, loading, ready, failure }

final class CounterWalletState extends Equatable {
  const CounterWalletState({
    this.status = CounterWalletStatus.initial,
    this.wallet,
    this.error,
    this.undoingId,
  });

  final CounterWalletStatus status;
  final MyWallet? wallet;
  final ApiException? error;

  /// Ledger entry whose give is being undone.
  final String? undoingId;

  @override
  List<Object?> get props => <Object?>[status, wallet, error, undoingId];
}
