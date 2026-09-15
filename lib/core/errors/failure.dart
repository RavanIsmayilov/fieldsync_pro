import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const factory Failure.network(String message) = NetworkFailure;

  const factory Failure.timeout(String message) = TimeoutFailure;

  const factory Failure.unauthorized(String message) = UnauthorizedFailure;

  const factory Failure.notFound(String message) = NotFoundFailure;

  const factory Failure.validation(String message, {Map<String, String>? fieldErrors}) = ValidationFailure;

  const factory Failure.conflict(String message) = ConflictFailure;

  const factory Failure.database(String message) = DatabaseFailure;

  const factory Failure.permission(String message) = PermissionFailure;

  const factory Failure.biometric(String message) = BiometricFailure;

  const factory Failure.storage(String message) = StorageFailure;

  const factory Failure.unexpected(String message) = UnexpectedFailure;

  const Failure._();

  String get userMessage => when(
        network: (m) => m,
        timeout: (m) => m,
        unauthorized: (m) => m,
        notFound: (m) => m,
        validation: (m, _) => m,
        conflict: (m) => m,
        database: (m) => m,
        permission: (m) => m,
        biometric: (m) => m,
        storage: (m) => m,
        unexpected: (m) => m,
      );
}
