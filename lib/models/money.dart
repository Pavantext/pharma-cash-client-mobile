import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/json.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

/// Staff-side money DTOs (app/schemas/wallet.py). Amounts are integer paise.

DateTime _date(JsonMap json, String key) =>
    json.dateOrNull(key) ?? DateTime.fromMillisecondsSinceEpoch(0);

class PersonRef extends Equatable {
  const PersonRef({
    required this.id,
    required this.fullName,
    required this.role,
  });

  factory PersonRef.fromJson(JsonMap json) => PersonRef(
    id: json.str('id'),
    fullName: json.str('full_name'),
    role: UserRole.fromJson(json.str('role')),
  );

  final String id;
  final String fullName;
  final UserRole role;

  @override
  List<Object?> get props => <Object?>[id, fullName, role];
}

class CustomerRef extends Equatable {
  const CustomerRef({
    required this.id,
    required this.phoneMasked,
    this.fullName,
  });

  factory CustomerRef.fromJson(JsonMap json) => CustomerRef(
    id: json.str('id'),
    fullName: json.strOrNull('full_name'),
    phoneMasked: json.str('phone_masked'),
  );

  final String id;
  final String? fullName;
  final String phoneMasked;

  @override
  List<Object?> get props => <Object?>[id, fullName, phoneMasked];
}

/// What staff see about a customer at the counter.
class CustomerSummary extends Equatable {
  const CustomerSummary({
    required this.id,
    required this.phoneMasked,
    required this.activated,
    required this.hasPin,
    required this.availablePaise,
    required this.pendingPaise,
    required this.expiringSoonPaise,
    this.fullName,
    this.phone,
    this.nextAvailableAt,
    this.expiringSoonAt,
  });

  factory CustomerSummary.fromJson(JsonMap json) => CustomerSummary(
    id: json.str('id'),
    fullName: json.strOrNull('full_name'),
    phone: json.strOrNull('phone'),
    phoneMasked: json.str('phone_masked'),
    activated: json.flag('activated'),
    hasPin: json.flag('has_pin'),
    availablePaise: json.integer('available_paise'),
    pendingPaise: json.integer('pending_paise'),
    nextAvailableAt: json.dateOrNull('next_available_at'),
    expiringSoonPaise: json.integer('expiring_soon_paise'),
    expiringSoonAt: json.dateOrNull('expiring_soon_at'),
  );

  final String id;
  final String? fullName;

  /// Only present when staff looked the customer up by number.
  final String? phone;
  final String phoneMasked;
  final bool activated;
  final bool hasPin;
  final int availablePaise;
  final int pendingPaise;
  final DateTime? nextAvailableAt;
  final int expiringSoonPaise;
  final DateTime? expiringSoonAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    fullName,
    phone,
    phoneMasked,
    activated,
    hasPin,
    availablePaise,
    pendingPaise,
    nextAvailableAt,
    expiringSoonPaise,
    expiringSoonAt,
  ];
}

class CustomerLookup extends Equatable {
  const CustomerLookup({required this.activationEnabled, this.customer});

  factory CustomerLookup.fromJson(JsonMap json) {
    final JsonMap? customer = json.mapOrNull('customer');
    return CustomerLookup(
      customer: customer == null ? null : CustomerSummary.fromJson(customer),
      activationEnabled: json.flag('activation_enabled'),
    );
  }

  /// null: no wallet yet for this number (it is created on the first give).
  final CustomerSummary? customer;
  final bool activationEnabled;

  @override
  List<Object?> get props => <Object?>[customer, activationEnabled];
}

class Credit extends Equatable {
  const Credit({
    required this.id,
    required this.amountPaise,
    required this.remainingPaise,
    required this.createdAt,
    required this.availableAt,
    required this.expiresAt,
    required this.branch,
    required this.givenBy,
    this.cancelledAt,
  });

  factory Credit.fromJson(JsonMap json) => Credit(
    id: json.str('id'),
    amountPaise: json.integer('amount_paise'),
    remainingPaise: json.integer('remaining_paise'),
    createdAt: _date(json, 'created_at'),
    availableAt: _date(json, 'available_at'),
    expiresAt: _date(json, 'expires_at'),
    cancelledAt: json.dateOrNull('cancelled_at'),
    branch: BranchSummary.fromJson(json['branch'] as JsonMap),
    givenBy: PersonRef.fromJson(json['given_by'] as JsonMap),
  );

  final String id;
  final int amountPaise;
  final int remainingPaise;
  final DateTime createdAt;
  final DateTime availableAt;
  final DateTime expiresAt;
  final DateTime? cancelledAt;
  final BranchSummary branch;
  final PersonRef givenBy;

