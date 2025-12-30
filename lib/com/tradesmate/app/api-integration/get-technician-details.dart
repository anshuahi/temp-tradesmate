import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/technician.dart';
import '../service/user_service.dart';

class TechnicianService {
  static Future<List<Technician>> getAllTechnicians(String agentId) async {
<<<<<<< HEAD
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
        if (parsedJson.containsKey('Technicians') && parsedJson['Technicians'] != null) {
          if (parsedJson['Technicians'] is List) {
            List<Technician> technicians = (parsedJson['Technicians'] as List)
                .map((technicianJson) => Technician.fromJson(technicianJson))
                .toList();
            UserService().setAllTechnicians(technicians);
            return technicians;
          }
        }
        // Also check with lowercase 't' as a fallback
        else if (parsedJson.containsKey('technicians') && parsedJson['technicians'] != null) {
          if (parsedJson['technicians'] is List) {
            List<Technician> technicians = (parsedJson['technicians'] as List)
                .map((technicianJson) => Technician.fromJson(technicianJson))
                .toList();
            UserService().setAllTechnicians(technicians);
            return technicians;
          }
        };
        return []; // Return empty list instead of null
      } else {
        print('Error response: ${response.statusCode} - ${response.body}');
        return []; // Return empty list
      }
    } catch (e) {
      print('Error fetching technicians: $e');
      return []; // Return empty list
    }
  }


  static Future<bool> addTechnician(Technician technician) async {
    final url = Uri.parse(
      '${UserService().baseUrl}api/technicians/add/',
    );

    // Make sure to use the agent_id from the UserService
    final technicianData = {
      ...technician.toJson()
    };

    print('Adding technician: ${jsonEncode(technicianData)}');
=======
    final businessId = UserService().businessId;
    
    if (businessId.isEmpty) {
      print('Warning: Business ID is empty. Cannot fetch technicians from new API.');
      return [];
    }

    final url = Uri.parse(
      '${UserService().baseUrl}api/crm/$businessId/technicians/',
    );

    final token = UserService().accessToken;
    final scheme = UserService().authScheme;

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': '$scheme $token',
        },
      );

      print('=== GET ALL TECHNICIANS DEBUG ===');
      print('URL: $url');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('=================================');

      if (response.statusCode == 200) {
        final dynamic decodedResponse = jsonDecode(response.body);
        List<dynamic> techniciansJson = [];

        if (decodedResponse is List) {
          techniciansJson = decodedResponse;
        } else if (decodedResponse is Map) {
          techniciansJson = decodedResponse['results'] ?? decodedResponse['technicians'] ?? decodedResponse['Technicians'] ?? [];
        }

        List<Technician> technicians = techniciansJson
            .map((technicianJson) => Technician.fromJson(technicianJson))
            .toList();
        
        UserService().setAllTechnicians(technicians);
        return technicians;
      } else {
        print('Error response: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error fetching technicians: $e');
      return [];
    }
  }

  static Future<bool> addTechnician(Technician technician) async {
    final businessId = UserService().businessId;
    
    if (businessId.isEmpty) {
      print('Error: Business ID not found. Please fetch businesses first.');
      return false;
    }
    
    final url = Uri.parse(
      '${UserService().baseUrl}api/crm/$businessId/technicians/create/',
    );

    final requestBody = {
      'first_name': technician.name.split(' ').first,
      'last_name': technician.name.split(' ').length > 1 
          ? technician.name.split(' ').sublist(1).join(' ') 
          : '',
      'email': technician.email,
      'phone': technician.contact,
      'specialization': technician.specialization,
      'address': technician.address,
      'experience': technician.experience,
      'hourly_rate': technician.hourlyRate,
    };

    final token = UserService().accessToken;
    final scheme = UserService().authScheme;
>>>>>>> phase1task

    try {
      final response = await http.post(
        url,
<<<<<<< HEAD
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
        return false;
      }
    } catch (e) {
      print('Error adding technician: $e');
=======
        headers: {
          'Content-Type': 'application/json',
          'Authorization': '$scheme $token',
        },
        body: jsonEncode(requestBody),
      );

      print('=== ADD TECHNICIAN DEBUG ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      print('============================');

      if (response.statusCode == 201 || response.statusCode == 200) {
        Map<String, dynamic> responseData = jsonDecode(response.body);
        final newTechnician = Technician.fromJson(responseData);
        UserService().addTechnician(newTechnician);
        return true;
      } else {
        print('Failed to add technician: ${response.statusCode}');
        print('Response Body: ${response.body}');
        return false;
      }
    } catch (e, stack) {
      print('Error adding technician: $e');
      print('Stack trace: $stack');
>>>>>>> phase1task
      return false;
    }
  }

  // Update technician by id
  static Future<bool> updateTechnician(String? technicianId, {
    required String name,
    required String contact,
    required String specialization,
    required String email,
    required String address,
    required int experience,
    required double hourlyRate,
  }) async {
    if (technicianId == null || technicianId.isEmpty) {
      return false;
    }

    final url = Uri.parse(
      '${UserService().baseUrl}api/technicians/update/$technicianId/',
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
        final updatedTechnician = Technician.fromJson(responseData['Technician']);
        UserService().updateTechniciansDetails(technicianId, updatedTechnician);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // Delete technician by index
  static Future<bool> deleteTechnicianByIndex(int index) async {
    final technician = UserService().getTechnicians[index];
    final technicianId = technician.id;

    if (technicianId == null || technicianId.isEmpty) {
      return false;
    }

    return await deleteTechnician(technicianId);
  }

  // Delete technician by id
  static Future<bool> deleteTechnician(String technicianId) async {
    final url = Uri.parse(
      '${UserService().baseUrl}api/technicians/delete/$technicianId/',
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
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}