part of 'collect_cubit.dart';

/// How the customer is identified: their app's QR, or their phone number
/// (confirmed with a WhatsApp code or their PIN).
enum CollectMode { qr, phone }

enum CollectStep { identify, amount, verify, done }

enum CollectAction { lookup, take, start, confirm }

const Object _keep = Object();

final class CollectState extends Equatable {
  const CollectState({
    this.mode = CollectMode.qr,
    this.step = CollectStep.identify,
    this.working,
    this.error,
    this.customer,
    this.qrToken,
    this.qrExpiresAt,
    this.phone,
    this.amountPaise,
    this.challenge,
    this.challengeSentAt,
    this.result,
  });

  final CollectMode mode;
  final CollectStep step;
  final CollectAction? working;
  final ApiException? error;
  final CustomerSummary? customer;

  /// The scanned (single-use) QR token.
  final String? qrToken;
  final DateTime? qrExpiresAt;

  /// Normalised (+91…) number, phone mode only.
  final String? phone;
  final int? amountPaise;
  final PhoneRedeemStart? challenge;
  final DateTime? challengeSentAt;
  final Redemption? result;

  bool get busy => working != null;

  /// When the WhatsApp code / PIN request stops working.
  DateTime? get challengeExpiresAt {
    final PhoneRedeemStart? started = challenge;
    final DateTime? sentAt = challengeSentAt;
    if (started == null || sentAt == null) return null;
    return sentAt.add(Duration(seconds: started.expiresIn));
  }

  CollectState copyWith({
    CollectStep? step,
    Object? working = _keep,
    Object? error = _keep,
    Object? customer = _keep,
    Object? qrToken = _keep,
    Object? qrExpiresAt = _keep,
    Object? phone = _keep,
    Object? amountPaise = _keep,
    Object? challenge = _keep,
    Object? challengeSentAt = _keep,
    Object? result = _keep,
  }) {
    return CollectState(
      mode: mode,
      step: step ?? this.step,
      working: identical(working, _keep)
          ? this.working
          : working as CollectAction?,
      error: identical(error, _keep) ? this.error : error as ApiException?,
      customer: identical(customer, _keep)
          ? this.customer
          : customer as CustomerSummary?,
      qrToken: identical(qrToken, _keep) ? this.qrToken : qrToken as String?,
      qrExpiresAt: identical(qrExpiresAt, _keep)
          ? this.qrExpiresAt
          : qrExpiresAt as DateTime?,
      phone: identical(phone, _keep) ? this.phone : phone as String?,
      amountPaise: identical(amountPaise, _keep)
          ? this.amountPaise
          : amountPaise as int?,
      challenge: identical(challenge, _keep)
          ? this.challenge
          : challenge as PhoneRedeemStart?,
      challengeSentAt: identical(challengeSentAt, _keep)
          ? this.challengeSentAt
          : challengeSentAt as DateTime?,
      result: identical(result, _keep) ? this.result : result as Redemption?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    mode,
    step,
    working,
    error,
    customer,
    qrToken,
    qrExpiresAt,
    phone,
    amountPaise,
    challenge,
    challengeSentAt,
    result,
  ];
}