  bool onHold(DateTime now) => cancelledAt == null && now.isBefore(availableAt);

  @override
  List<Object?> get props => <Object?>[
    id,
    amountPaise,
    remainingPaise,
    createdAt,
    availableAt,
    expiresAt,
    cancelledAt,
    branch,
    givenBy,
  ];
}

class GiveResult extends Equatable {
  const GiveResult({
    required this.credit,
    required this.customer,
    required this.staffBalancePaise,
  });

  factory GiveResult.fromJson(JsonMap json) => GiveResult(
    credit: Credit.fromJson(json['credit'] as JsonMap),
    customer: CustomerSummary.fromJson(json['customer'] as JsonMap),
    staffBalancePaise: json.integer('staff_balance_paise'),
  );

  final Credit credit;
  final CustomerSummary customer;
  final int staffBalancePaise;

  @override
  List<Object?> get props => <Object?>[credit, customer, staffBalancePaise];
}

class CancelGiveResult extends Equatable {
  const CancelGiveResult({
    required this.credit,
    required this.staffBalancePaise,
  });

  factory CancelGiveResult.fromJson(JsonMap json) => CancelGiveResult(
    credit: Credit.fromJson(json['credit'] as JsonMap),
    staffBalancePaise: json.integer('staff_balance_paise'),
  );

  final Credit credit;
  final int staffBalancePaise;

  @override
  List<Object?> get props => <Object?>[credit, staffBalancePaise];
}

class ActivationCode extends Equatable {
  const ActivationCode({
    required this.code,
    required this.expiresAt,
    required this.customer,
  });

  factory ActivationCode.fromJson(JsonMap json) => ActivationCode(
    code: json.str('code'),
    expiresAt: _date(json, 'expires_at'),
    customer: CustomerSummary.fromJson(json['customer'] as JsonMap),
  );

  /// Formatted like "K7P2-Q9MX". Shown once.
  final String code;
  final DateTime expiresAt;
  final CustomerSummary customer;

  @override
  List<Object?> get props => <Object?>[code, expiresAt, customer];
}

class QrLookup extends Equatable {
  const QrLookup({required this.customer, required this.qrExpiresAt});

  factory QrLookup.fromJson(JsonMap json) => QrLookup(
    customer: CustomerSummary.fromJson(json['customer'] as JsonMap),
    qrExpiresAt: _date(json, 'qr_expires_at'),
  );

  final CustomerSummary customer;
  final DateTime qrExpiresAt;

  @override
  List<Object?> get props => <Object?>[customer, qrExpiresAt];
}

enum ConfirmChannel {
  whatsapp,
  pin;

  factory ConfirmChannel.fromJson(String value) =>
      value == 'pin' ? ConfirmChannel.pin : ConfirmChannel.whatsapp;
}

class PhoneRedeemStart extends Equatable {
  const PhoneRedeemStart({
    required this.challengeId,
    required this.channel,
    required this.expiresIn,
    required this.customer,
  });

  factory PhoneRedeemStart.fromJson(JsonMap json) => PhoneRedeemStart(
    challengeId: json.str('challenge_id'),
    channel: ConfirmChannel.fromJson(json.str('channel')),
    expiresIn: json.integer('expires_in', fallback: 300),
    customer: CustomerSummary.fromJson(json['customer'] as JsonMap),
  );

  final String challengeId;
  final ConfirmChannel channel;
  final int expiresIn;
  final CustomerSummary customer;

  @override
  List<Object?> get props => <Object?>[
    challengeId,
    channel,
    expiresIn,
    customer,
  ];
}

class Redemption extends Equatable {
  const Redemption({
    required this.id,
    required this.amountPaise,
    required this.method,
    required this.createdAt,
    required this.branch,
    required this.staff,
    required this.customer,
    this.reversedAt,
  });

  factory Redemption.fromJson(JsonMap json) => Redemption(
    id: json.str('id'),
    amountPaise: json.integer('amount_paise'),
    method: json.str('method'),
    createdAt: _date(json, 'created_at'),
    branch: BranchSummary.fromJson(json['branch'] as JsonMap),
    staff: PersonRef.fromJson(json['staff'] as JsonMap),
    customer: CustomerSummary.fromJson(json['customer'] as JsonMap),
    reversedAt: json.dateOrNull('reversed_at'),
  );

  final String id;
  final int amountPaise;

  /// qr, phone_otp or phone_pin.
  final String method;
  final DateTime createdAt;
  final BranchSummary branch;
  final PersonRef staff;
  final CustomerSummary customer;
  final DateTime? reversedAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    amountPaise,
    method,
    createdAt,
    branch,
    staff,
    customer,
    reversedAt,
  ];
}

