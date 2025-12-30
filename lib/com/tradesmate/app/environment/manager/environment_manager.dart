import '../../preference/preference_manager.dart';
import '../constants/environment_constants.dart';
import '../constants/environment_type.dart';
import '../constants/environment_url.dart';

///By default we are using production URL, if QA or Dev URL not given

class EnvironmentManager {
  static EnvironmentType environmentType = EnvironmentType.debug;
  final PreferenceManager preferenceManager;

  EnvironmentManager(this.preferenceManager) {
    getEnvType();
  }

  void getEnvType() async {
    String env = preferenceManager.getEnvironmentType();
    updateEnv(env);
  }

  static updateEnv(String env) {
    if (env.isEmpty) {
      environmentType = EnvironmentType.debug;
    } else {
      environmentType = EnvironmentManager.getEnvironmentType(env);
    }
  }

  static String getEnvironmentName(EnvironmentType type) {
    switch (type) {
      case EnvironmentType.release:
        return EnvironmentConstants.release;
      case EnvironmentType.stag:
        return EnvironmentConstants.stag;
      case EnvironmentType.dev:
        return EnvironmentConstants.dev;
      default:
        return EnvironmentConstants.debug;
    }
  }

  static EnvironmentType getEnvironmentType(String environmentName) {
    switch (environmentName) {
      case EnvironmentConstants.release:
        return EnvironmentType.release;
      case EnvironmentConstants.stag:
        return EnvironmentType.stag;
      case EnvironmentConstants.dev:
        return EnvironmentType.dev;
      default:
        return EnvironmentType.debug;
    }
  }

  static bool isStagingEnv() {
    switch (environmentType) {
      case EnvironmentType.stag:
        return true;
      default:
        return false;
    }
  }

  static bool isDevEnv() {
    switch (environmentType) {
      case EnvironmentType.dev:
        return true;
      default:
        return false;
    }
  }

  static bool isProdEnv() {
    switch (environmentType) {
      case EnvironmentType.release:
        return true;
      default:
        return false;
    }
  }

  static String getBaseUserUrl() {
    switch (environmentType) {
      case EnvironmentType.release:
      case EnvironmentType.debug:
        return EnvironmentUrl.baseUrlProduction;
      case EnvironmentType.stag:
        return EnvironmentUrl.baseUserStaging;
      case EnvironmentType.dev:
        return EnvironmentUrl.baseUserDev;
    }
  }

  void updateEnvironment() async {
    String env = preferenceManager.getEnvironmentType();
    updateEnv(env);
  }
}
