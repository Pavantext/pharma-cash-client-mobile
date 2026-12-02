import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/json.dart';

/// Customer-app DTOs (app/schemas/customer.py). Amounts are integer paise.

DateTime _date(JsonMap json, String key) =>
    json.dateOrNull(key) ?? DateTime.fromMillisecondsSinceEpoch(0);

class CustomerAuthConfig extends Equatable {
  const CustomerAuthConfig({
    required this.channels,
    this.otpLength = 6,
    this.pinLength = 4,
  });

  factory CustomerAuthConfig.fromJson(JsonMap json) => CustomerAuthConfig(
    channels: (json['channels'] as List<dynamic>? ?? <dynamic>[])
        .cast<String>(),
    otpLength: json.integer('otp_length', fallback: 6),
    pinLength: json.integer('pin_length', fallback: 4),
  );

  final List<String> channels;
  final int otpLength;
  final int pinLength;

  bool get whatsapp => channels.contains('whatsapp');
  bool get activation => channels.contains('activation_code');

  @override
  List<Object?> get props => <Object?>[channels, otpLength, pinLength];
}

class OtpStart extends Equatable {
  const OtpStart({
    required this.challengeId,
    required this.expiresIn,
    required this.resendIn,
  });

  factory OtpStart.fromJson(JsonMap json) => OtpStart(
    challengeId: json.str('challenge_id'),
    expiresIn: json.integer('expires_in', fallback: 300),
    resendIn: json.integer('resend_in', fallback: 30),
  );

  final String challengeId;
  final int expiresIn;
  final int resendIn;

  @override
  List<Object?> get props => <Object?>[challengeId, expiresIn, resendIn];
}

class CustomerProfile extends Equatable {
  const CustomerProfile({
    required this.id,
    required this.phone,
    required this.locale,
    required this.hasPin,
    this.fullName,
    this.activatedAt,
  });

  factory CustomerProfile.fromJson(JsonMap json) => CustomerProfile(
    id: json.str('id'),
    phone: json.str('phone'),
    fullName: json.strOrNull('full_name'),
    locale: json.strOrNull('locale') ?? 'en',
    hasPin: json.flag('has_pin'),
    activatedAt: json.dateOrNull('activated_at'),
  );

  final String id;
  final String phone;
  final String? fullName;
  final String locale;
  final bool hasPin;
  final DateTime? activatedAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    phone,
    fullName,
    locale,
    hasPin,
    activatedAt,
  ];
}

class CustomerLot extends Equatable {
  const CustomerLot({
    required this.id,
    required this.amountPaise,
    required this.remainingPaise,
    required this.available,
    required this.availableAt,
    required this.expiresAt,
    required this.branchName,
  });

  factory CustomerLot.fromJson(JsonMap json) => CustomerLot(
    id: json.str('id'),
    amountPaise: json.integer('amount_paise'),
    remainingPaise: json.integer('remaining_paise'),
    available: json.str('status') == 'available',
    availableAt: _date(json, 'available_at'),
    expiresAt: _date(json, 'expires_at'),
    branchName: json.str('branch_name'),
  );

  final String id;
  final int amountPaise;
  final int remainingPaise;

  /// false: still inside the hold period.
  final bool available;
  final DateTime availableAt;
  final DateTime expiresAt;
  final String branchName;

  @override
  List<Object?> get props => <Object?>[
    id,
    amountPaise,
    remainingPaise,
    available,
    availableAt,
    expiresAt,
    branchName,
  ];
}

enum ActivityKind {
  received,
  spent,
  cancelled,
  refunded;

  factory ActivityKind.fromJson(String value) => switch (value) {
    'spent' => ActivityKind.spent,
    'cancelled' => ActivityKind.cancelled,
    'refunded' => ActivityKind.refunded,
    _ => ActivityKind.received,
  };
}

