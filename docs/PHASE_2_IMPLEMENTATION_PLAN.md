# Phase 2 Implementation Plan - Business Module
**Start Date:** January 2, 2026  
**Project:** TradesMate Flutter Application  
**Estimated Duration:** 9-13 business days

---

## Overview

This plan breaks down Phase 2 implementation into manageable, testable increments. Each day builds on the previous work, with clear success criteria.

---

## Week 1: Foundation & Services

### Day 1: Dependencies & Models (4 hours)
**Goal:** Set up JSON serialization and create complete data models

#### Morning (2 hours):
1. **Update pubspec.yaml** - Add dependencies:
   ```bash
   # Add to dependencies:
   dio: ^5.4.0
   
   # Add to dev_dependencies:
   build_runner: ^2.4.0
   json_serializable: ^6.7.0
   
   flutter pub get
   ```

2. **Create BusinessSettings model** - `lib/com/tradesmate/app/models/business_settings.dart`:
   ```dart
   import 'package:json_annotation/json_annotation.dart';
   
   part 'business_settings.g.dart';
   
   @JsonSerializable()
   class BusinessSettings {
     @JsonKey(name: 'id')
     final String id;
     
     @JsonKey(name: 'business_id')
     final String businessId;
     
     // Tax Configuration
     @JsonKey(name: 'tax_rate')
     final double taxRate;
     
     @JsonKey(name: 'tax_label')
     final String taxLabel;
     
     // Numbering Configuration
     @JsonKey(name: 'job_number_prefix')
     final String jobNumberPrefix;
     
     @JsonKey(name: 'next_job_number')
     final int nextJobNumber;
     
     @JsonKey(name: 'invoice_number_prefix')
     final String invoiceNumberPrefix;
     
     @JsonKey(name: 'next_invoice_number')
     final int nextInvoiceNumber;
     
     // Payment Terms (in days: 0, 15, 30, 45, 60)
     @JsonKey(name: 'default_payment_terms')
     final int defaultPaymentTerms;
     
     // Getters
     String get paymentTermsLabel => 'Net $defaultPaymentTerms days';
     String get nextJobNumberDisplay => '$jobNumberPrefix$nextJobNumber';
     String get nextInvoiceNumberDisplay => '$invoiceNumberPrefix$nextInvoiceNumber';
     
     factory BusinessSettings.fromJson(Map<String, dynamic> json) => 
         _$BusinessSettingsFromJson(json);
     
     Map<String, dynamic> toJson() => _$BusinessSettingsToJson(this);
     
     BusinessSettings copyWith({...});
   }
   ```

#### Afternoon (2 hours):
3. **Update Business model** - Add missing features to existing model:
   - Add @JsonSerializable annotation
   - Add fullAddress getter
   - Add tradeTypeLabel getter
   - Add copyWith method

4. **Run build_runner**:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Verify**:
   - Both .g.dart files generated
   - No compilation errors
   - Test JSON parsing with sample data

#### Success Criteria:
- ✅ Dependencies installed
- ✅ BusinessSettings model created
- ✅ Business model updated
- ✅ .g.dart files generated
- ✅ All models compile without errors
- ✅ Can parse sample JSON from API docs

---

### Day 2: Business Service Layer (4-5 hours)
**Goal:** Create complete API service with error handling

#### Morning (2-3 hours):
1. **Create BusinessService** - `lib/com/tradesmate/app/service/business_service.dart`:
   ```dart
   import 'package:dio/dio.dart';
   
   class BusinessService {
     final Dio _dio;
     final String _baseUrl;
     
     BusinessService(this._dio, this._baseUrl);
     
     Future<List<Business>> getBusinesses() async {...}
     Future<Business> getBusinessDetails(String businessId) async {...}
     Future<Business> updateBusiness(String businessId, Map<String, dynamic> data) async {...}
     Future<BusinessSettings> getSettings(String businessId) async {...}
     Future<BusinessSettings> updateSettings(String businessId, Map<String, dynamic> data) async {...}
     Future<String> getMyRole(String businessId) async {...}
     
     void _handleError(DioException e) {...}
   }
   ```

2. **Set up Dio with interceptors**:
   - Auth token interceptor
   - Logging interceptor
   - Error interceptor

#### Afternoon (2 hours):
3. **Implement each method** with proper error handling
4. **Test with Postman/API client**:
   - Test each endpoint manually
   - Verify 403, 404 responses handled
   - Check auth token automatically added

#### Success Criteria:
- ✅ BusinessService class created
- ✅ All 6 methods implemented
- ✅ Dio configured with interceptors
- ✅ Methods return proper model objects
- ✅ Error handling tested with various HTTP codes
- ✅ Can manually call each endpoint successfully

