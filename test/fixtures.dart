import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

const Map<String, dynamic> rajBranch = <String, dynamic>{
  'id': 'b-raj',
  'code': 'RAJ-CB',
  'name': 'Raj Pharma',
  'area': 'Cowl Bazar',
  'address': null,
  'phone': null,
  'is_main': false,
  'is_active': true,
};

Map<String, dynamic> userJson({
  String id = 'u-1',
  String role = 'staff',
  bool mustChange = false,
  bool active = true,
  bool google = false,
  List<Map<String, dynamic>> branches = const <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'b-raj',
      'code': 'RAJ-CB',
      'name': 'Raj Pharma',
      'area': 'Cowl Bazar',
    },
  ],
}) => <String, dynamic>{
  'id': id,
  'full_name': 'Lakshmi Devi',
  'phone': '+919876543210',
  'email': null,
  'role': role,
  'is_active': active,
  'must_change_password': mustChange,
  'has_password': true,
  'google_linked': google,
  'branches': branches,
  'last_login_at': null,
  'created_at': '2026-11-30T05:00:00Z',
};

Map<String, dynamic> sessionJson({
  bool mustChange = false,
  bool withActiveBranch = true,
  String role = 'staff',
}) => <String, dynamic>{
  'user': userJson(mustChange: mustChange, role: role),
  'branches': <Map<String, dynamic>>[rajBranch],
  'active_branch': withActiveBranch ? rajBranch : null,
};

Map<String, dynamic> tokenJson(int generation, {bool mustChange = false}) =>
    <String, dynamic>{
      ...sessionJson(mustChange: mustChange),
      'access_token': 'access-$generation',
      'token_type': 'bearer',
      'expires_in': 900,
      'refresh_token': 'refresh-$generation',
      'refresh_token_expires_in': 1209600,
    };

SessionContext session({
  bool mustChange = false,
  bool withActiveBranch = true,
  String role = 'staff',
}) => SessionContext.fromJson(
  sessionJson(
    mustChange: mustChange,
    withActiveBranch: withActiveBranch,
    role: role,
  ),
);

Branch branch({required String id, bool active = true}) => Branch.fromJson(
  <String, dynamic>{...rajBranch, 'id': id, 'is_active': active},
);

StaffUser user({
  String id = 'u-1',
  String role = 'staff',
  bool mustChange = false,
  bool active = true,
  bool google = false,
  List<String> branchIds = const <String>['b-raj'],
}) => StaffUser.fromJson(
  userJson(
    id: id,
    role: role,
    mustChange: mustChange,
    active: active,
    google: google,
    branches: <Map<String, dynamic>>[
      for (final String b in branchIds)
        <String, dynamic>{'id': b, 'code': 'C', 'name': 'N', 'area': 'A'},
    ],
  ),
);
