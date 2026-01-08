import 'package:tradesmate_flutter/com/tradesmate/app/service/local_storage_service.dart';

void main() async {
  print('🧪 Testing LocalStorageService - Business Context...\n');
  
  final storage = LocalStorageService();
  
  // Test 1: Set and Get Active Business ID
  print('✅ Test 1: Set and Get Active Business ID');
  await storage.setActiveBusinessId('3ab2036d-9293-4373-9409-95499351061c');
  final businessId = await storage.getActiveBusinessId();
  print('   Stored ID: $businessId');
  assert(businessId == '3ab2036d-9293-4373-9409-95499351061c', 'Business ID mismatch!');
  print('   ✓ Business ID stored and retrieved correctly\n');
  
  // Test 2: Set and Get Current Business Role
  print('✅ Test 2: Set and Get Current Business Role');
  await storage.setCurrentBusinessRole('admin');
  final role = await storage.getCurrentBusinessRole();
  print('   Stored Role: $role');
  assert(role == 'admin', 'Role mismatch!');
  print('   ✓ Role stored and retrieved correctly\n');
  
  // Test 3: Check hasActiveBusinessId()
  print('✅ Test 3: Check hasActiveBusinessId()');
  final hasBusiness = await storage.hasActiveBusinessId();
  print('   Has active business: $hasBusiness');
  assert(hasBusiness == true, 'Should have active business!');
  print('   ✓ hasActiveBusinessId() works correctly\n');
  
  // Test 4: Get Business Context (both at once)
  print('✅ Test 4: Get Business Context');
  final context = await storage.getBusinessContext();
  print('   Business ID: ${context['businessId']}');
  print('   Role: ${context['role']}');
  assert(context['businessId'] != null, 'Business ID should not be null!');
  assert(context['role'] != null, 'Role should not be null!');
  print('   ✓ getBusinessContext() works correctly\n');
  
  // Test 5: Clear Business Context
  print('✅ Test 5: Clear Business Context');
  await storage.clearBusinessContext();
  final clearedId = await storage.getActiveBusinessId();
  final clearedRole = await storage.getCurrentBusinessRole();
  print('   Business ID after clear: $clearedId');
  print('   Role after clear: $clearedRole');
  assert(clearedId == null, 'Business ID should be null after clear!');
  assert(clearedRole == null, 'Role should be null after clear!');
  print('   ✓ clearBusinessContext() works correctly\n');
  
  // Test 6: Verify hasActiveBusinessId() after clear
  print('✅ Test 6: Verify hasActiveBusinessId() after clear');
  final hasBusinessAfterClear = await storage.hasActiveBusinessId();
  print('   Has active business after clear: $hasBusinessAfterClear');
  assert(hasBusinessAfterClear == false, 'Should not have active business after clear!');
  print('   ✓ hasActiveBusinessId() returns false after clear\n');
  
  // Test 7: Set again for app restart test
  print('✅ Test 7: Set data for persistence test');
  await storage.setActiveBusinessId('test-business-123');
  await storage.setCurrentBusinessRole('owner');
  print('   ✓ Data set for app restart test');
  print('   ℹ️  Now close and reopen the app to verify persistence!\n');
  
  print('🎉 All tests passed!');
  print('\n📝 Day 3 Complete Checklist:');
  print('   ✅ setActiveBusinessId() - Working');
  print('   ✅ getActiveBusinessId() - Working');
  print('   ✅ setCurrentBusinessRole() - Working');
  print('   ✅ getCurrentBusinessRole() - Working');
  print('   ✅ hasActiveBusinessId() - Working');
  print('   ✅ clearBusinessContext() - Working');
  print('   ✅ getBusinessContext() - Working (bonus!)');
  print('\n⏭️  Next: Test app restart persistence');
}
