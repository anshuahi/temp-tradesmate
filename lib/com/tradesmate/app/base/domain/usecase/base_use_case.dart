// abstract class BaseUseCase {
//   //Future<TResult> getData(TParams params);
// }

class UseCaseResult {
  final Exception? exception;
  final int? errorCode;

  UseCaseResult({
    required this.errorCode,
    required this.exception,
  });

  bool get isSuccess => (errorCode == null);
}
