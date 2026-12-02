part of 'ledger_cubit.dart';

enum LedgerStatus { initial, loading, ready, failure }

final class LedgerState extends Equatable {
  const LedgerState({
    this.status = LedgerStatus.initial,
    this.kind,
    this.entries = const <LedgerEntry>[],
    this.nextBefore,
    this.loadingMore = false,
    this.busyId,
    this.error,
  });

  final LedgerStatus status;

  /// Filter; null is "All".
  final LedgerKind? kind;
  final List<LedgerEntry> entries;

  /// Cursor for the next (older) page; null when there is no more.
  final String? nextBefore;
  final bool loadingMore;

  /// Entry being reversed / undone.
  final String? busyId;
  final ApiException? error;

  LedgerState copyWith({
    bool? loadingMore,
    String? busyId,
    bool clearBusy = false,
    ApiException? error,
  }) {
    return LedgerState(
      status: status,
      kind: kind,
      entries: entries,
      nextBefore: nextBefore,
      loadingMore: loadingMore ?? this.loadingMore,
      busyId: clearBusy ? null : busyId ?? this.busyId,
      error: error,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    kind,
    entries,
    nextBefore,
    loadingMore,
    busyId,
    error,
  ];
}
