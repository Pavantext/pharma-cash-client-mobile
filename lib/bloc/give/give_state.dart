part of 'give_cubit.dart';

enum GiveStep { phone, amount, done }

/// What the give screen is waiting on, so the right button shows a spinner.
enum GiveAction { lookup, give, undo, appCode }

const Object _keep = Object();

final class GiveState extends Equatable {
  const GiveState({
    this.step = GiveStep.phone,
    this.balancePaise,
    this.maxGivePaise,
    this.phone,
    this.lookup,
    this.amountPaise,
    this.working,
    this.error,
    this.result,
    this.appCode,
  });

  final GiveStep step;

  /// The staff member's own balance (null until loaded).
  final int? balancePaise;

  /// The owner's "most per give" setting; null means no limit.
  final int? maxGivePaise;

  /// Normalised (+91…) number of the customer being served.
  final String? phone;
  final CustomerLookup? lookup;
  final int? amountPaise;
  final GiveAction? working;
  final ApiException? error;
  final GiveResult? result;
  final ActivationCode? appCode;

  bool get busy => working != null;

  /// The most this give can be: the balance, capped by the owner's limit.
  int? get limitPaise {
    final int? balance = balancePaise;
    final int? max = maxGivePaise;
    if (balance == null) return max;
    if (max == null) return balance;
    return balance < max ? balance : max;
  }

  /// Show "App code" after a give when codes are on and the customer has
  /// not set up the app yet.
  bool get canShareAppCode {
    final GiveResult? done = result;
    return done != null &&
        (lookup?.activationEnabled ?? false) &&
        !done.customer.activated;
  }

  GiveState copyWith({
    GiveStep? step,
    Object? balancePaise = _keep,
    Object? maxGivePaise = _keep,
    Object? phone = _keep,
    Object? lookup = _keep,
    Object? amountPaise = _keep,
    Object? working = _keep,
    Object? error = _keep,
    Object? result = _keep,
    Object? appCode = _keep,
  }) {
    return GiveState(
      step: step ?? this.step,
      balancePaise: identical(balancePaise, _keep)
          ? this.balancePaise
          : balancePaise as int?,
      maxGivePaise: identical(maxGivePaise, _keep)
          ? this.maxGivePaise
          : maxGivePaise as int?,
      phone: identical(phone, _keep) ? this.phone : phone as String?,
      lookup: identical(lookup, _keep)
          ? this.lookup
          : lookup as CustomerLookup?,
      amountPaise: identical(amountPaise, _keep)
          ? this.amountPaise
          : amountPaise as int?,
      working: identical(working, _keep)
          ? this.working
          : working as GiveAction?,
      error: identical(error, _keep) ? this.error : error as ApiException?,
      result: identical(result, _keep) ? this.result : result as GiveResult?,
      appCode: identical(appCode, _keep)
          ? this.appCode
          : appCode as ActivationCode?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    step,
    balancePaise,
    maxGivePaise,
    phone,
    lookup,
    amountPaise,
    working,
    error,
    result,
    appCode,
  ];
}
