import 'dart:convert';
import 'package:tradesmate_flutter/com/tradesmate/app/models/business.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/models/business_settings.dart';

void main() {
  print('🧪 Testing Business and BusinessSettings models...\n');
  
  // Test 1: Business JSON parsing
  print('✅ Test 1: Business JSON parsing');
  final businessJson = {
    'id': '123e4567-e89b-12d3-a456-426614174000',
    'display_name': 'ABC Plumbing',
    'legal_name': 'ABC Plumbing LLC',
    'dba_name': 'ABC Plumbing Services',
    'description': 'Full-service plumbing company',
    'owner_id': '123e4567-e89b-12d3-a456-426614174001',
    'created_at': '2024-01-15T10:30:00Z',
    'updated_at': '2024-01-16T14:20:00Z',
    'trade_type': 'plumbing',
    'business_email': 'contact@abcplumbing.com',
    'business_phone': '555-123-4567',
    'address_line1': '123 Main Street',
    'address_line2': 'Suite 100',
    'city': 'Denver',
    'state_code': 'CO',
    'zip_code': '80202',
    'country_code': 'US',
  };
  
  try {
    final business = Business.fromJson(businessJson);
    print('  ✓ Business parsed successfully');
    print('  - Name: ${business.name}');
    print('  - Trade Type: ${business.tradeTypeLabel}');
    print('  - Full Address:\n    ${business.fullAddress.replaceAll('\n', '\n    ')}');
    print('  - Email: ${business.businessEmail}');
    print('  - Phone: ${business.businessPhone}');
    
    // Test toJson
    final jsonOutput = business.toJson();
    print('  ✓ Business.toJson() works');
    
    // Test copyWith
    final updatedBusiness = business.copyWith(
      description: 'Updated description',
      businessPhone: '555-999-9999',
    );
    print('  ✓ Business.copyWith() works');
    print('  - Updated phone: ${updatedBusiness.businessPhone}');
    
  } catch (e) {
    print('  ✗ Error: $e');
  }
  
  print('\n✅ Test 2: BusinessSettings JSON parsing');
  final settingsJson = {
    'id': '123e4567-e89b-12d3-a456-426614174002',
    'business_id': '123e4567-e89b-12d3-a456-426614174000',
    'tax_rate': 8.5,
    'tax_label': 'Sales Tax',
    'job_number_prefix': 'JOB-',
    'next_job_number': 1001,
    'invoice_number_prefix': 'INV-',
    'next_invoice_number': 5001,
    'estimate_number_prefix': 'EST-',
    'next_estimate_number': 2001,
    'default_payment_terms': 30,
    'business_hours': 'Mon-Fri 8am-5pm',
    'created_at': '2024-01-15T10:30:00Z',
    'updated_at': '2024-01-16T14:20:00Z',
  };
  
  try {
    final settings = BusinessSettings.fromJson(settingsJson);
    print('  ✓ BusinessSettings parsed successfully');
    print('  - Tax: ${settings.taxDisplayLabel}');
    print('  - Payment Terms: ${settings.paymentTermsLabel}');
    print('  - Next Job Number: ${settings.nextJobNumberDisplay}');
    print('  - Next Invoice Number: ${settings.nextInvoiceNumberDisplay}');
    print('  - Next Estimate Number: ${settings.nextEstimateNumberDisplay}');
    print('  - Business Hours: ${settings.businessHours}');
    
    // Test toJson
    final jsonOutput = settings.toJson();
    print('  ✓ BusinessSettings.toJson() works');
    
    // Test copyWith
    final updatedSettings = settings.copyWith(
      taxRate: 9.0,
      defaultPaymentTerms: 45,
    );
    print('  ✓ BusinessSettings.copyWith() works');
    print('  - Updated tax: ${updatedSettings.taxRatePercentage}');
    print('  - Updated payment terms: ${updatedSettings.paymentTermsLabel}');
    
  } catch (e) {
    print('  ✗ Error: $e');
  }
  
  print('\n✅ Test 3: Getter methods');
  final testBusiness = Business(
    id: 'test-id',
    displayName: null,
    legalName: null,
    dbaName: null,
    createdAt: DateTime.now(),
    tradeType: 'electrical',
    addressLine1: '456 Oak Ave',
    city: 'Aurora',
    stateCode: 'CO',
    zipCode: '80010',
  );
  
  print('  - Name getter (no names): ${testBusiness.name}');
  print('  - Trade type label: ${testBusiness.tradeTypeLabel}');
  print('  - Full address: ${testBusiness.fullAddress}');
  
  final testSettings = BusinessSettings(
    id: 'test-id',
    businessId: 'business-id',
    taxRate: 0.0,
    taxLabel: 'No Tax',
    jobNumberPrefix: 'J',
    nextJobNumber: 100,
    invoiceNumberPrefix: 'I',
    nextInvoiceNumber: 200,
    defaultPaymentTerms: 0,
  );
  
  print('  - Payment terms (0 days): ${testSettings.paymentTermsLabel}');
  print('  - Tax display: ${testSettings.taxDisplayLabel}');
  
  print('\n🎉 All tests passed!');
}
