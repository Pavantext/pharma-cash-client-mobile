import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/models/customer.dart';

part 'customer_qr_state.dart';

/// The customer's payment QR. Each code is single-use and short-lived, so a
/// fresh one is fetched every `refresh_in` seconds while the screen is open.
class CustomerQrCubit extends Cubit<CustomerQrState> {
  CustomerQrCubit({required this._fetch, DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const CustomerQrState());

  final Future<QrToken> Function() _fetch;
  final DateTime Function() _now;
  Timer? _timer;

  /// After a failure, try again on this schedule.
  static const Duration retryAfter = Duration(seconds: 10);

  Future<void> refresh() async {
    _timer?.cancel();
    emit(
      CustomerQrState(
        status: state.token == null ? QrStatus.loading : QrStatus.refreshing,
        token: state.token,
        fetchedAt: state.fetchedAt,
      ),
    );
    try {
      final QrToken token = await _fetch();
      if (isClosed) return;
      emit(
        CustomerQrState(
          status: QrStatus.ready,
          token: token,
          fetchedAt: _now(),
        ),
      );
      _timer = Timer(Duration(seconds: token.refreshIn), _scheduled);
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(CustomerQrState(status: QrStatus.failure, error: error));
      _timer = Timer(retryAfter, _scheduled);
    }
  }

  void _scheduled() => unawaited(refresh());

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
