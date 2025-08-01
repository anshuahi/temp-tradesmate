import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

Future<List<Customer>> getAllCustomers(String agentId) async {
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/customers/all?agent_id=$agentId',
    '${UserService().baseUrl}api/customers/all?agent_id=${agentId}',
  ); // Replace with actual API URL
  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Customer> customers =
      (parsedJson['customers'] as List)
          .map((customerJson) => Customer.fromJson(customerJson))
          .toList();
      UserService().setAllCustomers(customers);
      return customers;
      // return jsonDecode(response.body); // Handle token or response data
    } else {
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'getAllCustomers API returned non-200 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return List.empty();
    }
  } catch (e, stackTrace) {
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('function', 'getAllCustomers');
        scope.setTag('agent_id', agentId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'agent_id': agentId,
          'url': url.toString(),
        });
      },
    );
    return List.empty();
  }
}

Future<Map<String, dynamic>?> addCustomer(Customer customer) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/customers/add',
  ); // Replace with actual API URL
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(customer.toJson()),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body); // Handle token or response data
    } else {
      // Log non-201 status codes to Sentry
      await Sentry.captureMessage(
        'addCustomer API returned non-201 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return null;
    }
  } catch (e, stackTrace) {
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('function', 'addCustomer');
        scope.setTag('customer_id', customer.id ?? 'unknown');
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'customer_id': customer.id,
          'customer_name': customer.name,
          'url': url.toString(),
        });
      },
    );
    return null;
  }
}

// update customer by id
Future<bool> updateCustomer(String? customerId, {
  required String name,
  required String email,
  required String phone,
  required String address,
  required String notes,
}) async {
  if (customerId == null || customerId.isEmpty) {
    await Sentry.captureMessage(
      'updateCustomer called with null or empty customerId',
      level: SentryLevel.warning,
    );
    return false;
  }

  final url = Uri.parse(
    '${UserService().baseUrl}api/customers/update/$customerId',
  );

  final updateData = {
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'notes' : notes,
  };

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(updateData),
    );

    if (response.statusCode == 200) {
      // update the customer in user_service
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final updatedCustomer = Customer.fromJson(responseData['customer']);
      UserService().updateCustomerDetails(customerId, updatedCustomer);
      return true;
    } else {
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'updateCustomer API returned non-200 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return false;
    }
  } catch (e, stackTrace) {
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('function', 'updateCustomer');
        scope.setTag('customer_id', customerId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'customer_id': customerId,
          'update_data': updateData,
          'url': url.toString(),
        });
      },
    );
    return false;
  }
}


//delete customer
Future<bool> deleteCustomerByIndex(int index) async {
  final Customer = UserService().getCustomers[index];
  final CustomerId = Customer.id;

  if (CustomerId == null || CustomerId.isEmpty) {
    await Sentry.captureMessage(
      'deleteCustomerByIndex called with customer having null or empty ID at index $index',
      level: SentryLevel.warning,
    );
    return false;
  }

  return await deleteCustomer(CustomerId);
}

// helper method that does the actual API call to delete a Customer
Future<bool> deleteCustomer(String CustomerId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/Customers/delete/$CustomerId',
  );

  try {
    final response = await http.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      UserService().removeCustomer(CustomerId);
      return true;
    } else {
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'deleteCustomer API returned non-200 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return false;
    }
  } catch (e, stackTrace) {
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('function', 'deleteCustomer');
        scope.setTag('customer_id', CustomerId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'customer_id': CustomerId,
          'url': url.toString(),
        });
      },
    );
    return false;
  }
}