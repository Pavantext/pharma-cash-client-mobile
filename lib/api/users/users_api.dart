import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/json.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

/// `/users` — employee management (admins only; the server enforces it).
class UsersApi extends ApiBase {
  const UsersApi({required super.dio});

  Future<List<StaffUser>> list(UserFilters filters) async {
    final List<JsonMap> rows = await getList(
      Endpoints.users,
      query: filters.toQuery(),
    );
    return rows.map(StaffUser.fromJson).toList();
  }

  Future<StaffUser> get(String id) async =>
      StaffUser.fromJson(await getMap(Endpoints.user(id)));

  Future<StaffUser> create(CreateUserPayload payload) async =>
      StaffUser.fromJson(
        await postMap(Endpoints.users, body: payload.toJson()),
      );

  Future<StaffUser> update(String id, UpdateUserPayload payload) async =>
      StaffUser.fromJson(
        await patchMap(Endpoints.user(id), body: payload.toJson()),
      );

  Future<void> resetPassword(String id, String newPassword) => postVoid(
    Endpoints.resetPassword(id),
    body: <String, dynamic>{'new_password': newPassword},
  );

  Future<void> revokeSessions(String id) =>
      postVoid(Endpoints.revokeSessions(id));
}
