import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/json.dart';

enum UserRole {
  admin,
  staff;

  factory UserRole.fromJson(String value) =>
      value == 'admin' ? UserRole.admin : UserRole.staff;

  String toJson() => name;
}

/// An employee. `failedLoginAttempts` / `lockedUntil` are only sent to admins.
class StaffUser extends Equatable {
  const StaffUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.isActive,
    required this.mustChangePassword,
    required this.hasPassword,
    required this.googleLinked,
    required this.branches,
    required this.createdAt,
    this.email,
    this.lastLoginAt,
    this.failedLoginAttempts,
    this.lockedUntil,
  });

  factory StaffUser.fromJson(JsonMap json) => StaffUser(
    id: json.str('id'),
    fullName: json.str('full_name'),
    phone: json.str('phone'),
    email: json.strOrNull('email'),
    role: UserRole.fromJson(json.str('role')),
    isActive: json.flag('is_active', fallback: true),
    mustChangePassword: json.flag('must_change_password'),
    hasPassword: json.flag('has_password', fallback: true),
    googleLinked: json.flag('google_linked'),
    branches: json.list('branches').map(BranchSummary.fromJson).toList(),
    lastLoginAt: json.dateOrNull('last_login_at'),
    createdAt: json.dateOrNull('created_at') ?? DateTime(2026),
    failedLoginAttempts: json['failed_login_attempts'] == null
        ? null
        : json.integer('failed_login_attempts'),
    lockedUntil: json.dateOrNull('locked_until'),
  );

  final String id;
  final String fullName;
  final String phone;
  final String? email;
  final UserRole role;
  final bool isActive;
  final bool mustChangePassword;
  final bool hasPassword;
  final bool googleLinked;
  final List<BranchSummary> branches;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final int? failedLoginAttempts;
  final DateTime? lockedUntil;

  bool get isAdmin => role == UserRole.admin;

  @override
  List<Object?> get props => <Object?>[
    id,
    fullName,
    phone,
    email,
    role,
    isActive,
    mustChangePassword,
    hasPassword,
    googleLinked,
    branches,
    lastLoginAt,
    createdAt,
    failedLoginAttempts,
    lockedUntil,
  ];
}
