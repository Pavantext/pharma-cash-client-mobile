part of 'customer_login_cubit.dart';

enum CustomerLoginStatus { loading, ready, failure }

/// phone → code: WhatsApp. activate: code from the pharmacy + new PIN.
/// pin: phone + PIN sign-in.
enum CustomerLoginView { phone, code, activate, pin }

const Object _keep = Object();

final class CustomerLoginState extends Equatable {
  const CustomerLoginState({
    this.status = CustomerLoginStatus.loading,
    this.config,
    this.view = CustomerLoginView.phone,
    this.phone,
    this.challenge,
    this.sentAt,
    this.working = false,
    this.error,
  });

  final CustomerLoginStatus status;
  final CustomerAuthConfig? config;
  final CustomerLoginView view;

  /// Number the WhatsApp code went to.
  final String? phone;
  final OtpStart? challenge;
  final DateTime? sentAt;
  final bool working;
  final ApiException? error;

  /// When "Send again" unlocks.
  DateTime? get resendAt {
    final OtpStart? started = challenge;
    final DateTime? at = sentAt;
    if (started == null || at == null) return null;
    return at.add(Duration(seconds: started.resendIn));
  }

  CustomerLoginState copyWith({
    CustomerLoginView? view,
    String? phone,
    OtpStart? challenge,
    DateTime? sentAt,
    bool? working,
    Object? error = _keep,
  }) {
    return CustomerLoginState(
      status: status,
      config: config,
      view: view ?? this.view,
      phone: phone ?? this.phone,
      challenge: challenge ?? this.challenge,
      sentAt: sentAt ?? this.sentAt,
      working: working ?? this.working,
      error: identical(error, _keep) ? this.error : error as ApiException?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    config,
    view,
    phone,
    challenge,
    sentAt,
    working,
    error,
  ];
}
