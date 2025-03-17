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
