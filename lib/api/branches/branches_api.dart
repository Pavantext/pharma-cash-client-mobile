import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/json.dart';
import 'package:pharmacash_mobile/models/payloads.dart';

/// `/branches` — admins see all, staff see the branches they are assigned to.
class BranchesApi extends ApiBase {
  const BranchesApi({required super.dio});

  Future<List<Branch>> list({bool includeInactive = false}) async {
    final List<JsonMap> rows = await getList(
      Endpoints.branches,
      query: <String, dynamic>{'include_inactive': includeInactive},
    );
    return rows.map(Branch.fromJson).toList();
  }

  Future<Branch> create(CreateBranchPayload payload) async => Branch.fromJson(
    await postMap(Endpoints.branches, body: payload.toJson()),
  );

  Future<Branch> update(String id, UpdateBranchPayload payload) async =>
      Branch.fromJson(
        await patchMap(Endpoints.branch(id), body: payload.toJson()),
      );
}