enum LedgerKind {
  issue,
  recall,
  give,
  giveCancel,
  redeem,
  redeemReverse;

  factory LedgerKind.fromJson(String value) => switch (value) {
    'issue' => LedgerKind.issue,
    'recall' => LedgerKind.recall,
    'give' => LedgerKind.give,
    'give_cancel' => LedgerKind.giveCancel,
    'redeem' => LedgerKind.redeem,
    _ => LedgerKind.redeemReverse,
  };

  String toJson() => switch (this) {
    LedgerKind.issue => 'issue',
    LedgerKind.recall => 'recall',
    LedgerKind.give => 'give',
    LedgerKind.giveCancel => 'give_cancel',
    LedgerKind.redeem => 'redeem',
    LedgerKind.redeemReverse => 'redeem_reverse',
  };
}

class LedgerEntry extends Equatable {
  const LedgerEntry({
    required this.id,
    required this.kind,
    required this.amountPaise,
    required this.createdAt,
    required this.actor,
    this.staff,
    this.staffBalanceAfter,
    this.customer,
    this.branch,
    this.lotId,
    this.redemptionId,
    this.note,
    this.cancellable = false,
    this.refunded = false,
  });

  factory LedgerEntry.fromJson(JsonMap json) {
    final JsonMap? staff = json.mapOrNull('staff');
    final JsonMap? customer = json.mapOrNull('customer');
    final JsonMap? branch = json.mapOrNull('branch');
    return LedgerEntry(
      id: json.str('id'),
      kind: LedgerKind.fromJson(json.str('kind')),
      amountPaise: json.integer('amount_paise'),
      createdAt: _date(json, 'created_at'),
      actor: PersonRef.fromJson(json['actor'] as JsonMap),
      staff: staff == null ? null : PersonRef.fromJson(staff),
      staffBalanceAfter: json['staff_balance_after'] == null
          ? null
          : json.integer('staff_balance_after'),
      customer: customer == null ? null : CustomerRef.fromJson(customer),
      branch: branch == null ? null : BranchSummary.fromJson(branch),
      lotId: json.strOrNull('lot_id'),
      redemptionId: json.strOrNull('redemption_id'),
      note: json.strOrNull('note'),
      cancellable: json.flag('cancellable'),
      refunded: json.flag('refunded'),
    );
  }

  final String id;
  final LedgerKind kind;
  final int amountPaise;
  final DateTime createdAt;
  final PersonRef actor;
  final PersonRef? staff;
  final int? staffBalanceAfter;
  final CustomerRef? customer;
  final BranchSummary? branch;
  final String? lotId;
  final String? redemptionId;
  final String? note;

  /// Whether the signed-in user can still undo this give (inside the hold).
  final bool cancellable;

  /// Payments only: already refunded by an admin.
  final bool refunded;

  @override
  List<Object?> get props => <Object?>[
    id,
    kind,
    amountPaise,
    createdAt,
    actor,
    staff,
    staffBalanceAfter,
    customer,
    branch,
    lotId,
    redemptionId,
    note,
    cancellable,
    refunded,
  ];
}

class LedgerPage extends Equatable {
  const LedgerPage({required this.entries, this.nextBefore});

  factory LedgerPage.fromJson(JsonMap json) => LedgerPage(
    entries: json.list('entries').map(LedgerEntry.fromJson).toList(),
    // Kept as the server's string so it round-trips exactly.
    nextBefore: json.strOrNull('next_before'),
  );

  final List<LedgerEntry> entries;
  final String? nextBefore;

  @override
  List<Object?> get props => <Object?>[entries, nextBefore];
}

class StaffWallet extends Equatable {
  const StaffWallet({
    required this.user,
    required this.phone,
    required this.isActive,
    required this.branches,
    required this.balancePaise,
  });

  factory StaffWallet.fromJson(JsonMap json) => StaffWallet(
    user: PersonRef.fromJson(json['user'] as JsonMap),
    phone: json.str('phone'),
    isActive: json.flag('is_active', fallback: true),
    branches: json.list('branches').map(BranchSummary.fromJson).toList(),
    balancePaise: json.integer('balance_paise'),
  );

  final PersonRef user;
  final String phone;
  final bool isActive;
  final List<BranchSummary> branches;
  final int balancePaise;

  @override
  List<Object?> get props => <Object?>[
    user,
    phone,
    isActive,
    branches,
    balancePaise,
  ];
}

class MoveResult extends Equatable {
  const MoveResult({required this.wallet, required this.entry});

  factory MoveResult.fromJson(JsonMap json) => MoveResult(
    wallet: StaffWallet.fromJson(json['wallet'] as JsonMap),
    entry: LedgerEntry.fromJson(json['entry'] as JsonMap),
  );