---

### Day 3: Storage Service Updates (2-3 hours)
**Goal:** Add business context to persistent storage

#### Tasks:
1. **Update LocalStorageService** or create separate StorageService:
   ```dart
   // Add these methods to existing service
   Future<void> setActiveBusinessId(String businessId) async {...}
   Future<String?> getActiveBusinessId() async {...}
   Future<void> setCurrentBusinessRole(String role) async {...}
   Future<String?> getCurrentBusinessRole() async {...}
   Future<void> clearBusinessContext() async {...}
   Future<bool> hasActiveBusinessId() async {...}
   ```

2. **Add storage keys**:
   ```dart
   static const String _activeBusinessIdKey = 'active_business_id';
   static const String _currentBusinessRoleKey = 'current_business_role';
   ```

#### Testing:
1. Store business_id and verify retrieval
2. Store role and verify retrieval
3. Clear context and verify both removed
4. Fully close app, reopen, verify persistence

#### Success Criteria:
- ✅ All 6 methods implemented
- ✅ Data persists in SharedPreferences
- ✅ clearBusinessContext() removes both values
- ✅ Data survives app restart

---

### Days 4-5: Business Provider (6-8 hours)
**Goal:** Implement complete state management

#### Day 4 Morning (2-3 hours):
1. **Create BusinessProvider** - `lib/com/tradesmate/app/provider/business_provider.dart`:
   ```dart
   import 'package:flutter/foundation.dart';
   
   class BusinessProvider extends ChangeNotifier {
     final BusinessService _businessService;
     final StorageService _storageService;
     
     // State
     List<Business> _businesses = [];
     Business? _activeBusiness;
     BusinessSettings? _activeSettings;
     String? _currentRole;
     bool _isLoading = false;
     String? _error;
     
     // Getters
     List<Business> get businesses => _businesses;
     Business? get activeBusiness => _activeBusiness;
     BusinessSettings? get activeSettings => _activeSettings;
     String? get currentRole => _currentRole;
     bool get isLoading => _isLoading;
     String? get error => _error;
     
     // Permission getters
     bool get isAdmin => ['admin', 'owner'].contains(_currentRole);
     bool get canEditBusiness => ['admin', 'owner'].contains(_currentRole);
     bool get canEditSettings => ['admin', 'owner'].contains(_currentRole);
     bool get canViewSettings => _currentRole != null;
     bool get isOwner => _currentRole == 'owner';
     bool get isViewer => _currentRole == 'viewer';
     
     // Methods
     Future<void> loadBusinesses() async {...}
     Future<void> setActiveBusiness(Business business) async {...}
     Future<void> updateBusiness(Map<String, dynamic> data) async {...}
     Future<void> loadSettings() async {...}
     Future<void> updateSettings(Map<String, dynamic> data) async {...}
     Future<void> clear() async {...}
   }
   ```

#### Day 4 Afternoon + Day 5 (4-5 hours):
2. **Implement all methods** with loading states and error handling
3. **Test each method**:
   - loadBusinesses() fetches and populates list
   - setActiveBusiness() stores ID and loads role
   - Permission getters return correct booleans
   - Error messages display properly
   - notifyListeners() triggers UI updates

#### Success Criteria:
- ✅ BusinessProvider created
- ✅ All state variables defined
- ✅ All methods implemented
- ✅ Permission getters working
- ✅ Error handling complete
- ✅ Loading states implemented
- ✅ UI updates when state changes

---

## Week 2: UI Integration

### Day 6: App Wiring (2-3 hours)
**Goal:** Integrate provider into app

#### Tasks:
1. **Update main.dart**:
   ```dart
   return MultiProvider(
     providers: [
       ChangeNotifierProvider(create: (_) => AuthProvider()),
       ChangeNotifierProvider(create: (_) => BusinessProvider(
         businessService: BusinessService(...),
         storageService: StorageService(),
       )),
       // ... other providers
     ],
     child: MyApp(),
   );
   ```

2. **Update splash_screen.dart**:
   ```dart
   // After auth check
   final businessProvider = context.read<BusinessProvider>();
   await businessProvider.loadBusinesses();
   
   if (businessProvider.businesses.isEmpty) {
     // Show "No businesses" error
   } else if (businessProvider.businesses.length == 1) {
     // Auto-select single business
     await businessProvider.setActiveBusiness(businessProvider.businesses.first);
     // Navigate to home
   } else {
     // Navigate to business selection screen
   }
   ```

#### Success Criteria:
- ✅ BusinessProvider accessible via context
- ✅ Splash screen loads businesses after login
- ✅ App handles single business scenario
- ✅ App handles multiple businesses scenario
- ✅ App handles no businesses scenario
- ✅ No crashes

