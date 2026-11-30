import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/json.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

/// Who is signed in, where they can work, and where they are working now.
class SessionContext extends Equatable {
  const SessionContext({
    required this.user,
    required this.branches,
    this.activeBranch,
  });

  factory SessionContext.fromJson(JsonMap json) {
    final JsonMap? active = json.mapOrNull('active_branch');
    return SessionContext(
      user: StaffUser.fromJson(json['user'] as JsonMap),
      branches: json.list('branches').map(Branch.fromJson).toList(),
      activeBranch: active == null ? null : Branch.fromJson(active),
    );
  }

  final StaffUser user;
  final List<Branch> branches;
  final Branch? activeBranch;

  @override
  List<Object?> get props => <Object?>[user, branches, activeBranch];
}

/// `TokenResponse`: a session plus the tokens that keep it alive.
class TokenResponse extends Equatable {
  const TokenResponse({
    required this.accessToken,
    required this.expiresIn,
    required this.context,
    this.refreshToken,
  });

  factory TokenResponse.fromJson(JsonMap json) => TokenResponse(
    accessToken: json.str('access_token'),
    refreshToken: json.strOrNull('refresh_token'),
    expiresIn: json.integer('expires_in', fallback: 900),
    context: SessionContext.fromJson(json),
  );

  final String accessToken;
  final String? refreshToken;
  final int expiresIn;
  final SessionContext context;

  @override
  List<Object?> get props => <Object?>[
    accessToken,
    refreshToken,
    expiresIn,
    context,
  ];
}
