import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/customer.dart';
import '../service/user_service.dart';

Future<List<Customer>> getAllCustomers(String agentId) async {
  // Use businessId from UserService for the new Django endpoint
  final businessId = UserService().businessId;
  
  if (businessId.isEmpty) {
    print('Warning: Business ID is empty. Cannot fetch customers from new API.');
    // Optionally fallback or return empty
    return List.empty();
  }

  final url = Uri.parse(
    '${UserService().baseUrl}api/crm/$businessId/customers/',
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

    print('=== GET ALL CUSTOMERS DEBUG ===');
    print('URL: $url');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('==============================');

    // AUTOMATIC TOKEN REFRESH on 401
    if (response.statusCode == 401) {
      print('🔄 Token expired! Attempting automatic refresh...');
      
      final refreshed = await UserService().refreshAuthToken();
      
      if (refreshed) {
        print('✅ Token refreshed successfully! Retrying request...');
        
        // Retry the request with new token
        final newToken = UserService().accessToken;
        final retryResponse = await http.get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': '${UserService().authScheme} $newToken',
          },
        );
        
        print('🔁 Retry Status Code: ${retryResponse.statusCode}');
        
        if (retryResponse.statusCode == 200) {
          final dynamic decodedResponse = jsonDecode(retryResponse.body);
          List<dynamic> customersJson = [];

          if (decodedResponse is List) {
            customersJson = decodedResponse;
          } else if (decodedResponse is Map) {
            customersJson = decodedResponse['results'] ?? decodedResponse['customers'] ?? [];
          }

          List<Customer> customers = customersJson
              .map((customerJson) => Customer.fromJson(customerJson))
              .toList();
          
          UserService().setAllCustomers(customers);
          return customers;
        } else {
          print('❌ Retry failed: ${retryResponse.statusCode}');
          return List.empty();
        }
      } else {
        print('❌ Token refresh failed! User must log in again.');
        // TODO: Navigate to login screen
        return List.empty();
      }
    }

    if (response.statusCode == 200) {
      final dynamic decodedResponse = jsonDecode(response.body);
      List<dynamic> customersJson = [];

      if (decodedResponse is List) {
        customersJson = decodedResponse;
      } else if (decodedResponse is Map) {
        // Handle standard DRF pagination or custom wrappers
        customersJson = decodedResponse['results'] ?? decodedResponse['customers'] ?? [];
      }

      List<Customer> customers = customersJson
          .map((customerJson) => Customer.fromJson(customerJson))
          .toList();
      
      UserService().setAllCustomers(customers);
      return customers;
    } else {
      print('Failed to fetch customers: ${response.statusCode}');
      return List.empty();
    }
  } catch (e) {
    print('Error fetching customers: $e');
    return List.empty();
  }
}

Future<Map<String, dynamic>?> addCustomer(Customer customer) async {
  // Get business ID from UserService
  final businessId = UserService().businessId;
  
  if (businessId.isEmpty) {
    print('Error: Business ID not found. Please fetch businesses first.');
    return null;
  }
  
  final url = Uri.parse(
    '${UserService().baseUrl}api/crm/$businessId/customers/create/',
  );
  
  try {
    // Prepare request body according to Django API
    final requestBody = {
      'first_name': customer.name.split(' ').first,
      'last_name': customer.name.split(' ').length > 1 
          ? customer.name.split(' ').sublist(1).join(' ') 
          : '',
      'email': customer.email,
      'phone': customer.phone,
      'address': customer.address,
      'notes': customer.notes ?? '',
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

    print('=== ADD CUSTOMER DEBUG ===');
    print('Business ID: $businessId');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('========================');

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print('Failed to add customer: ${response.statusCode} - ${response.body}');
      return null;
    }
  } catch (e) {
    print('Error adding customer: $e');
    return null;
  }
}

// update customer by id
Future<bool> updateCustomer(String? customerId, {
  required String name,
  required String email,
  required String phone,
  required String address,
  required String notes,
}) async {
  if (customerId == null || customerId.isEmpty) {
    return false;
  }

  final businessId = UserService().businessId;
  final url = Uri.parse(
    '${UserService().baseUrl}api/crm/$businessId/customers/$customerId/update/',
  );

  final updateData = {
    'first_name': name.split(' ').first,
    'last_name': name.split(' ').length > 1 
        ? name.split(' ').sublist(1).join(' ') 
        : '',
    'email': email,
    'phone': phone,
    'address': address,
    'notes' : notes,
  };

  final token = UserService().accessToken;
  final scheme = UserService().authScheme;

  try {
    final response = await http.patch(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$scheme $token',
      },
      body: jsonEncode(updateData),
    );

    if (response.statusCode == 200) {
      // update the customer in user_service
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final updatedCustomer = Customer.fromJson(responseData);
      UserService().updateCustomerDetails(customerId, updatedCustomer);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}


//delete customer
Future<bool> deleteCustomerByIndex(int index) async {
  final customer = UserService().getCustomers[index];
  final customerId = customer.id;

  if (customerId == null || customerId.isEmpty) {
    return false;
  }

  return await deleteCustomer(customerId);
}

// helper method that does the actual API call to delete a Customer
Future<bool> deleteCustomer(String customerId) async {
  final businessId = UserService().businessId;
  final url = Uri.parse(
    '${UserService().baseUrl}api/crm/$businessId/customers/$customerId/delete/',
  );

  final token = UserService().accessToken;
  final scheme = UserService().authScheme;

  try {
    final response = await http.delete(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$scheme $token',
      },
    );

    if (response.statusCode == 204 || response.statusCode == 200) {
      UserService().removeCustomer(customerId);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}
