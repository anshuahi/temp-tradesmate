import '../../../../../base/bloc/base_state.dart';

final class AddCustomerState extends BaseState {
  final AddCustomerStatus status;
  final String? errorMessage;

  const AddCustomerState({
    this.status = AddCustomerStatus.initial,
    this.errorMessage,
  });

  AddCustomerState copyWith({AddCustomerStatus? status, String? errorMessage}) {
    return AddCustomerState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => super.props..addAll([status, errorMessage]);
}

enum AddCustomerStatus { initial, submit, success, failure }
