import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/service/user_service.dart';

Future<Map<String, dynamic>?> login(String user_id, String password) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/auth/login',
  ); // Replace with actual API URL

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': user_id, 'password': password}),
    );

    if (response.statusCode == 200) {
      // print("success response ${response.body}");
      return jsonDecode(response.body); // Handle token or response data
    } else {
      // print('Login failed: ${response.body}');
      return null;
    }
  } catch (e) {
    // print('Error: $e');
    return null;
  }
}
