part of 'money_cubit.dart';

enum MoneyStatus { initial, loading, ready, failure }

/// Report windows offered on the Money tab.
const List<int> moneyWindows = <int>[7, 30, 90];

final class MoneyState extends Equatable {
  const MoneyState({
    this.status = MoneyStatus.initial,
    this.days = 30,
    this.summary,
    this.wallets = const <StaffWallet>[],
    this.program,
    this.error,
  });

  final MoneyStatus status;
  final int days;
  final ReportSummary? summary;
  final List<StaffWallet> wallets;
  final Program? program;
  final ApiException? error;

  MoneyState copyWith({
    MoneyStatus? status,
    int? days,
    ReportSummary? summary,
    List<StaffWallet>? wallets,
    Program? program,
    ApiException? error,
  }) {
    return MoneyState(
      status: status ?? this.status,
      days: days ?? this.days,
      summary: summary ?? this.summary,
      wallets: wallets ?? this.wallets,
      program: program ?? this.program,
      // Errors never carry over: each emit says whether there is one.
      error: error,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    days,
    summary,
    wallets,
    program,
    error,
  ];
}
