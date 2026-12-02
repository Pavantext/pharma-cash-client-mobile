part of 'customer_qr_cubit.dart';

enum QrStatus { loading, refreshing, ready, failure }

final class CustomerQrState extends Equatable {
  const CustomerQrState({
    this.status = QrStatus.loading,
    this.token,
    this.fetchedAt,
    this.error,
  });

  final QrStatus status;
  final QrToken? token;
  final DateTime? fetchedAt;
  final ApiException? error;

  /// When the next code is fetched.
  DateTime? get nextAt {
    final QrToken? current = token;
    final DateTime? at = fetchedAt;
    if (current == null || at == null) return null;
    return at.add(Duration(seconds: current.refreshIn));
  }

  @override
  List<Object?> get props => <Object?>[status, token, fetchedAt, error];
}