class CustomerActivity extends Equatable {
  const CustomerActivity({
    required this.id,
    required this.kind,
    required this.amountPaise,
    required this.at,
    required this.branchName,
  });

  factory CustomerActivity.fromJson(JsonMap json) => CustomerActivity(
    id: json.str('id'),
    kind: ActivityKind.fromJson(json.str('kind')),
    amountPaise: json.integer('amount_paise'),
    at: _date(json, 'at'),
    branchName: json.str('branch_name'),
  );

  final String id;
  final ActivityKind kind;
  final int amountPaise;
  final DateTime at;
  final String branchName;

  @override
  List<Object?> get props => <Object?>[id, kind, amountPaise, at, branchName];
}

class CustomerWallet extends Equatable {
  const CustomerWallet({
    required this.availablePaise,
    required this.pendingPaise,
    required this.expiringSoonPaise,
    required this.lots,
    required this.activity,
    this.nextAvailableAt,
    this.expiringSoonAt,
  });

  factory CustomerWallet.fromJson(JsonMap json) => CustomerWallet(
    availablePaise: json.integer('available_paise'),
    pendingPaise: json.integer('pending_paise'),
    nextAvailableAt: json.dateOrNull('next_available_at'),
    expiringSoonPaise: json.integer('expiring_soon_paise'),
    expiringSoonAt: json.dateOrNull('expiring_soon_at'),
    lots: json.list('lots').map(CustomerLot.fromJson).toList(),
    activity: json.list('activity').map(CustomerActivity.fromJson).toList(),
  );

  final int availablePaise;
  final int pendingPaise;
  final DateTime? nextAvailableAt;
  final int expiringSoonPaise;
  final DateTime? expiringSoonAt;

  /// Rupees not yet spent, soonest-expiring first.
  final List<CustomerLot> lots;

  /// Most recent first.
  final List<CustomerActivity> activity;

  @override
  List<Object?> get props => <Object?>[
    availablePaise,
    pendingPaise,
    nextAvailableAt,
    expiringSoonPaise,
    expiringSoonAt,
    lots,
    activity,
  ];
}

class CustomerMe extends Equatable {
  const CustomerMe({required this.customer, required this.wallet});

  factory CustomerMe.fromJson(JsonMap json) => CustomerMe(
    customer: CustomerProfile.fromJson(json['customer'] as JsonMap),
    wallet: CustomerWallet.fromJson(json['wallet'] as JsonMap),
  );

  final CustomerProfile customer;
  final CustomerWallet wallet;

  @override
  List<Object?> get props => <Object?>[customer, wallet];
}

/// A customer session plus the tokens that keep it alive.
class CustomerTokens extends Equatable {
  const CustomerTokens({
    required this.accessToken,
    required this.expiresIn,
    required this.me,
    this.refreshToken,
  });

  factory CustomerTokens.fromJson(JsonMap json) => CustomerTokens(
    accessToken: json.str('access_token'),
    refreshToken: json.strOrNull('refresh_token'),
    expiresIn: json.integer('expires_in', fallback: 900),
    me: CustomerMe.fromJson(json),
  );

  final String accessToken;
  final String? refreshToken;
  final int expiresIn;
  final CustomerMe me;

  @override
  List<Object?> get props => <Object?>[
    accessToken,
    refreshToken,
    expiresIn,
    me,
  ];
}

class QrToken extends Equatable {
  const QrToken({
    required this.token,
    required this.expiresAt,
    required this.refreshIn,
  });

  factory QrToken.fromJson(JsonMap json) => QrToken(
    token: json.str('qr_token'),
    expiresAt: _date(json, 'expires_at'),
    refreshIn: json.integer('refresh_in', fallback: 60),
  );

  final String token;
  final DateTime expiresAt;

  /// Seconds until the app should fetch a fresh code.
  final int refreshIn;

  @override
  List<Object?> get props => <Object?>[token, expiresAt, refreshIn];
}
