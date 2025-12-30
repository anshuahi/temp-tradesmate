import '../../../../../../main.dart';
import '../../../preference/preference_manager.dart';

abstract class BaseRepository {
  final PreferenceManager preferenceManager =
      getItInstance<PreferenceManager>();

  BaseRepository() {}
}
