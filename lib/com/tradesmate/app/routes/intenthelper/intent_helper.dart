import 'package:flutter/cupertino.dart';

import '../../app_constants/app.dart';
import '../app_route.dart';

goToSettingsPage({dynamic arguments}) {
  Navigator.pushNamed(App.context!, AppRoute.routeSplash, arguments: arguments);
}

goToLoginPagePage({dynamic arguments}) {
  Navigator.pushNamed(App.context!, AppRoute.routeLogin, arguments: arguments);
}

goToHomePage({dynamic arguments}) {
  Navigator.pushNamed(App.context!, AppRoute.routeHome, arguments: arguments);
}

goToAddCustomerPage({dynamic arguments}) {
  Navigator.pushNamed(
    App.context!,
    AppRoute.routeAddCustomer,
    arguments: arguments,
  );
}

void goToPreviousPage() {
  Navigator.pop(App.context!);
}
