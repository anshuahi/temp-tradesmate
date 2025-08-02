
import '../../../api/base_use_case.dart';

class CommonUseCaseResult extends UseCaseResult {
  final bool success;
  final String? successMsg;
  final String? errorMsg;
  final Exception? exe;
  final int? errCode;

  CommonUseCaseResult({
    required this.success,
    this.successMsg,
    this.errorMsg,
    this.errCode,
    this.exe,
  }) : super(errorCode: errCode, exception: exe);
}
