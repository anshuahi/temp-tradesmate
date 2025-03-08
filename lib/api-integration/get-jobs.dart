import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

Future<List<Job>> getAllJobs(String agentId) async {
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/jobs/all?agent_id=$agentId',
    '${UserService().baseUrl}api/jobs/all?agent_id=$agentId',
  ); // Replace with actual API URL

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      print(parsedJson['jobs'].length);
      List<Job> jobs =
          (parsedJson['jobs'] as List)
              .map(
                (jobJson) =>
                // print("asdfg")
                Job.fromJson(jobJson),
              )
              .toList();
      // (json["data"] as List).map((e) => Call.fromJson(e)).toList(),
      print("pqpepqwpqpqpppqppppppppp ${parsedJson['jobs'] as List}");
      UserService().setAllJobs(jobs);
      return jobs;
    } else {
      return List.empty();
    }
  } catch (e) {
    return List.empty();
  }
}

Future<Map<String, dynamic>?> addJob(Job job) async {
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/jobs/all?agent_id=$agentId',
    '${UserService().baseUrl}api/jobs/add',
  ); // Replace with actual API URL
  print(job);
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(job.toJson()),
    );

    if (response.statusCode == 201) {
      // print("success add job -@_@_@------- ${response.body}");

      return jsonDecode(response.body); // Handle token or response data
    } else {
      // print('add job failed: ${response.body}');
      return null;
    }
  } catch (e) {
    // print('Error: $e');
    return null;
  }
}
