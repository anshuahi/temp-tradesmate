import 'package:dio/dio.dart';
import '../models/business.dart';
import '../models/business_settings.dart';
import '../models/business_member.dart';
import 'user_service.dart';

/// Service for managing business-related API calls
class BusinessService {
  late final Dio _dio;
  final UserService _userService;
  final String _baseUrl;

  BusinessService({
    UserService? userService,
    String? baseUrl,
  })  : _userService = userService ?? UserService(),
        _baseUrl = baseUrl ?? UserService().baseUrl {
    _initializeDio();
  }

  /// Initialize Dio with interceptors
  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add auth token interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add auth token to every request
          final token = _userService.accessToken;
          final scheme = _userService.authScheme;
          
          if (token.isNotEmpty) {
            options.headers['Authorization'] = '$scheme $token';
          }
          
          print('🌐 ${options.method} ${options.path}');
          if (options.data != null) {
            print('📤 Request body: ${options.data}');
          }
          
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ ${response.statusCode} ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ Error ${error.response?.statusCode} ${error.requestOptions.path}');
          print('   Message: ${error.message}');
          if (error.response?.data != null) {
            print('   Response: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Get list of all businesses for the current user
  /// GET /api/businesses/
  Future<List<Business>> getBusinesses() async {
    try {
      final response = await _dio.get('api/businesses/');
      
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        
        // Handle both array response and paginated response
        List<dynamic> businessList = [];
        if (data is List) {
          businessList = data;
        } else if (data is Map) {
          businessList = data['results'] ?? data['businesses'] ?? [];
        }
        
        print('📦 Fetched ${businessList.length} businesses');
        return businessList.map((json) => Business.fromJson(json)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Get details of a specific business
  /// GET /api/businesses/{id}/
  Future<Business> getBusinessDetails(String businessId) async {
    try {
      final response = await _dio.get('api/businesses/$businessId/');
      
      if (response.statusCode == 200) {
        return Business.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Update business information
  /// PATCH /api/businesses/{id}/update/
  /// Only sends the fields provided in the data map
  Future<Business> updateBusiness(
    String businessId,
    Map<String, dynamic> data,
  ) async {
    try {
      // Remove null values and empty strings
      final cleanData = Map<String, dynamic>.from(data)
        ..removeWhere((key, value) => value == null || value == '');
      
      print('📝 Updating business with data: $cleanData');
      
      final response = await _dio.patch(
        'api/businesses/$businessId/update/',
        data: cleanData,
      );
      
      if (response.statusCode == 200) {
        print('✅ Business updated successfully');
        return Business.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Get business settings
  /// GET /api/businesses/{id}/settings/
  Future<BusinessSettings> getSettings(String businessId) async {
    try {
      final response = await _dio.get('api/businesses/$businessId/settings/');
      
      if (response.statusCode == 200) {
        print('⚙️ API GET SETTINGS: ${response.data}');
        if (response.data == null || (response.data is Map && (response.data as Map).isEmpty)) {
          print('⚠️ API returned empty settings data');
        }
        final settings = BusinessSettings.fromJson(response.data);
        print('✅ Parsed settings: $settings');
        return settings;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Update business settings
  /// PATCH /api/businesses/{id}/settings/update/
  Future<BusinessSettings> updateSettings(
    String businessId,
    Map<String, dynamic> data,
  ) async {
    try {
      // Remove null values
      final cleanData = Map<String, dynamic>.from(data)
        ..removeWhere((key, value) => value == null);
      
      print('📝 Updating settings with data: $cleanData');
      
      final response = await _dio.patch(
        'api/businesses/$businessId/settings/update/',
        data: cleanData,
      );
      
      if (response.statusCode == 200) {
        print('✅ Settings updated successfully');
        return BusinessSettings.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Get current user's role in a business
  /// GET /api/businesses/{id}/members/
  /// Finds the current user in the members list and returns their role
  Future<String> getMyRole(String businessId) async {
    try {
      final members = await getMembers(businessId);
      final currentUserId = _userService.userId;
      
      if (currentUserId.isEmpty) {
        throw Exception('User ID not found. Please ensure user is logged in.');
      }
      
      // Find current user in members list
      final myMembership = members.firstWhere(
        (member) => member.userId == currentUserId,
        orElse: () => throw Exception('Current user not found in business members'),
      );
      
      print('👤 Current user role: ${myMembership.roleLabel}');
      return myMembership.role;
      
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Get all members of a business
  /// GET /api/businesses/{id}/members/
  Future<List<BusinessMember>> getMembers(String businessId) async {
    try {
      final response = await _dio.get('api/businesses/$businessId/members/');
      
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        
        // Handle both array response and paginated response
        List<dynamic> membersList = [];
        if (data is List) {
          membersList = data;
        } else if (data is Map) {
          membersList = data['results'] ?? data['members'] ?? [];
        }
        
        print('👥 Fetched ${membersList.length} members');
        return membersList.map((json) => BusinessMember.fromJson(json)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Get current user ID
  String? get currentUserId => _userService.userId;

  /// Invite a member to the business
  /// POST /api/businesses/{id}/members/invite/
  Future<void> inviteMember(String businessId, String email, String role) async {
    try {
      final response = await _dio.post(
        'api/businesses/$businessId/members/invite/',
        data: {
          'email': email,
          'role': role,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Member invitation sent');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Update a member's role
  /// PATCH /api/businesses/{id}/members/{memberId}/
  Future<void> updateMemberRole(
    String businessId,
    String memberId,
    String newRole,
  ) async {
    try {
      final response = await _dio.patch(
        'api/businesses/$businessId/members/$memberId/',
        data: {'role': newRole},
      );
      
      if (response.statusCode == 200) {
        print('✅ Member role updated');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Remove a member from the business
  /// DELETE /api/businesses/{id}/members/{memberId}/
  Future<void> removeMember(String businessId, String memberId) async {
    try {
      final response = await _dio.delete(
        'api/businesses/$businessId/members/$memberId/',
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Member removed');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Unexpected status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  /// Handle Dio errors and provide user-friendly messages
  void _handleError(DioException error) {
    String message = 'An error occurred';
    
    if (error.response != null) {
      switch (error.response!.statusCode) {
        case 400:
          message = 'Invalid request. Please check your input.';
          break;
        case 401:
          message = 'Authentication required. Please log in again.';
          break;
        case 403:
          message = 'You do not have permission to perform this action.';
          break;
        case 404:
          message = 'Business not found.';
          break;
        case 500:
          message = 'Server error. Please try again later.';
          break;
        default:
          message = 'Error ${error.response!.statusCode}: ${error.response!.statusMessage}';
      }
      
      // Add detailed error info if available
      if (error.response!.data is Map) {
        final data = error.response!.data as Map<String, dynamic>;
        if (data.containsKey('error')) {
          message += '\n${data['error']}';
        } else if (data.containsKey('detail')) {
          message += '\n${data['detail']}';
        }
      }
    } else if (error.type == DioExceptionType.connectionTimeout ||
               error.type == DioExceptionType.receiveTimeout) {
      message = 'Connection timeout. Please check your internet connection.';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'Connection error. Please check your internet connection.';
    }
    
    print('💥 BusinessService Error: $message');
  }
}
