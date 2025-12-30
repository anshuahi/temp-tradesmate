import '../../environment/manager/environment_manager.dart';
import 'api_service_type.dart';

class ApiHelper {
  static String getBaseUrl(ApiServiceType type) {
    switch (type) {
      case ApiServiceType.base:
        return EnvironmentManager.getBaseUserUrl();
      default:
        return EnvironmentManager.getBaseUserUrl();
    }
  }
}
