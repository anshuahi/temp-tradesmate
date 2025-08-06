import '../../../../base/api/base_use_case.dart';
import '../../../../base/api/model/result_state.dart';
import '../../../../network/constants/api_constants.dart';
import '../../../../network/constants/error_code_constants.dart';
import '../entities/customer.dart';
import '../repositories/add_customer_repo.dart';

abstract class AddCustomerUseCase {
  Future<AddCustomerUseCaseResult> addCustomer({required Customer customer});
}

class AddCustomerUseCaseImpl implements AddCustomerUseCase {
  final AddCustomerRepo repo;

  AddCustomerUseCaseImpl({required AddCustomerRepo meStatRepo})
    : repo = meStatRepo;

  @override
  Future<AddCustomerUseCaseResult> addCustomer({
    required Customer customer,
  }) async {
    try {
      final ResultState response = await repo.addCustomer(customer: customer);
      if (response is SuccessResultState) {
        return AddCustomerUseCaseResult(success: true, msg: response.message);
      } else {
        response as ErrorResultState;
        if (response.errorCode == ErrorCodeConstants.statusNoInternet) {
          return AddCustomerUseCaseResult(
            success: false,
            errorMsg: ApiConstants.noInternetMessage,
            errCode: response.errorCode,
          );
        } else {
          return AddCustomerUseCaseResult(
            success: false,
            errorMsg: response.message,
            errCode: response.errorCode,
          );
        }
      }
    } on Exception catch (exe) {
      return AddCustomerUseCaseResult(
        success: false,
        errCode: ErrorCodeConstants.statusNotFound,
        exe: exe,
      );
    }
  }
}

class AddCustomerUseCaseResult extends UseCaseResult {
  final bool success;
  final String? errorMsg;
  final String? msg;
  final Exception? exe;
  final int? errCode;

  AddCustomerUseCaseResult({
    required this.success,
    this.msg,
    this.errorMsg,
    this.errCode,
    this.exe,
  }) : super(errorCode: errCode, exception: exe);
}
