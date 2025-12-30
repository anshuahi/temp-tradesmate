import 'package:tradesmate_flutter/com/tradesmate/app/modules/add_customer/domain/entities/customer.dart';

import '../../../../base/api/model/result_state.dart';
import '../../../../network/api/api_endpoints.dart';
import '../../../../network/api/api_service_type.dart';
import '../../../../network/manager/communication_manager.dart';

abstract class AddCustomerRemoteDataSource {
  Future<ResultState> addCustomer({required Customer customer});
}

class AddCustomerRemoteDataSourceImpl implements AddCustomerRemoteDataSource {
  final CommunicationManager _manager;

  AddCustomerRemoteDataSourceImpl({
    required CommunicationManager communicationManager,
  }) : _manager = communicationManager;

  @override
  Future<ResultState> addCustomer({required Customer customer}) async {
    return await _manager.callApiInterface(
      ApiEndpoints.addCustomer,
      params: customer.toJson(),
      serviceType: ApiServiceType.base,
      requestType: RequestType.post,
    );
  }
}