---

### Day 7: Business Selection Screen (4-5 hours)
**Goal:** Build complete selection UI

#### Structure - `lib/com/tradesmate/app/pages/business_selection_screen.dart`:
```dart
class BusinessSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Select Business')),
      body: Consumer<BusinessProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return _buildLoadingState();
          }
          
          if (provider.error != null) {
            return _buildErrorState(provider.error!, provider);
          }
          
          if (provider.businesses.isEmpty) {
            return _buildEmptyState();
          }
          
          return _buildBusinessList(provider);
        },
      ),
    );
  }
  
  Widget _buildLoadingState() {...}
  Widget _buildErrorState(String error, BusinessProvider provider) {...}
  Widget _buildEmptyState() {...}
  Widget _buildBusinessList(BusinessProvider provider) {...}
  Widget _buildBusinessCard(Business business, bool isActive) {...}
}
```

#### Features:
- Loading spinner
- Error state with retry
- Empty state
- ListView of business cards
- Visual indicator for active business
- Tap to switch handler

#### Success Criteria:
- ✅ Shows loading while fetching
- ✅ All businesses display correctly
- ✅ Active business highlighted
- ✅ Tapping switches active business
- ✅ Screen pops after switch
- ✅ Error state shows retry button

---

### Day 8: Business Profile Screen (4-5 hours)
**Goal:** Display business information with role-based controls

#### Structure - `lib/com/tradesmate/app/pages/business_profile_screen.dart`:
```dart
class BusinessProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, provider, child) {
        final business = provider.activeBusiness;
        final role = provider.currentRole;
        
        return Scaffold(
          appBar: AppBar(
            title: Text('Business Profile'),
            actions: [
              if (provider.canEditBusiness)
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _navigateToEdit(context),
                ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildBusinessAvatar(business),
                _buildBusinessName(business),
                _buildTradeTypeBadge(business),
                _buildRoleBadge(role),
                _buildContactSection(business),
                _buildAddressSection(business),
                if (provider.canViewSettings)
                  _buildSettingsButton(context),
              ],
            ),
          ),
        );
      },
    );
  }
}
```

#### Success Criteria:
- ✅ All business info displays
- ✅ Edit button only for admin+
- ✅ Settings button only for admin+
- ✅ Viewer/member see read-only view
- ✅ Trade type shows label not code
- ✅ Role badge displays correctly

---

### Day 9: Edit Business Screen (5-6 hours)
**Goal:** Allow admins to edit business info

#### Structure - `lib/com/tradesmate/app/pages/edit_business_screen.dart`:
```dart
class EditBusinessScreen extends StatefulWidget {...}

class _EditBusinessScreenState extends State<EditBusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers for each field
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  // ... etc
  
  // Track original values to detect changes
  Map<String, dynamic> _originalValues = {};
  
  void _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Build map of only changed fields
    Map<String, dynamic> changes = {};
    if (_nameController.text != _originalValues['name']) {
      changes['name'] = _nameController.text;
    }
    // ... check other fields
    
    if (changes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No changes made')),
      );
      return;
    }
    
    try {
      await context.read<BusinessProvider>().updateBusiness(changes);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Business updated successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      // Show error
    }
  }
}
```

#### Success Criteria:
- ✅ Form pre-populates with current data
- ✅ All fields editable
- ✅ Validation works (required fields, email format)
- ✅ Only changed fields sent to API
- ✅ Success message shown
- ✅ Changes reflect immediately in profile
- ✅ Viewer/member cannot access

---

### Day 10: Business Settings Screen (6-7 hours)
**Goal:** View and edit business settings

#### Structure - `lib/com/tradesmate/app/pages/business_settings_screen.dart`:
```dart
class BusinessSettingsScreen extends StatefulWidget {...}

class _BusinessSettingsScreenState extends State<BusinessSettingsScreen> {
  bool _isEditMode = false;
  
  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessProvider>(
      builder: (context, provider, child) {
        final canEdit = provider.canEditSettings;
        final settings = provider.activeSettings;
        
        return Scaffold(
          appBar: AppBar(
            title: Text('Business Settings'),
            actions: [
              if (canEdit && !_isEditMode)
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => setState(() => _isEditMode = true),
                ),
              if (_isEditMode) ...[
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: _cancelChanges,
                ),
                IconButton(
                  icon: Icon(Icons.check),
                  onPressed: _saveChanges,
                ),
              ],
            ],
          ),
          body: Form(
            child: ListView(
              children: [
                _buildTaxSection(settings, _isEditMode),
                _buildNumberingSection(settings, _isEditMode),
                _buildPaymentTermsSection(settings, _isEditMode),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildNumberingSection(BusinessSettings settings, bool editMode) {
    return Card(
      child: Column(
        children: [
          // Editable: prefix
          TextField(
            enabled: editMode,
            decoration: InputDecoration(labelText: 'Job Number Prefix'),
          ),
          // READ ONLY: next number
          ListTile(
            title: Text('Next Job Number'),
            subtitle: Text(settings.nextJobNumberDisplay),
            enabled: false, // Always read-only
          ),
        ],
      ),
    );
  }
}
```

