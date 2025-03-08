import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

Future<List<Customer>> getAllCustomers(String agentId) async {
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/customers/all?agent_id=$agentId',
    '${UserService().baseUrl}api/customers/all?agent_id=${agentId}',
  ); // Replace with actual API URL
  print(url);
  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      // print("success response ${response.body}");
      // var body = jsonDecode(response.body);
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Customer> customers =
          (parsedJson['customers'] as List)
              .map((customerJson) => Customer.fromJson(customerJson))
              .toList();
      UserService().setAllCustomers(customers);
      return customers;
      // return jsonDecode(response.body); // Handle token or response data
    } else {
      // print('Login failed: ${response.body}');
      return List.empty();
    }
  } catch (e) {
    // print('Error: $e');
    return List.empty();
  }
}

Future<Map<String, dynamic>?> addCustomer(Customer customer) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/customers/add',
  ); // Replace with actual API URL
  print(customer);
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(customer.toJson()),
    );

    if (response.statusCode == 201) {
      print("success add customer -@_@_@_@_@_@_@_@ ${response.body}");
      // var body = jsonDecode(response.body);
      // Map<String, dynamic> parsedJson = jsonDecode(response.body);
      // List<Customer> customers =
      //     (parsedJson['customers'] as List)
      //         .map((customerJson) => Customer.fromJson(customerJson))
      //         .toList();
      // UserService().setAllCustomers(customers);

      return jsonDecode(response.body); // Handle token or response data
    } else {
      print('add customer failed: ${response.body}');
      return null;
    }
  } catch (e) {
    // print('Error: $e');
    return null;
  }
}
