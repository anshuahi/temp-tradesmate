import 'package:tradesmate_flutter/com/tradesmate/app/modules/add_customer/domain/entities/customer.dart';

import '../../../../base/api/model/result_state.dart';
import '../../domain/repositories/add_customer_repo.dart';
import '../datasource/add_customer_remote_data_source.dart';

class AddCustomerRepoImpl extends AddCustomerRepo {
  final AddCustomerRemoteDataSource _dataSource;

  AddCustomerRepoImpl({required AddCustomerRemoteDataSource dataSource})
    : _dataSource = dataSource;

  @override
  Future<ResultState> addCustomer({required Customer customer}) async {
    var response = await _dataSource.addCustomer(customer: customer);
    if (response is SuccessResultState) {
      return SuccessResultState(
        data: "Customer Added Successfully",
        message: response.message,
      );
    } else {
      return response;
    }
  }
}
