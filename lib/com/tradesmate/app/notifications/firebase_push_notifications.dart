import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class FirebasePushNotifications {
  static void initializeNotifications() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      Future.delayed(const Duration(milliseconds: 700), () {
        _handleNotification(message);
      });
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage? message) {});
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage? message) {
      _handleNotification(message);
    });
  }

  static _handleNotification(RemoteMessage? message) {
    // var isLoggedIn =
    //     PreferenceManager.getBool(PreferenceConstants.isLoggedIn) ?? false;
    if (message != null) {
      var deeplink = message.data["UiConstants.deeplink"] as String?;

      if (deeplink != null) {
        var splitDeepLink = deeplink.split("/");
      } else {}
    }
  }

  Future<String?> getToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      //Failed to fetch token
      return null;
    }
  }
}
