import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/json.dart';

/// The short form of a branch embedded in a user (`BranchSummary` on the API).
class BranchSummary extends Equatable {
  const BranchSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.area,
  });

  factory BranchSummary.fromJson(JsonMap json) => BranchSummary(
    id: json.str('id'),
    code: json.str('code'),
    name: json.str('name'),
    area: json.str('area'),
  );

  final String id;
  final String code;
  final String name;
  final String area;

  JsonMap toJson() => <String, dynamic>{
    'id': id,
    'code': code,
    'name': name,
    'area': area,
  };

  @override
  List<Object?> get props => <Object?>[id, code, name, area];
}

/// A pharmacy branch (`BranchOut` on the API).
class Branch extends BranchSummary {
  const Branch({
    required super.id,
    required super.code,
    required super.name,
    required super.area,
    required this.isMain,
    required this.isActive,
    this.address,
    this.phone,
  });

  factory Branch.fromJson(JsonMap json) => Branch(
    id: json.str('id'),
    code: json.str('code'),
    name: json.str('name'),
    area: json.str('area'),
    address: json.strOrNull('address'),
    phone: json.strOrNull('phone'),
    isMain: json.flag('is_main'),
    isActive: json.flag('is_active', fallback: true),
  );

  final String? address;
  final String? phone;
  final bool isMain;
  final bool isActive;

  @override
  JsonMap toJson() => <String, dynamic>{
    ...super.toJson(),
    'address': address,
    'phone': phone,
    'is_main': isMain,
    'is_active': isActive,
  };

  @override
  List<Object?> get props => <Object?>[
    ...super.props,
    address,
    phone,
    isMain,
    isActive,
  ];
}
