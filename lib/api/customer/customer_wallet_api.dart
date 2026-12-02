import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/customer.dart';

/// The signed-in customer's wallet.
class CustomerWalletApi extends ApiBase {
  const CustomerWalletApi({required super.dio});

  Future<CustomerMe> me() async =>
      CustomerMe.fromJson(await getMap(Endpoints.customerMe));

  Future<CustomerMe> update({String? fullName, String? locale}) async =>
      CustomerMe.fromJson(
        await patchMap(
          Endpoints.customerMe,
          body: <String, dynamic>{'full_name': ?fullName, 'locale': ?locale},
        ),
      );

  Future<QrToken> qrToken() async =>
      QrToken.fromJson(await getMap(Endpoints.customerQrToken));

  Future<void> changePin({
    required String currentPin,
    required String newPin,
  }) => postVoid(
    Endpoints.customerPin,
    body: <String, dynamic>{'current_pin': currentPin, 'new_pin': newPin},
  );
}
