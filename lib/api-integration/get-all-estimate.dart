import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/models/estimate.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

//fetch all the estimates using agentId
Future<List<Estimate>> getAllEstimates(String agentId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/all?agent_id=$agentId',
  );

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Estimate> estimates =
      (parsedJson['estimates'] as List)
          .map((estimateJson) => Estimate.fromJson(estimateJson))
          .toList();
      UserService().setAllEstimates(estimates);
      return estimates;
    } else {
      return List.empty();
    }
  } catch (e) {
    return List.empty();
  }
}

// customer estimates separately
Future<List<Estimate>> getCustomerEstimates(String agentId, String customerId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/customer/$customerId?agent_id=$agentId',
  );

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Estimate> estimates =
      (parsedJson['estimates'] as List)
          .map((estimateJson) => Estimate.fromJson(estimateJson))
          .toList();
      return estimates;
    } else {
      return List.empty();
    }
  } catch (e) {
    return List.empty();
  }
}

//fetching estimates using estimate object ID
Future<Estimate?> getEstimateById(String estimateId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/$estimateId',
  );

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      return Estimate.fromJson(parsedJson['estimate']);
    } else {
      return null;
    }
  } catch (e) {
    return null;
  }
}

// adding estimate object
Future<Map<String, dynamic>?> addEstimate(Estimate estimate) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/add',
  );

  final Map<String, dynamic> requestBody = {
    'customerName': estimate.customerName,
    'customerId': estimate.customerId,
    'jobType': estimate.jobType,
    'jobDescription': estimate.jobDescription,
    'estimateDate': estimate.estimateDate.toIso8601String(),
    'validUntilDate': estimate.validUntilDate.toIso8601String(),
    'items': estimate.items.map((item) => item.toJson()).toList(),
    'notes': estimate.notes,
    'agent_id': estimate.agentId,
  };

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  } catch (e) {
    return null;
  }
}

// updating estimate using estimateId
Future<bool> updateEstimate(String? estimateId, Estimate updatedEstimate) async {
  if (estimateId == null || estimateId.isEmpty) {
    return false;
  }

  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/update/$estimateId',
  );

  final Map<String, dynamic> requestBody = {
    'customerName': updatedEstimate.customerName,
    'customerId': updatedEstimate.customerId,
    'jobType': updatedEstimate.jobType,
    'jobDescription': updatedEstimate.jobDescription,
    'validUntilDate': updatedEstimate.validUntilDate.toIso8601String(),
    'items': updatedEstimate.items.map((item) => item.toJson()).toList(),
    'notes': updatedEstimate.notes,
    'status': updatedEstimate.status,
  };

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final estimate = Estimate.fromJson(responseData['estimate']);
      UserService().updateEstimateDetails(estimateId, estimate);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

Future<bool> updateEstimateStatus(String estimateId, String status) async {
  if (!['pending', 'accepted', 'rejected'].contains(status)) {
    return false;
  }

  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/status/$estimateId',
  );

  try {
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final estimate = Estimate.fromJson(responseData['estimate']);
      UserService().updateEstimateDetails(estimateId, estimate);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

// deleting estimates
Future<bool> deleteEstimateByIndex(int index) async {
  final estimate = UserService().getEstimates[index];
  final estimateId = estimate.id;

  if (estimateId == null || estimateId.isEmpty) {
    return false;
  }

  return await deleteEstimate(estimateId);
}

Future<bool> deleteEstimate(String estimateId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/estimates/delete/$estimateId',
  );

  try {
    final response = await http.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      UserService().removeEstimate(estimateId);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}