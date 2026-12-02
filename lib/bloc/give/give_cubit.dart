import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/utils/request_id.dart';

part 'give_state.dart';

/// Give rupees: customer's phone → customer card + amount → "Give ₹N" →
/// stamped ticket (with Undo and, for new customers, an app code).
class GiveCubit extends Cubit<GiveState> {
  GiveCubit({required this._repository}) : super(const GiveState());

  final CounterRepository _repository;

  /// One request id per give, reused if the same give is retried.
  final RequestIdKeeper _keeper = RequestIdKeeper();

  /// The staff member's balance and the owner's limit, for the amount step.
  Future<void> loadWallet() async {
    try {
      final MyWallet wallet = await _repository.myWallet();
      if (isClosed) return;
      emit(
        state.copyWith(
          balancePaise: wallet.balancePaise,
          maxGivePaise: wallet.maxGivePaise,
        ),
      );
    } on ApiException {
      // Only the helper line needs it; the server still checks every give.
    }
  }

  /// [phone] is already normalised to +91….
  Future<void> findCustomer(String phone) async {
    if (state.busy) return;
    emit(state.copyWith(working: GiveAction.lookup, error: null));
    try {
      final CustomerLookup lookup = await _repository.lookup(phone);
      if (isClosed) return;
      emit(
        state.copyWith(
          step: GiveStep.amount,
          phone: phone,
          lookup: lookup,
          amountPaise: null,
          working: null,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: null, error: error));
    }
  }

  void setAmount(int? paise) =>
      emit(state.copyWith(amountPaise: paise, error: null));

  Future<void> give({String? customerName}) async {
    final String? phone = state.phone;
    final int? amount = state.amountPaise;
    if (state.busy || phone == null || amount == null) return;
    // Created when "Give" is pressed; the same give retried keeps it.
    final String requestId = _keeper.idFor((phone, amount));
    emit(state.copyWith(working: GiveAction.give, error: null));
    try {
      final GiveResult result = await _repository.give(
        phone: phone,
        amountPaise: amount,
        requestId: requestId,
        customerName: customerName,
      );
      _keeper.reset();
      if (isClosed) return;
      emit(
        state.copyWith(
          step: GiveStep.done,
          working: null,
          result: result,
          balancePaise: result.staffBalancePaise,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(working: null, error: error));
      if (error.code == 'insufficient_float') unawaited(loadWallet());
    }
  }

  /// Cancels the give just made (only while it is still on hold). Back on
  /// the amount step for the same customer, so a wrong amount is easy to fix.
  Future<bool> undo() async {
    final GiveResult? result = state.result;
    if (result == null || state.busy) return false;
    emit(state.copyWith(working: GiveAction.undo, error: null));
    try {
      final CancelGiveResult cancelled = await _repository.cancelGive(
        result.credit.id,
      );
      if (isClosed) return true;
      emit(
        state.copyWith(
          step: GiveStep.amount,
          working: null,
          result: null,
          appCode: null,
          balancePaise: cancelled.staffBalancePaise,
        ),
      );
      return true;
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: null, error: error));
      return false;
    }
  }

  /// One-time code the customer uses to set up the app (activation mode).
  Future<void> requestAppCode() async {
    final String? phone = state.phone;
    if (phone == null || state.busy) return;
    emit(state.copyWith(working: GiveAction.appCode, error: null));
    try {
      final ActivationCode code = await _repository.activationCode(phone);
      if (!isClosed) emit(state.copyWith(working: null, appCode: code));
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: null, error: error));
    }
  }

  /// Start over with a new customer; the balance stays.
  void reset() {
    _keeper.reset();
    emit(
      GiveState(
        balancePaise: state.balancePaise,
        maxGivePaise: state.maxGivePaise,
      ),
    );
  }
}
