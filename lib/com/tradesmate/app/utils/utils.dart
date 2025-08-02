import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../environment/constants/environment_constants.dart';

launchURL(String url, {String errMsg = ""}) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.inAppWebView);
  } else {
    // LogManager.appLog("Could not launch URL $url");
    if (errMsg.isNotEmpty) {}
  }
}

bool isUrlCorrect(String? imagePath) {
  if (imagePath != null && imagePath.isNotEmpty) {
    bool validURL = Uri.parse(imagePath).isAbsolute;
    return validURL;
  }
  return false;
}

bool isTabletDevice() {
  var shortestSide =
      MediaQueryData.fromWindow(
        WidgetsBinding.instance.window,
      ).size.shortestSide;
  if (shortestSide >= 600) {
    return true;
  } else {
    return false;
  }
}

bool isDarkTheme() {
  try {
    return false;
    // return getItInstance<PreferenceManager>().isDarkTheme();
  } catch (e) {
    // FirebaseCrashlyticsManager.recordCatchBlock(e, StackTrace.current);
    return false;
  }
}

Future<bool> isConnected() async {
  try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      return true;
    } else {
      return false;
    }
  } on SocketException catch (_) {
    return false;
  }
}

String getMapCheckedString(Map? map, String key, {String defaultValue = ''}) {
  try {
    return map != null && map.containsKey(key)
        ? map[key] != null
            ? map[key].toString().toLowerCase() != 'null'
                ? map[key].toString()
                : defaultValue
            : defaultValue
        : defaultValue;
  } catch (e) {
    return defaultValue;
  }
}

bool getMapCheckedBool(Map? map, String key, {bool defaultValue = false}) {
  try {
    if (map != null && map.containsKey(key) && map[key] != null) {
      return map[key].toString().toLowerCase() == 'true';
    } else {
      return defaultValue;
    }
  } catch (e) {
    // FirebaseCrashlyticsManager.recordCatchBlock(e, StackTrace.current);
    return defaultValue;
  }
}

Map<String, dynamic> getMapCheckedMap(Map? map, String key) {
  try {
    Map<String, dynamic> rMap;
    if (map != null &&
        map.containsKey(key) &&
        map[key] != null &&
        map[key] is Map<String, dynamic>) {
      rMap = map[key];
    } else {
      rMap = <String, dynamic>{};
    }
    return rMap;
  } catch (e) {
    // FirebaseCrashlyticsManager.recordCatchBlock(e, StackTrace.current);
  }
  return <String, dynamic>{};
}

double getMapCheckedDouble(Map? map, String key, {double defaultValue = 0}) {
  try {
    if (map != null && map.containsKey(key) && map[key] != null) {
      var d = map[key];
      return double.parse(d.toString());
    } else {
      return defaultValue;
    }
  } catch (e) {
    // FirebaseCrashlyticsManager.recordCatchBlock(e, StackTrace.current);
    return defaultValue;
  }
}

int getMapCheckedInt(Map? map, String key, {int defaultValue = 0}) {
  try {
    if (map != null && map.containsKey(key) && map[key] != null) {
      var d = map[key];
      return double.parse(d.toString()).toInt();
    } else {
      return defaultValue;
    }
  } catch (e) {
    // FirebaseCrashlyticsManager.recordCatchBlock(e, StackTrace.current);
    return defaultValue;
  }
}

dynamic getMapCheckedValue(Map? map, String key, dynamic defaultValue) {
  try {
    return map != null && map.containsKey(key)
        ? map[key] ?? defaultValue
        : defaultValue;
  } catch (e) {
    return defaultValue;
  }
}

logout(bool logout) {
  if (logout) {
    logOutUser();
  }
}

double getFileSize(int fileSize) {
  if (fileSize <= 0) return 0;

  double sizeInMb = (fileSize / (1024 * 1024));
  return double.parse(sizeInMb.toStringAsFixed(2));
}

hideFlutterSoftKeyboard({
  required Function() onHide,
  Duration duration = const Duration(milliseconds: 200),
}) async {
  SystemChannels.textInput.invokeMethod('TextInput.hide');
  Future.delayed(duration, () {
    onHide();
  });
}

Future<void> logOutUser({bool isAutomaticLogout = false}) async {}

Future<void> saveUserData(Map<Object?, Object?> arguments) async {}

String convertAndroidEnvToCoreEnv(String envType) {
  var coreEnvType = "Production";
  if (envType == EnvironmentConstants.stag) {
    coreEnvType = "Staging";
  } else if (envType == EnvironmentConstants.dev) {
    coreEnvType = "Dev";
  }
  return coreEnvType;
}
