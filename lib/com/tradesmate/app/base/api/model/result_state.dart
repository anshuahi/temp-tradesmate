abstract class ResultState<T> {}

class SuccessResultState<T> extends ResultState<T> {
  final T? data;
  String message;
  dynamic extraData;

  SuccessResultState({this.data,this.message='',this.extraData});
}

class ErrorResultState extends ResultState {
  ErrorResultState({required this.message, required this.errorCode});

  String message;
  int errorCode;
}
