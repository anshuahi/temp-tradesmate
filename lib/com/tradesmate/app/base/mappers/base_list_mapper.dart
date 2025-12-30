
abstract class BaseListMapper<TOutput, TInput>{

  Future<TOutput> convertResponseToEntity(TInput input);

}