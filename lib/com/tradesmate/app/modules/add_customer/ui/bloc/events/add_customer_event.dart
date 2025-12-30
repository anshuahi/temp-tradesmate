import '../../../../../base/bloc/base_event.dart';
import '../../../domain/entities/customer.dart';

abstract class AddCustomerEvent extends BaseEvent {}

final class SubmitCustomerFormEvent extends AddCustomerEvent {
  final Customer customer;

  SubmitCustomerFormEvent({required this.customer});

  @override
  List<Object?> get props => [customer];
}
