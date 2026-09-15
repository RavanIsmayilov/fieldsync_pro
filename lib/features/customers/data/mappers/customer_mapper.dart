import 'package:fieldsync_pro/core/database/app_database.dart';
import 'package:fieldsync_pro/core/database/tables/tables.dart';
import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';

extension CustomerMapper on CustomerEntity {
  Customer toDomain() => Customer(
        id: id,
        name: name,
        serviceAddress: serviceAddress,
        syncStatus: syncStatus,
        contactPhone: contactPhone,
        contactEmail: contactEmail,
        latitude: latitude,
        longitude: longitude,
        notes: notes,
      );
}