  final StaffWallet wallet;
  final LedgerEntry entry;

  @override
  List<Object?> get props => <Object?>[wallet, entry];
}

class MyWallet extends Equatable {
  const MyWallet({
    required this.balancePaise,
    required this.holdHours,
    required this.expiryDays,
    required this.recent,
    this.maxGivePaise,
  });

  factory MyWallet.fromJson(JsonMap json) => MyWallet(
    balancePaise: json.integer('balance_paise'),
    maxGivePaise: json['max_give_paise'] == null
        ? null
        : json.integer('max_give_paise'),
    holdHours: json.integer('hold_hours', fallback: 24),
    expiryDays: json.integer('expiry_days', fallback: 30),
    recent: json.list('recent').map(LedgerEntry.fromJson).toList(),
  );

  final int balancePaise;
  final int? maxGivePaise;
  final int holdHours;
  final int expiryDays;
  final List<LedgerEntry> recent;

  @override
  List<Object?> get props => <Object?>[
    balancePaise,
    maxGivePaise,
    holdHours,
    expiryDays,
    recent,
  ];
}

class Program extends Equatable {
  const Program({
    required this.holdHours,
    required this.expiryDays,
    required this.customerAuthChannels,
    required this.whatsappEnabled,
    this.maxGivePaise,
  });

  factory Program.fromJson(JsonMap json) => Program(
    maxGivePaise: json['max_give_paise'] == null
        ? null
        : json.integer('max_give_paise'),
    holdHours: json.integer('hold_hours', fallback: 24),
    expiryDays: json.integer('expiry_days', fallback: 30),
    customerAuthChannels:
        (json['customer_auth_channels'] as List<dynamic>? ?? <dynamic>[])
            .cast<String>(),
    whatsappEnabled: json.flag('whatsapp_enabled'),
  );

  final int? maxGivePaise;
  final int holdHours;
  final int expiryDays;
  final List<String> customerAuthChannels;
  final bool whatsappEnabled;

  @override
  List<Object?> get props => <Object?>[
    maxGivePaise,
    holdHours,
    expiryDays,
    customerAuthChannels,
    whatsappEnabled,
  ];
}

class BranchTotals extends Equatable {
  const BranchTotals({
    required this.branch,
    required this.givenPaise,
    required this.redeemedPaise,
  });

  factory BranchTotals.fromJson(JsonMap json) => BranchTotals(
    branch: BranchSummary.fromJson(json['branch'] as JsonMap),
    givenPaise: json.integer('given_paise'),
    redeemedPaise: json.integer('redeemed_paise'),
  );

  final BranchSummary branch;
  final int givenPaise;
  final int redeemedPaise;

  @override
  List<Object?> get props => <Object?>[branch, givenPaise, redeemedPaise];
}

class ReportSummary extends Equatable {
  const ReportSummary({
    required this.issuedPaise,
    required this.recalledPaise,
    required this.givenPaise,
    required this.redeemedPaise,
    required this.expiredPaise,
    required this.staffFloatPaise,
    required this.customerAvailablePaise,
    required this.customerPendingPaise,
    required this.customersTotal,
    required this.customersNew,
    required this.byBranch,
  });

  factory ReportSummary.fromJson(JsonMap json) => ReportSummary(
    issuedPaise: json.integer('issued_paise'),
    recalledPaise: json.integer('recalled_paise'),
    givenPaise: json.integer('given_paise'),
    redeemedPaise: json.integer('redeemed_paise'),
    expiredPaise: json.integer('expired_paise'),
    staffFloatPaise: json.integer('staff_float_paise'),
    customerAvailablePaise: json.integer('customer_available_paise'),
    customerPendingPaise: json.integer('customer_pending_paise'),
    customersTotal: json.integer('customers_total'),
    customersNew: json.integer('customers_new'),
    byBranch: json.list('by_branch').map(BranchTotals.fromJson).toList(),
  );

  final int issuedPaise;
  final int recalledPaise;
  final int givenPaise;
  final int redeemedPaise;
  final int expiredPaise;
  final int staffFloatPaise;
  final int customerAvailablePaise;
  final int customerPendingPaise;
  final int customersTotal;
  final int customersNew;
  final List<BranchTotals> byBranch;

  @override
  List<Object?> get props => <Object?>[
    issuedPaise,
    recalledPaise,
    givenPaise,
    redeemedPaise,
    expiredPaise,
    staffFloatPaise,
    customerAvailablePaise,
    customerPendingPaise,
    customersTotal,
    customersNew,
    byBranch,
  ];
}
