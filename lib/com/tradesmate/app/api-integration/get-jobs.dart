import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job.dart';
import '../service/user_service.dart';

Future<List<Job>> getAllJobs(String agentId) async {
<<<<<<< HEAD
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/jobs/all?agent_id=$agentId',
    '${UserService().baseUrl}api/jobs/all?agent_id=$agentId',
  ); // Replace with actual API URL
=======
  final businessId = UserService().businessId;
  
  if (businessId.isEmpty) {
    print('Warning: Business ID is empty. Cannot fetch jobs from new API.');
    return List.empty();
  }

  final token = UserService().accessToken;
  final scheme = UserService().authScheme;
  final url = Uri.parse(
    '${UserService().baseUrl}api/crm/$businessId/jobs/',
  );
>>>>>>> phase1task

  try {
    final response = await http.get(
      url,
<<<<<<< HEAD
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Job> jobs =
      (parsedJson['jobs'] as List)
          .map((jobJson) => Job.fromJson(jobJson))
          .toList();
      UserService().setAllJobs(jobs);
      return jobs;
    } else {
      return List.empty();
    }
  } catch (e) {
=======
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$scheme $token',
      },
    );

    print('=== GET ALL JOBS DEBUG ===');
    print('URL: $url');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('==============================');

    if (response.statusCode == 200) {
      final dynamic decodedResponse = jsonDecode(response.body);
      List<dynamic> jobsJson = [];

      if (decodedResponse is List) {
        jobsJson = decodedResponse;
      } else if (decodedResponse is Map) {
        jobsJson = decodedResponse['results'] ?? decodedResponse['jobs'] ?? [];
      }

      List<Job> jobs = jobsJson
          .map((jobJson) => Job.fromJson(jobJson))
          .toList();
      
      UserService().setAllJobs(jobs);
      return jobs;
    } else {
      print('Failed to fetch jobs: ${response.statusCode}');
      return List.empty();
    }
  } catch (e) {
    print('Error fetching jobs: $e');
>>>>>>> phase1task
    return List.empty();
  }
}

<<<<<<< HEAD
Future<Map<String, dynamic>?> addJob(Job job) async {
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/jobs/all?agent_id=$agentId',
    '${UserService().baseUrl}api/jobs/add/',
  ); // Replace with actual API URL
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(job.toJson()),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body); // Handle token or response data
    } else {
      return null;
    }
  } catch (e) {
    // print('Error: $e');
=======
Future<Map<String, dynamic>?> addJob(Job job, {String? customerId, String? technicianId}) async {
  final businessId = UserService().businessId;
  
  if (businessId.isEmpty) {
    print('Error: Business ID not found. Please fetch businesses first.');
    return null;
  }
  
  final url = Uri.parse(
    '${UserService().baseUrl}api/crm/$businessId/jobs/create/',
  );
  
  try {
    // Prepare request body according to Django API
    final requestBody = {
      'title': job.title,
      'description': job.description,
      'scheduled_at': job.date, // User's job.date is formatted as ISO string
      'status': job.status,
      // If we have actual IDs from selection, use them. 
      // Otherwise, the backend might handle it differently or fail
      'customer': customerId,
      'technician': technicianId,
    };
    
    final token = UserService().accessToken;
    final scheme = UserService().authScheme;

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$scheme $token',
      },
      body: jsonEncode(requestBody),
    );

    print('=== ADD JOB DEBUG ===');
    print('Business ID: $businessId');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('========================');

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print('Failed to add job: ${response.statusCode} - ${response.body}');
      return null;
    }
  } catch (e) {
    print('Error adding job: $e');
>>>>>>> phase1task
    return null;
  }
}

// Update job status using index
Future<bool> updateJobStatusByIndex(int index, String newStatus) async {
  final job = UserService().getJobs[index];
  final jobId = job.id;

  if (jobId == null || jobId.isEmpty) {
    return false;
  }

  return await updateJobStatus(jobId, newStatus);
}

// helper method that does the actual API call with the job ID
Future<bool> updateJobStatus(String jobId, String newStatus) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/jobs/update-status/$jobId/',
  );

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': newStatus}),
    );

    if (response.statusCode == 200) {
      UserService().updateJobStatus(jobId, newStatus);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

// Delete job by index
Future<bool> deleteJobByIndex(int index) async {
  final job = UserService().getJobs[index];
  final jobId = job.id;

  if (jobId == null || jobId.isEmpty) {
    return false;
  }

  return await deleteJob(jobId);
}

// helper method that does the actual API call to delete a job
Future<bool> deleteJob(String jobId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/jobs/delete/$jobId/',
  );

  try {
    final response = await http.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      UserService().removeJob(jobId);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

Future<bool> updateJobByIndex(int index, {
  required String title,
  required String description,
  required String assignTo,
  required String customer,
  required String date,
}) async {
  final job = UserService().getJobs[index];
  final jobId = job.id;

  if (jobId == null || jobId.isEmpty) {
    return false;
  }

  return await updateJob(
    jobId,
    title: title,
    description: description,
    assignTo: assignTo,
    customer: customer,
    date: date,
  );
}

// NEW: Update job details
Future<bool> updateJob(String jobId, {
  required String title,
  required String description,
  required String assignTo,
  required String customer,
  required String date,
}) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/jobs/update/$jobId/',
  );

  final updateData = {
    'title': title,
    'description': description,
    'assignTo': assignTo,
    'customer': customer,
    'date': date,
  };

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(updateData),
    );

    if (response.statusCode == 200) {
      // Update the job in UserService
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final updatedJob = Job.fromJson(responseData['job']);
      UserService().updateJobDetails(jobId, updatedJob);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}
