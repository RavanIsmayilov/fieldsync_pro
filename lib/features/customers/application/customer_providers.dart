import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/features/customers/data/repositories/customer_repository_impl.dart';
import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';
import 'package:fieldsync_pro/features/customers/domain/repositories/customer_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<CustomerRepository> customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return CustomerRepositoryImpl(database.customerDao);
});

final StreamProvider<List<Customer>> allCustomersProvider = StreamProvider<List<Customer>>((ref) {
  return ref.watch(customerRepositoryProvider).watchAll();
});

final StreamProviderFamily<Customer?, String> customerByIdProvider =
    StreamProvider.family<Customer?, String>((ref, id) {
  return ref.watch(customerRepositoryProvider).watchById(id);
});
