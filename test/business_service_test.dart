import 'package:tradesmate_flutter/com/tradesmate/app/service/business_service.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/service/user_service.dart';

void main() async {
  print('🧪 Testing BusinessService...\n');
  
  // Initialize services
  final userService = UserService();
  final businessService = BusinessService(userService: userService);
  
  print('✅ BusinessService initialized successfully');
  print('   Base URL: ${userService.baseUrl}');
  print('   Auth Scheme: ${userService.authScheme}');
  
  // Note: Actual API calls require authentication
  print('\n📝 Service Methods Available:');
  print('   ✓ getBusinesses() - List all businesses');
  print('   ✓ getBusinessDetails(businessId) - Get business details');
  print('   ✓ updateBusiness(businessId, data) - Update business');
  print('   ✓ getSettings(businessId) - Get business settings');
  print('   ✓ updateSettings(businessId, data) - Update settings');
  print('   ✓ getMyRole(businessId) - Get current user\'s role');
  print('   ✓ getMembers(businessId) - Get all team members');
  
  print('\n🔐 Authentication Status:');
  print('   Has token: ${userService.accessToken.isNotEmpty}');
  print('   User ID: ${userService.userId.isEmpty ? "Not logged in" : userService.userId}');
  
  print('\n💡 To test with real API:');
  print('   1. Log in to the app');
  print('   2. Run: await businessService.getBusinesses()');
  print('   3. The service will automatically add auth token from UserService');
  
  print('\n🎉 BusinessService is ready for use!');
}
