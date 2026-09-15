import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'customer.freezed.dart';

@freezed
abstract class Customer with _$Customer {
  const factory Customer({
    required String id,
    required String name,
    required String serviceAddress,
    required SyncStatus syncStatus,
    String? contactPhone,
    String? contactEmail,
    double? latitude,
    double? longitude,
    String? notes,
  }) = _Customer;
}
