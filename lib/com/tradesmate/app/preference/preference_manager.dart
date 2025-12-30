abstract class PreferenceManager {
  Future<bool> setDarkTheme(bool value);

  bool isDarkTheme();

  Future<bool> setLanguage(String value);

  String getLanguage();

  Future<bool> setLoggedIn(bool value);

  bool isLoggedIn();

  String getEnvironmentType();

  Future<bool> setEnvironmentType(String value);

  Future<bool> setDeviceId(String value);

  String getDeviceId();

  Future<bool> setDeviceVersion(String value);

  String getDeviceVersion();

  Future<bool> setDeviceName(String value);

  String getDeviceName();

  Future<bool> setDeviceModelName(String value);

  String getDeviceModelName();

  Future<bool> setAppName(String value);

  String getAppName();

  Future<bool> setBuildNumber(String value);

  String getBuildNumber();

  Future<bool> setUserId(String value);

  String getUserId();

  Future<bool> setFirstName(String value);

  String getFirstName();

  Future<bool> setLastName(String value);

  String getLastName();

  Future<bool> setEmail(String value);

  String getEmail();

  Future<bool> setMobile(String value);

  String getMobile();

  Future<bool> setApiToken(String value);

  String getApiToken();

  Future<bool> setUserType(int value);

  int getUserType();

  Future<bool> setCartCount(int value);

  int getCartCount();

  Future<bool> setPaidStatus(int value);

  int getPaidStatus();

  String getFullName();

  Future<bool> setExamPreferenceSelected(bool value);

  bool isExamPreferenceSelected();

  Future<bool> setExamGoalId(String value);

  String getExamGoalId();

  Future<bool> setExamCategoryId(String value);

  String getExamCategoryId();

  Future<bool> setExamSubCategoryId(String value);

  String getExamSubCategoryId();

  Future<bool> clearData();

  Future<bool> setPinCode(String value);

  String getPinCode();

  Future<bool> setFlatNo(String value);

  String getFlatNo();

  Future<bool> setArea(String value);

  String getArea();

  Future<bool> setLandmark(String value);

  String getLandmark();

  Future<bool> setCity(String value);

  String getCity();

  Future<bool> setState(String value);

  String getState();

  Future<bool> setProfileImage(String value);

  String getProfileImage();

  Future<bool> setKey(String key,String value);

  Future<bool> openWithAndroid(bool value);

  String getValueFromKey(String key);

  String getAppVersionCode();

  Future<bool> setAppVersionCode(String value);

  Future<bool> setAdminToken(String value);

  String getAdminToken();

  bool getShowNewTagOnFreeLiveClasses();

  Future<bool> setAiSourceScreen(String value);

  Future<bool> setShowNewTagOnFreeLiveClasses(bool value);

  Future<bool> setShowNewTagOnNcert(bool value);

  bool getShowNewTagOnNcert();

  String getAiSourceScreen();

  bool getShowNotificationUnreadStatus();

  Future<bool> setShowNotificationUnreadStatus(bool status);

}
