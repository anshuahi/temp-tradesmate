import 'package:tradesmate_flutter/com/tradesmate/app/preference/preference_manager.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/preference/preference_methods.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/preference/preference_tags.dart';

import '../environment/constants/environment_constants.dart';

class PreferenceManagerImpl implements PreferenceManager {
  late final PreferenceMethods preferenceMethods;

  PreferenceManagerImpl({required this.preferenceMethods});

  @override
  bool isDarkTheme() {
    return false;
  }

  @override
  Future<bool> setDarkTheme(bool value) {
    return preferenceMethods.setBool(PreferenceTags.isDarkTheme, value);
  }

  @override
  String getLanguage() {
    return preferenceMethods.getString(
      PreferenceTags.selectedLanguage,
      defaultValue: "",
    );
  }

  @override
  Future<bool> setLanguage(String value) {
    return preferenceMethods.setString(PreferenceTags.selectedLanguage, value);
  }

  @override
  bool isLoggedIn() {
    return preferenceMethods.getBool(PreferenceTags.isLoggedIn);
  }

  @override
  Future<bool> setLoggedIn(bool value) {
    return preferenceMethods.setBool(PreferenceTags.isLoggedIn, value);
  }

  @override
  Future<bool> setEnvironmentType(String value) {
    return preferenceMethods.setString(PreferenceTags.environmentName, value);
  }

  @override
  String getDeviceId() {
    return preferenceMethods.getString(PreferenceTags.deviceId);
  }

  @override
  Future<bool> setDeviceId(String value) {
    return preferenceMethods.setString(PreferenceTags.deviceId, value);
  }

  @override
  String getDeviceName() {
    return preferenceMethods.getString(PreferenceTags.deviceName);
  }

  @override
  Future<bool> setDeviceName(String value) {
    return preferenceMethods.setString(PreferenceTags.deviceName, value);
  }

  @override
  String getDeviceVersion() {
    return preferenceMethods.getString(PreferenceTags.deviceVersion);
  }

  @override
  Future<bool> setDeviceVersion(String value) {
    return preferenceMethods.setString(PreferenceTags.deviceVersion, value);
  }

  @override
  String getDeviceModelName() {
    return preferenceMethods.getString(PreferenceTags.deviceModelName);
  }

  @override
  Future<bool> setDeviceModelName(String value) {
    return preferenceMethods.setString(PreferenceTags.deviceModelName, value);
  }

  @override
  String getAppName() {
    return preferenceMethods.getString(PreferenceTags.appName);
  }

  @override
  Future<bool> setAppName(String value) {
    return preferenceMethods.setString(PreferenceTags.appName, value);
  }

  @override
  String getBuildNumber() {
    return preferenceMethods.getString(PreferenceTags.appBuildNumber);
  }

  @override
  Future<bool> setBuildNumber(String value) {
    return preferenceMethods.setString(PreferenceTags.appBuildNumber, value);
  }

  @override
  Future<bool> setApiToken(String value) {
    return preferenceMethods.setString(PreferenceTags.apiToken, value);
  }

  @override
  String getApiToken() {
    return preferenceMethods.getString(PreferenceTags.apiToken);
  }

  @override
  Future<bool> setCartCount(int value) {
    return preferenceMethods.setInt(PreferenceTags.userCartCount, value);
  }

  @override
  int getCartCount() {
    return preferenceMethods.getInt(PreferenceTags.userCartCount);
  }

  @override
  Future<bool> setEmail(String value) {
    return preferenceMethods.setString(PreferenceTags.userEmail, value);
  }

  @override
  String getEmail() {
    return preferenceMethods.getString(PreferenceTags.userEmail);
  }

  @override
  Future<bool> setFirstName(String value) {
    return preferenceMethods.setString(PreferenceTags.userFirstName, value);
  }

  @override
  String getFirstName() {
    return preferenceMethods.getString(PreferenceTags.userFirstName);
  }

  @override
  Future<bool> setLastName(String value) {
    return preferenceMethods.setString(PreferenceTags.userLastName, value);
  }

  @override
  String getLastName() {
    return preferenceMethods.getString(PreferenceTags.userLastName);
  }

  @override
  Future<bool> setMobile(String value) {
    return preferenceMethods.setString(PreferenceTags.userMobile, value);
  }

  @override
  String getMobile() {
    return preferenceMethods.getString(PreferenceTags.userMobile);
  }

  @override
  Future<bool> setUserId(String value) {
    return preferenceMethods.setString(PreferenceTags.userId, value);
  }

  @override
  String getUserId() {
    return preferenceMethods.getString(PreferenceTags.userId);
  }

  @override
  Future<bool> setUserType(int value) {
    return preferenceMethods.setInt(PreferenceTags.userType, value);
  }

  @override
  int getUserType() {
    return preferenceMethods.getInt(PreferenceTags.userType);
  }

  @override
  String getFullName() {
    return '${preferenceMethods.getString(PreferenceTags.userFirstName)} ${preferenceMethods.getString(PreferenceTags.userLastName)}'
        .trim();
  }

  @override
  int getPaidStatus() {
    return preferenceMethods.getInt(PreferenceTags.userPaidStatus);
  }

  @override
  Future<bool> setPaidStatus(int value) {
    return preferenceMethods.setInt(PreferenceTags.userPaidStatus, value);
  }

  @override
  bool isExamPreferenceSelected() {
    return preferenceMethods.getBool(PreferenceTags.examPreferenceSelected);
  }

