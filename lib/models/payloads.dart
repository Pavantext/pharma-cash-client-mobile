import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/json.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

class UserFilters extends Equatable {
  const UserFilters({this.branchId, this.role});

  final String? branchId;
  final UserRole? role;

  Map<String, dynamic> toQuery() => <String, dynamic>{
    if (branchId != null) 'branch_id': branchId,
    if (role != null) 'role': role!.toJson(),
  };

  @override
  List<Object?> get props => <Object?>[branchId, role];
}

class CreateUserPayload extends Equatable {
  const CreateUserPayload({
    required this.fullName,
    required this.phone,
    required this.role,
    required this.password,
    required this.branchIds,
    this.email,
  });

  final String fullName;
  final String phone;
  final String? email;
  final UserRole role;
  final String password;
  final List<String> branchIds;

  JsonMap toJson() => <String, dynamic>{
    'full_name': fullName,
    'phone': phone,
    'email': email,
    'role': role.toJson(),
    'password': password,
    'branch_ids': role == UserRole.staff ? branchIds : <String>[],
  };

  @override
  List<Object?> get props => <Object?>[
    fullName,
    phone,
    email,
    role,
    password,
    branchIds,
  ];
}

/// Only the fields that changed are sent (PATCH semantics).
class UpdateUserPayload extends Equatable {
  const UpdateUserPayload(this.fields);

  final JsonMap fields;

  bool get isEmpty => fields.isEmpty;

  JsonMap toJson() => fields;

  @override
  List<Object?> get props => <Object?>[fields];
}

class CreateBranchPayload extends Equatable {
  const CreateBranchPayload({
    required this.code,
    required this.name,
    required this.area,
    required this.isMain,
    this.address,
    this.phone,
  });

  final String code;
  final String name;
  final String area;
  final String? address;
  final String? phone;
  final bool isMain;

  JsonMap toJson() => <String, dynamic>{
    'code': code,
    'name': name,
    'area': area,
    'address': address,
    'phone': phone,
    'is_main': isMain,
  };

  @override
  List<Object?> get props => <Object?>[
    code,
    name,
    area,
    address,
    phone,
    isMain,
  ];
}

class UpdateBranchPayload extends Equatable {
  const UpdateBranchPayload({
    required this.name,
    required this.area,
    required this.isMain,
    required this.isActive,
    this.address,
    this.phone,
  });

  final String name;
  final String area;
  final String? address;
  final String? phone;
  final bool isMain;
  final bool isActive;

  JsonMap toJson() => <String, dynamic>{
    'name': name,
    'area': area,
    'address': address,
    'phone': phone,
    'is_main': isMain,
    'is_active': isActive,
  };

  @override
  List<Object?> get props => <Object?>[
    name,
    area,
    address,
    phone,
    isMain,
    isActive,
  ];
}
