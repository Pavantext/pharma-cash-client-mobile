import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/utils/request_id.dart';

part 'collect_state.dart';

/// Errors after which the scanned QR can't be used again: scan a new one.
const Set<String> _deadQrCodes = <String>{
  'qr_invalid',
  'qr_expired',
  'qr_used',
};

/// Errors after which the WhatsApp code / PIN request is over.
const Set<String> _deadChallengeCodes = <String>{
  'otp_expired',
  'otp_too_many_attempts',
  'pin_locked',
};

/// Take payment: identify the customer (QR or phone) → amount → (phone:
/// WhatsApp code or PIN) → stamped "PAID" ticket.
class CollectCubit extends Cubit<CollectState> {
  CollectCubit({required this._repository, DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const CollectState());

  final CounterRepository _repository;
  final DateTime Function() _now;

  /// One request id per payment, reused if the same payment is retried.
  final RequestIdKeeper _keeper = RequestIdKeeper();

  void setMode(CollectMode mode) {
    if (mode == state.mode || state.busy) return;
    _keeper.reset();
    emit(CollectState(mode: mode));
  }

  /// A QR came in from the scanner. Ignored while busy or while an error is
  /// on screen, so one bad code doesn't loop.
  Future<void> scanned(String raw) async {
    final String token = raw.trim();
    if (token.isEmpty ||
        state.mode != CollectMode.qr ||
        state.step != CollectStep.identify ||
        state.busy ||
        state.error != null) {
      return;
    }
    emit(state.copyWith(working: CollectAction.lookup));
    try {
      final QrLookup lookup = await _repository.qrLookup(token);
      if (isClosed) return;
      emit(
        state.copyWith(
          step: CollectStep.amount,
          working: null,
          customer: lookup.customer,
          qrToken: token,
          qrExpiresAt: lookup.qrExpiresAt,
          amountPaise: null,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: null, error: error));
    }
  }

  /// Phone mode: [phone] is already normalised to +91….
  Future<void> findByPhone(String phone) async {
    if (state.busy) return;
    emit(state.copyWith(working: CollectAction.lookup, error: null));
    try {
      final CustomerLookup lookup = await _repository.lookup(phone);
      if (isClosed) return;
      final CustomerSummary? customer = lookup.customer;
      if (customer == null) {
        emit(
          state.copyWith(
            working: null,
            error: const ApiException(
              statusCode: 404,
              code: 'customer_not_found',
            ),
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          step: CollectStep.amount,
          working: null,
          customer: customer,
          phone: phone,
          amountPaise: null,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: null, error: error));
    }
  }

  void setAmount(int? paise) =>
      emit(state.copyWith(amountPaise: paise, error: null));

  void clearError() => emit(state.copyWith(error: null));

  /// "Take ₹N": QR pays straight away; phone sends the customer a code
  /// (or asks for their PIN) first.
  Future<void> take() async {
    if (state.busy || state.amountPaise == null) return;
    switch (state.mode) {
      case CollectMode.qr:
        await _takeByQr();
      case CollectMode.phone:
        await _startPhone();
    }
  }

  Future<void> _takeByQr() async {
    final String? token = state.qrToken;
    final int? amount = state.amountPaise;
    if (token == null || amount == null) return;
    final String requestId = _keeper.idFor(('qr', token, amount));
    emit(state.copyWith(working: CollectAction.take, error: null));
    try {
      final Redemption result = await _repository.redeemQr(
        qrToken: token,
        amountPaise: amount,
        requestId: requestId,
      );
      _keeper.reset();
      if (isClosed) return;
      emit(
        state.copyWith(step: CollectStep.done, working: null, result: result),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      if (_deadQrCodes.contains(error.code)) {
        // That QR is spent or stale: back to the camera for a fresh one.
        _keeper.reset();
        emit(CollectState(error: error));
        return;
      }
      emit(state.copyWith(working: null, error: error));
    }
  }

  Future<void> _startPhone() async {
    final String? phone = state.phone;
    final int? amount = state.amountPaise;
    if (phone == null || amount == null) return;
    emit(state.copyWith(working: CollectAction.start, error: null));
    try {
      final PhoneRedeemStart started = await _repository.startPhone(
        phone: phone,
        amountPaise: amount,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          step: CollectStep.verify,
          working: null,
          customer: started.customer,
          challenge: started,
          challengeSentAt: _now(),
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: null, error: error));
    }
  }

  /// Send a fresh WhatsApp code (the old one stops working).
  Future<void> resend() => _startPhone();

  /// The customer's WhatsApp [code] or their [pin].
  Future<void> confirm({String? code, String? pin}) async {
    final PhoneRedeemStart? challenge = state.challenge;
    final int? amount = state.amountPaise;
    if (state.busy || challenge == null || amount == null) return;
    final String requestId = _keeper.idFor((
      'phone',
      challenge.challengeId,
      amount,
    ));
    emit(state.copyWith(working: CollectAction.confirm, error: null));
    try {
      final Redemption result = await _repository.confirmPhone(
        challengeId: challenge.challengeId,
        requestId: requestId,
        code: code,
        pin: pin,
      );
      _keeper.reset();
      if (isClosed) return;
      emit(
        state.copyWith(step: CollectStep.done, working: null, result: result),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      if (_deadChallengeCodes.contains(error.code)) {
        emit(
          state.copyWith(
            step: CollectStep.amount,
            working: null,
            error: error,
            challenge: null,
            challengeSentAt: null,
          ),
        );
        return;
      }
      emit(state.copyWith(working: null, error: error));
    }
  }

  /// From the code / PIN step back to the amount.
  void backToAmount() {
    if (state.busy) return;
    emit(
      state.copyWith(
        step: CollectStep.amount,
        error: null,
        challenge: null,
        challengeSentAt: null,
      ),
    );
  }

  /// "Take another payment" (or start over), keeping the chosen mode.
  void again() {
    _keeper.reset();
    emit(CollectState(mode: state.mode));
  }
}
