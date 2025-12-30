import '../../../../base/api/model/result_state.dart';
import '../../../../base/domain/repository/base_repository.dart';
import '../entities/customer.dart';

abstract class AddCustomerRepo extends BaseRepository {
  Future<ResultState> addCustomer({required Customer customer});
}
