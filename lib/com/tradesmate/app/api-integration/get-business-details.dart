import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/business.dart';
import '../service/user_service.dart';

/// Fetches all businesses for the logged-in user
Future<List<Business>> getAllBusinesses() async {
  final url = Uri.parse('${UserService().baseUrl}api/businesses/');
  
  try {
    final token = UserService().accessToken;
    final scheme = UserService().authScheme;
    print('=== BUSINESS FETCH DEBUG ===');
    print('URL: $url');
    print('Token present: ${token.isNotEmpty}, Scheme: $scheme');
    if (token.isNotEmpty) {
      print('Token prefix: ${token.length > 10 ? token.substring(0, 10) : token}...');
    }
    
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$scheme $token',
      },
    );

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
          print('=== BUSINESS API DEBUG ===');
          print('Status: ${retryResponse.statusCode}');
          print('Response Body: ${retryResponse.body}');
          
          final dynamic decoded = jsonDecode(retryResponse.body);
          List<dynamic> data = [];
          
          if (decoded is List) {
            data = decoded;
          } else if (decoded is Map) {
            data = decoded['results'] ?? decoded['businesses'] ?? [];
          }
          
          print('Total businesses found: ${data.length}');
          
          List<Business> businesses = data
              .map((businessJson) => Business.fromJson(businessJson))
              .toList();
          
          if (businesses.isNotEmpty) {
            print('Using Business ID: ${businesses.first.id}');
            UserService().setBusinessId(businesses.first.id);
          }
          print('==========================');
          
          return businesses;
        } else {
          print('❌ Retry failed: ${retryResponse.statusCode}');
          return [];
        }
      } else {
        print('❌ Token refresh failed! User must log in again.');
        return [];
      }
    }

    if (response.statusCode == 200) {
      print('=== BUSINESS API DEBUG ===');
      print('Status: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      final dynamic decoded = jsonDecode(response.body);
      List<dynamic> data = [];
      
      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map) {
        data = decoded['results'] ?? decoded['businesses'] ?? [];
      }
      
      print('Total businesses found: ${data.length}');
      
      List<Business> businesses = data
          .map((businessJson) => Business.fromJson(businessJson))
          .toList();
      
      // Store the first business ID in UserService if available
      if (businesses.isNotEmpty) {
        print('Using Business ID: ${businesses.first.id}');
        UserService().setBusinessId(businesses.first.id);
      }
      print('==========================');
      
      return businesses;
    } else {
      print('Failed to fetch businesses: ${response.statusCode}');
      return [];
    }
  } catch (e) {
    print('Error fetching businesses: $e');
    return [];
  }
}

/// Fetches a specific business by ID
Future<Business?> getBusinessById(String businessId) async {
  final url = Uri.parse('${UserService().baseUrl}api/businesses/$businessId/');
  
  try {
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${UserService().accessToken}',
      },
    );

    if (response.statusCode == 200) {
      return Business.fromJson(jsonDecode(response.body));
    } else {
      print('Failed to fetch business: ${response.statusCode}');
      return null;
    }
  } catch (e) {
    print('Error fetching business: $e');
    return null;
  }
}
