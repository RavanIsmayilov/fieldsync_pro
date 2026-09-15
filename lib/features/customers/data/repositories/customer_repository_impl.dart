import 'package:collection/collection.dart';
import 'package:fieldsync_pro/core/database/daos/customer_dao.dart';
import 'package:fieldsync_pro/features/customers/data/mappers/customer_mapper.dart';
import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';
import 'package:fieldsync_pro/features/customers/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl(this._dao);

  final CustomerDao _dao;

  @override
  Stream<List<Customer>> watchAll() => _dao.watchAll().map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Future<Customer?> getById(String id) async => (await _dao.getById(id))?.toDomain();

  @override
  Stream<Customer?> watchById(String id) => _dao.watchAll().map(
        (rows) => rows.where((row) => row.id == id).map((row) => row.toDomain()).firstOrNull,
      );
}
