import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/modules/add_customer/data/datasource/add_customer_remote_data_source.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/modules/add_customer/ui/view/add_customer_page.dart';

import '../../../../main.dart';
import '../auth/Login.dart';
import '../components/HomePage.dart';
import '../modules/add_customer/data/repository/add_customer_repo_impl.dart';
import '../modules/add_customer/domain/repositories/add_customer_repo.dart';
import '../modules/add_customer/domain/usecase/analysis_use_case.dart';
import '../modules/add_customer/ui/bloc/add_customer_bloc.dart';
import '../network/manager/communication_manager.dart';
import '../pages/splash_screen.dart';

class AppRoute {
  static const routeLogin = "/login";
  static const routeHome = "/home";
  static const routeSettings = "/settings";
  static const routeSplash = "/splash";
  static const routeAddCustomer = "/addCustomer";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case routeSplash:
        return MaterialPageRoute(
          builder: (context) {
            return SplashScreen();
          },
        );
      case routeLogin:
        return MaterialPageRoute(
          builder: (context) {
            return LoginPage();
          },
        );
      case routeHome:
        return MaterialPageRoute(
          builder: (context) {
            return MainScreen();
          },
        );
      case routeAddCustomer:
        if (!getItInstance.isRegistered<AddCustomerRemoteDataSource>()) {
          getItInstance.registerSingleton<AddCustomerRemoteDataSource>(
            AddCustomerRemoteDataSourceImpl(
              communicationManager: getItInstance<CommunicationManager>(),
            ),
          );
        }
        if (!getItInstance.isRegistered<AddCustomerRepo>()) {
          getItInstance.registerSingleton<AddCustomerRepo>(
            AddCustomerRepoImpl(
              dataSource: getItInstance<AddCustomerRemoteDataSource>(),
            ),
          );
        }

        if (!getItInstance.isRegistered<AddCustomerUseCase>()) {
          getItInstance.registerSingleton<AddCustomerUseCase>(
            AddCustomerUseCaseImpl(
              meStatRepo: getItInstance<AddCustomerRepo>(),
            ),
          );
        }

        if (!getItInstance.isRegistered<AddCustomerBloc>()) {
          getItInstance.registerSingleton(
            AddCustomerBloc(
              addCustomerUseCase: getItInstance<AddCustomerUseCase>(),
            ),
          );
        }

        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider<AddCustomerBloc>(
                    create: (context) => getItInstance<AddCustomerBloc>(),
                  ),
                ],
                child: WillPopScope(
                  onWillPop: () {
                    return Future.value(false);
                  },
                  child: const AddCustomerPage(),
                ),
              ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text(""))),
        );
    }
  }
}
