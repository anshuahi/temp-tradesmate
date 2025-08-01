import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';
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
      List<Job> jobs =
      (parsedJson['jobs'] as List)
          .map((jobJson) => Job.fromJson(jobJson))
          .toList();
      UserService().setAllJobs(jobs);
      return jobs;
    } else {
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'getAllJobs API returned non-200 status code: ${response.statusCode}',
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
        scope.setTag('function', 'getAllJobs');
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

Future<Map<String, dynamic>?> addJob(Job job) async {
  final url = Uri.parse(
    // 'https://tradesmate-backend.onrender.com/api/jobs/all?agent_id=$agentId',
    '${UserService().baseUrl}api/jobs/add',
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
      // Log non-201 status codes to Sentry
      await Sentry.captureMessage(
        'addJob API returned non-201 status code: ${response.statusCode}',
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
        scope.setTag('function', 'addJob');
        scope.setTag('job_id', job.id ?? 'unknown');
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'job_id': job.id,
          'job_title': job.title,
          'url': url.toString(),
        });
      },
    );
    // print('Error: $e');
    return null;
  }
}

// Update job status using index
Future<bool> updateJobStatusByIndex(int index, String newStatus) async {
  final job = UserService().getJobs[index];
  final jobId = job.id;

  if (jobId == null || jobId.isEmpty) {
    await Sentry.captureMessage(
      'updateJobStatusByIndex called with job having null or empty ID at index $index',
      level: SentryLevel.warning,
    );
    return false;
  }

  return await updateJobStatus(jobId, newStatus);
}

// helper method that does the actual API call with the job ID
Future<bool> updateJobStatus(String jobId, String newStatus) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/jobs/update-status/$jobId',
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
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'updateJobStatus API returned non-200 status code: ${response.statusCode}',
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
        scope.setTag('function', 'updateJobStatus');
        scope.setTag('job_id', jobId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'job_id': jobId,
          'new_status': newStatus,
          'url': url.toString(),
        });
      },
    );
    return false;
  }
}

// Delete job by index
Future<bool> deleteJobByIndex(int index) async {
  final job = UserService().getJobs[index];
  final jobId = job.id;

  if (jobId == null || jobId.isEmpty) {
    await Sentry.captureMessage(
      'deleteJobByIndex called with job having null or empty ID at index $index',
      level: SentryLevel.warning,
    );
    return false;
  }

  return await deleteJob(jobId);
}

// helper method that does the actual API call to delete a job
Future<bool> deleteJob(String jobId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/jobs/delete/$jobId',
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
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'deleteJob API returned non-200 status code: ${response.statusCode}',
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
        scope.setTag('function', 'deleteJob');
        scope.setTag('job_id', jobId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'job_id': jobId,
          'url': url.toString(),
        });
      },
    );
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
    await Sentry.captureMessage(
      'updateJobByIndex called with job having null or empty ID at index $index',
      level: SentryLevel.warning,
    );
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
    '${UserService().baseUrl}api/jobs/update/$jobId',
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
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'updateJob API returned non-200 status code: ${response.statusCode}',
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
        scope.setTag('function', 'updateJob');
        scope.setTag('job_id', jobId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'job_id': jobId,
          'update_data': updateData,
          'url': url.toString(),
        });
      },
    );
    return false;
  }
}