  @override
  Future<bool> setExamPreferenceSelected(bool value) {
    return preferenceMethods.setBool(
      PreferenceTags.examPreferenceSelected,
      value,
    );
  }

  @override
  Future<bool> setExamGoalId(String value) {
    return preferenceMethods.setString(PreferenceTags.examGoalId, value);
  }

  @override
  String getExamGoalId() {
    return preferenceMethods.getString(PreferenceTags.examGoalId);
  }

  @override
  Future<bool> setExamCategoryId(String value) {
    return preferenceMethods.setString(PreferenceTags.examCategoryId, value);
  }

  @override
  String getExamCategoryId() {
    return preferenceMethods.getString(PreferenceTags.examCategoryId);
  }

  @override
  Future<bool> setExamSubCategoryId(String value) {
    return preferenceMethods.setString(PreferenceTags.examSubCategoryId, value);
  }

  @override
  String getExamSubCategoryId() {
    return preferenceMethods.getString(PreferenceTags.examSubCategoryId);
  }

  @override
  Future<bool> clearData() async {
    return await preferenceMethods.clear();
  }

  @override
  String getPinCode() {
    return preferenceMethods.getString(PreferenceTags.pinCode);
  }

  @override
  Future<bool> setPinCode(String value) {
    return preferenceMethods.setString(PreferenceTags.pinCode, value);
  }

  @override
  Future<bool> setFlatNo(String value) {
    return preferenceMethods.setString(PreferenceTags.flatNo, value);
  }

  @override
  String getFlatNo() {
    return preferenceMethods.getString(PreferenceTags.flatNo);
  }

  @override
  Future<bool> setArea(String value) {
    return preferenceMethods.setString(PreferenceTags.area, value);
  }

  @override
  String getArea() {
    return preferenceMethods.getString(PreferenceTags.area);
  }

  @override
  Future<bool> setLandmark(String value) {
    return preferenceMethods.setString(PreferenceTags.landmark, value);
  }

  @override
  String getLandmark() {
    return preferenceMethods.getString(PreferenceTags.landmark);
  }

  @override
  Future<bool> setCity(String value) {
    return preferenceMethods.setString(PreferenceTags.city, value);
  }

  @override
  String getCity() {
    return preferenceMethods.getString(PreferenceTags.city);
  }

  @override
  Future<bool> setState(String value) {
    return preferenceMethods.setString(PreferenceTags.state, value);
  }

  @override
  String getState() {
    return preferenceMethods.getString(PreferenceTags.state);
  }

  @override
  Future<bool> setProfileImage(String value) {
    return preferenceMethods.setString(PreferenceTags.profileImage, value);
  }

  @override
  String getProfileImage() {
    return preferenceMethods.getString(PreferenceTags.profileImage);
  }

  @override
  String getEnvironmentType() {
    if (preferenceMethods.getString(PreferenceTags.environmentName).isEmpty) {
      return EnvironmentConstants.debug;
    } else {
      return preferenceMethods.getString(PreferenceTags.environmentName);
    }
  }

  @override
  Future<bool> setKey(String key, String value) {
    return preferenceMethods.setString(key, value);
  }

  @override
  Future<bool> openWithAndroid(bool value) {
    throw preferenceMethods.setBool(PreferenceTags.openWithAndroid, value);
  }

  @override
  String getValueFromKey(String key) {
    return preferenceMethods.getString(key);
  }

  @override
  String getAppVersionCode() {
    return preferenceMethods.getString(PreferenceTags.appVersionCode);
  }

  @override
  Future<bool> setAppVersionCode(String value) {
    return preferenceMethods.setString(PreferenceTags.appVersionCode, value);
  }

  @override
  Future<bool> setAdminToken(String value) {
    return preferenceMethods.setString(PreferenceTags.adminToken, value);
  }

  @override
  String getAdminToken() {
    return preferenceMethods.getString(PreferenceTags.adminToken);
  }

  @override
  bool getShowNewTagOnFreeLiveClasses() {
    return preferenceMethods.getBool(
      PreferenceTags.showNewTagOnFreeLiveClasses,
      defaultValue: true,
    );
  }

  @override
  Future<bool> setShowNewTagOnFreeLiveClasses(bool value) {
    return preferenceMethods.setBool(
      PreferenceTags.showNewTagOnFreeLiveClasses,
      value,
    );
  }

  @override
  String getAiSourceScreen() {
    return preferenceMethods.getString(PreferenceTags.aiSourceScreen);
  }

  @override
  Future<bool> setAiSourceScreen(String value) {
    return preferenceMethods.setString(PreferenceTags.aiSourceScreen, value);
  }

  @override
  bool getShowNewTagOnNcert() {
    return preferenceMethods.getBool(
      PreferenceTags.showNewTagOnNcert,
      defaultValue: true,
    );
  }

  @override
  Future<bool> setShowNewTagOnNcert(bool value) {
    return preferenceMethods.setBool(PreferenceTags.showNewTagOnNcert, value);
  }

  @override
  bool getShowNotificationUnreadStatus() {
    return preferenceMethods.getBool(PreferenceTags.notificationUnreadStatus);
  }

  @override
  Future<bool> setShowNotificationUnreadStatus(bool status) {
    return preferenceMethods.setBool(
      PreferenceTags.notificationUnreadStatus,
      status,
    );
  }
}
