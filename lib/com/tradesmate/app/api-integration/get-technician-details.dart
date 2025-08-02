import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';

import '../models/technician.dart';
import '../service/user_service.dart';

class TechnicianService {
  static Future<List<Technician>> getAllTechnicians(String agentId) async {
    final url = Uri.parse(
      '${UserService().baseUrl}api/technicians/all?agent_id=$agentId',
    );

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> parsedJson = jsonDecode(response.body);
        if (parsedJson.containsKey('Technicians') &&
            parsedJson['Technicians'] != null) {
          if (parsedJson['Technicians'] is List) {
            List<Technician> technicians =
                (parsedJson['Technicians'] as List)
                    .map(
                      (technicianJson) => Technician.fromJson(technicianJson),
                    )
                    .toList();
            UserService().setAllTechnicians(technicians);
            return technicians;
          }
        }
        // Also check with lowercase 't' as a fallback
        else if (parsedJson.containsKey('technicians') &&
            parsedJson['technicians'] != null) {
          if (parsedJson['technicians'] is List) {
            List<Technician> technicians =
                (parsedJson['technicians'] as List)
                    .map(
                      (technicianJson) => Technician.fromJson(technicianJson),
                    )
                    .toList();
            UserService().setAllTechnicians(technicians);
            return technicians;
          }
        }
        ;
        return []; // Return empty list instead of null
      } else {
        print('Error response: ${response.statusCode} - ${response.body}');
        // Log non-200 status codes to Sentry
        await Sentry.captureMessage(
          'getAllTechnicians API returned non-200 status code: ${response.statusCode}',
          level: SentryLevel.warning,
        );
        return []; // Return empty list
      }
    } catch (e, stackTrace) {
      print('Error fetching technicians: $e');
      // Capture exception with context to Sentry
      await Sentry.captureException(
        e,
        stackTrace: stackTrace,
        withScope: (scope) {
          scope.setTag('function', 'getAllTechnicians');
          scope.setTag('agent_id', agentId);
          scope.setTag('url', url.toString());
          scope.setExtra('request_details', {
            'agent_id': agentId,
            'url': url.toString(),
          });
        },
      );
      return []; // Return empty list
    }
  }

  static Future<bool> addTechnician(Technician technician) async {
    final url = Uri.parse('${UserService().baseUrl}api/technicians/add');

    // Make sure to use the agent_id from the UserService
    final technicianData = {...technician.toJson()};

    print('Adding technician: ${jsonEncode(technicianData)}');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(technicianData),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        final newTechnician = Technician.fromJson(responseData['technician']);
        UserService().addTechnician(newTechnician);
        return true;
      } else {
        // Log non-201 status codes to Sentry
        await Sentry.captureMessage(
          'addTechnician API returned non-201 status code: ${response.statusCode}',
          level: SentryLevel.warning,
        );
        return false;
      }
    } catch (e, stackTrace) {
      print('Error adding technician: $e');
      // Capture exception with context to Sentry
      await Sentry.captureException(
        e,
        stackTrace: stackTrace,
        withScope: (scope) {
          scope.setTag('function', 'addTechnician');
          scope.setTag('technician_id', technician.id ?? 'unknown');
          scope.setTag('url', url.toString());
          scope.setExtra('request_details', {
            'technician_id': technician.id,
            'technician_name': technician.name,
            'technician_data': technicianData,
            'url': url.toString(),
          });
        },
      );
      return false;
    }
  }

  // Update technician by id
  static Future<bool> updateTechnician(
    String? technicianId, {
    required String name,
    required String contact,
    required String specialization,
    required String email,
    required String address,
    required int experience,
    required double hourlyRate,
  }) async {
    if (technicianId == null || technicianId.isEmpty) {
      await Sentry.captureMessage(
        'updateTechnician called with null or empty technicianId',
        level: SentryLevel.warning,
      );
      return false;
    }

    final url = Uri.parse(
      '${UserService().baseUrl}api/technicians/update/$technicianId',
    );

    final updateData = {
      'name': name,
      'contact': contact,
      'specialization': specialization,
      'email': email,
      'address': address,
      'experience': experience,
      'hourlyRate': hourlyRate,
    };

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updateData),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        final updatedTechnician = Technician.fromJson(
          responseData['Technician'],
        );
        UserService().updateTechniciansDetails(technicianId, updatedTechnician);
        return true;
      } else {
        // Log non-200 status codes to Sentry
        await Sentry.captureMessage(
          'updateTechnician API returned non-200 status code: ${response.statusCode}',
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
          scope.setTag('function', 'updateTechnician');
          scope.setTag('technician_id', technicianId);
          scope.setTag('url', url.toString());
          scope.setExtra('request_details', {
            'technician_id': technicianId,
            'update_data': updateData,
            'url': url.toString(),
          });
        },
      );
      return false;
    }
  }

  // Delete technician by index
  static Future<bool> deleteTechnicianByIndex(int index) async {
    final technician = UserService().getTechnicians[index];
    final technicianId = technician.id;

    if (technicianId == null || technicianId.isEmpty) {
      await Sentry.captureMessage(
        'deleteTechnicianByIndex called with technician having null or empty ID at index $index',
        level: SentryLevel.warning,
      );
      return false;
    }

    return await deleteTechnician(technicianId);
  }

  // Delete technician by id
  static Future<bool> deleteTechnician(String technicianId) async {
    final url = Uri.parse(
      '${UserService().baseUrl}api/technicians/delete/$technicianId',
    );

    try {
      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        UserService().removeTechnician(technicianId);
        return true;
      } else {
        // Log non-200 status codes to Sentry
        await Sentry.captureMessage(
          'deleteTechnician API returned non-200 status code: ${response.statusCode}',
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
          scope.setTag('function', 'deleteTechnician');
          scope.setTag('technician_id', technicianId);
          scope.setTag('url', url.toString());
          scope.setExtra('request_details', {
            'technician_id': technicianId,
            'url': url.toString(),
          });
        },
      );
      return false;
    }
  }
}
