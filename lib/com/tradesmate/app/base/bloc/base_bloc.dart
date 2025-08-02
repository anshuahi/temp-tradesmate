import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../main.dart';
import '../../preference/preference_manager.dart';

abstract class BaseBloc<S, V> extends Bloc<S, V> {
  late final PreferenceManager preferenceManager;

  BaseBloc(super.initialState) {
    if (getItInstance.isRegistered<PreferenceManager>()) {
      preferenceManager = getItInstance<PreferenceManager>();
    }
  }
}