#### Success Criteria:
- ✅ All members can view
- ✅ Edit mode only for admin+
- ✅ Tax rate validation (0-100)
- ✅ Payment terms dropdown works
- ✅ Next numbers READ ONLY
- ✅ Cancel discards changes
- ✅ Save updates successfully
- ✅ Success message shown

---

## Week 3: Testing & Polish

### Day 11: Comprehensive Testing (8 hours)
**Goal:** Test all scenarios and fix bugs

#### Morning (4 hours): Business Loading & Switching
1. **Test business loading:**
   - App loads business list after login ✓
   - Single business auto-selects ✓
   - Multi-business shows selection ✓
   - Active business persists after restart ✓

2. **Test business switching:**
   - Can switch between businesses ✓
   - Active business indicated visually ✓
   - Role updates when switching ✓
   - No data leakage between businesses ✓

#### Afternoon (4 hours): Role-Based Access & Error Handling
3. **Test with each role:**
   - Viewer account (read-only everywhere) ✓
   - Member account (no settings access) ✓
   - Admin account (full access except delete) ✓
   - Owner account (full access) ✓

4. **Test error handling:**
   - 403 shows permission denied ✓
   - 404 shows not found ✓
   - Network errors show retry ✓
   - Invalid business_id handled ✓

5. **Polish:**
   - Loading states smooth ✓
   - Error messages user-friendly ✓
   - Transitions smooth ✓
   - No console errors ✓

---

## Phase 2 Final Checklist

Before declaring Phase 2 complete, verify ALL items in the original checklist:

### Business Context
- [ ] Users can view their pre-configured business(es)
- [ ] Users with multiple businesses can switch
- [ ] Active business_id persists
- [ ] Survives app restarts
- [ ] Business context maintained throughout app

### Viewing Business Info
- [ ] All members can view
- [ ] Complete information displayed
- [ ] Trade type shows label
- [ ] Role badge displays

### Editing Business Info
- [ ] Only admin+ can edit
- [ ] Pre-populates correctly
- [ ] Validation works
- [ ] Only changed fields sent
- [ ] Changes reflect immediately
- [ ] Non-admins blocked

### Business Settings
- [ ] All can view
- [ ] Only admin+ can edit
- [ ] Tax rate validation
- [ ] Payment terms works
- [ ] Next numbers read-only
- [ ] Cancel works
- [ ] Save works

### Role-Based UI
- [ ] Viewer: read-only everywhere
- [ ] Member: see info, no settings
- [ ] Admin: see edit + settings
- [ ] Owner: everything
- [ ] UI adapts correctly

### Error Handling
- [ ] 401 -> token refresh
- [ ] 403 -> permission denied
- [ ] 404 -> not found
- [ ] Network -> retry
- [ ] All errors graceful

### State Management
- [ ] List loads after login
- [ ] Active business maintained
- [ ] Role maintained
- [ ] Settings maintained
- [ ] Persists across screens
- [ ] Clears on logout

### Testing Scenarios
- [ ] Viewer account tested
- [ ] Member account tested
- [ ] Admin account tested
- [ ] Owner account tested
- [ ] Single business flow tested
- [ ] Multi-business flow tested
- [ ] App restart tested
- [ ] Business switching tested
- [ ] Permission boundaries tested
- [ ] All validation tested

---

## Tips for Success

1. **Test after each day** - Don't move forward with broken code
2. **Use API documentation** - Reference https://django-backend-wocs.onrender.com/api/docs/
3. **Commit frequently** - Commit after each major feature works
4. **Ask for help** - If stuck for >30 minutes, ask for clarification
5. **Keep UI simple first** - Focus on functionality, polish later
6. **Use print/logging** - Debug thoroughly as you go
7. **Test with real data** - Use actual backend, not mock data

---

## Next Steps After Phase 2

Once Phase 2 is complete and ALL checklist items verified:

1. **Create Phase 2 completion report**
2. **Plan Phase 3** (based on the users API endpoint you mentioned)
3. **Get stakeholder approval** before proceeding

---

**Remember:** Quality over speed. A properly built Phase 2 will make Phase 3 much easier.

*Last Updated: January 2, 2026*
