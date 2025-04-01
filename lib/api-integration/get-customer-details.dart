import 'dart:convert';
import 'package:http/http.dart' as http;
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
      return List.empty();
    }
  } catch (e) {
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
      return null;
    }
  } catch (e) {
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
      return false;
    }
  } catch (e) {
    return false;
  }
}


//delete customer
Future<bool> deleteCustomerByIndex(int index) async {
  final Customer = UserService().getCustomers[index];
  final CustomerId = Customer.id;

  if (CustomerId == null || CustomerId.isEmpty) {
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
      return false;
    }
  } catch (e) {
    return false;
  }
}
