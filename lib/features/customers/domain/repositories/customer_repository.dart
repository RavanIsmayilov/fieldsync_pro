import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';

abstract class CustomerRepository {
  Stream<List<Customer>> watchAll();

  Future<Customer?> getById(String id);

  Stream<Customer?> watchById(String id);
}
