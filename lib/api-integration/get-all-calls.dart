import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

Future<AllCall?> getAllCalls(String agentId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}get-all-call-list?agent_id=$agentId',
  ); // Replace with actual API URL

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      AllCall allCall = AllCall.fromJson(jsonDecode(response.body));
      // print(allCall.calls.length);
      UserService().setAllCalls(allCall);
      return allCall;
    } else {
      return null;
    }
  } catch (e) {
    return null;
  }
}
