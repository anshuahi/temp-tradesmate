import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/modules/add_customer/domain/usecase/analysis_use_case.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/modules/add_customer/ui/bloc/states/add_customer_state.dart';

import '../../../../base/bloc/base_bloc.dart';
import '../../../../routes/intenthelper/intent_helper.dart';
import 'events/add_customer_event.dart';

class AddCustomerBloc extends BaseBloc<AddCustomerEvent, AddCustomerState> {
  final AddCustomerUseCase addCustomerUseCase;
  AddCustomerBloc({required this.addCustomerUseCase})
    : super(AddCustomerState(status: AddCustomerStatus.initial)) {
    on<SubmitCustomerFormEvent>(_onSubmit);
  }

  Future<void> _onSubmit(
    SubmitCustomerFormEvent event,
    Emitter<AddCustomerState> emit,
  ) async {
    try {
      emit(state.copyWith(status: AddCustomerStatus.submit));
      final response = await addCustomerUseCase.addCustomer(
        customer: event.customer,
      );
      if (response.success) {
        emit(state.copyWith(status: AddCustomerStatus.success));
        goToPreviousPage();
      } else {
        emit(
          state.copyWith(
            status: AddCustomerStatus.failure,
            errorMessage: 'Failed to add customer. Please try again.',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AddCustomerStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
