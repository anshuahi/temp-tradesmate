import 'package:permission_handler/permission_handler.dart';

class AppPermissionHandler {
  static Future<bool> checkAndRequestPermission(
    Permission permission, {
    Function()? onPermissionPermanentlyDenied,
  }) async {
    PermissionStatus permissionStatus = await permission.status;
    switch (permissionStatus) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return true;
      case PermissionStatus.denied:
      case PermissionStatus.restricted:
        try {
          PermissionStatus permissionStatus = await permission.request();
          if (permissionStatus.isPermanentlyDenied) {
            onPermissionPermanentlyDenied?.call();
          }
<<<<<<< HEAD
        } catch (e, st) {
=======
        } catch (e, _) {
>>>>>>> phase1task
          // FirebaseCrashlyticsManager.recordCatchBlock(e, st);
          return false;
        }
        break;
      case PermissionStatus.permanentlyDenied:
        onPermissionPermanentlyDenied?.call();
        break;
      default:
        return false;
    }
    bool result =
        (await permission.status.isGranted) ||
        (await permission.status.isLimited);
    if (!result) {
      // LogManager.appLog(
      //   "Permission status is ${await permission.status}  for $permission",
      // );
    }
    return result;
  }
}
