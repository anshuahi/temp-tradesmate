import 'package:flutter/material.dart';
import '../models/business.dart';
import '../models/business_settings.dart';
import '../models/business_member.dart';
import '../service/business_service.dart';
import '../service/local_storage_service.dart';

/// Provider for managing business state throughout the app
/// Handles business selection, settings, members, and permissions
class BusinessProvider with ChangeNotifier {
  // Services
  final BusinessService _businessService;
  final LocalStorageService _storageService;

  // State variables
  List<Business> _businesses = [];
  Business? _activeBusiness;
  BusinessSettings? _settings;
  List<BusinessMember> _members = [];
  String? _currentUserRole;

  // Loading and error states
  bool _isLoading = false;
  bool _isLoadingSettings = false;
  bool _isLoadingMembers = false;
  String? _error;

  // Constructor
  BusinessProvider({
    BusinessService? businessService,
    LocalStorageService? storageService,
  })  : _businessService = businessService ?? BusinessService(),
        _storageService = storageService ?? LocalStorageService();

  // ========================================
  // GETTERS
  // ========================================

  /// All businesses for the current user
  List<Business> get businesses => List.unmodifiable(_businesses);

  /// Currently selected business
  Business? get activeBusiness => _activeBusiness;

  /// Settings for active business
  BusinessSettings? get settings => _settings;

  /// Members of active business
  List<BusinessMember> get members => List.unmodifiable(_members);

  /// Current user's role in active business
  String? get currentUserRole => _currentUserRole;

  /// Whether data is loading
  bool get isLoading => _isLoading;

  /// Whether settings are loading
  bool get isLoadingSettings => _isLoadingSettings;

  /// Whether members are loading
  bool get isLoadingMembers => _isLoadingMembers;

  /// Current error message (if any)
  String? get error => _error;

  /// Whether there is an active business selected
  bool get hasActiveBusiness => _activeBusiness != null;

  /// Get the current user's member object in active business
  BusinessMember? get currentMember {
    if (_currentUserRole == null || _members.isEmpty) return null;
    try {
      return _members.firstWhere(
        (member) => member.role.toLowerCase() == _currentUserRole!.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // ========================================
  // PERMISSION GETTERS
  // ========================================

  /// Check if current user is owner
  bool get isOwner => _currentUserRole?.toLowerCase() == 'owner';

  /// Check if current user is admin
  bool get isAdmin => _currentUserRole?.toLowerCase() == 'admin';

  /// Check if current user is owner or admin
  bool get isAdminOrOwner => isOwner || isAdmin;

  /// Check if current user can edit business info
  bool get canEditBusiness => isAdminOrOwner;

  /// Check if current user can edit settings
  bool get canEditSettings => isAdminOrOwner;

  /// Check if current user can manage members
  bool get canManageMembers => isAdminOrOwner;

  /// Check if current user is viewer only
  bool get isViewerOnly => _currentUserRole?.toLowerCase() == 'viewer';

  // ========================================
  // CORE METHODS
  // ========================================

  /// Load all businesses for the current user
  Future<void> loadBusinesses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📦 BusinessProvider: Loading businesses...');
      _businesses = await _businessService.getBusinesses();
      print('✅ BusinessProvider: Loaded ${_businesses.length} businesses');

      // If there's a stored active business ID, restore it
      final storedBusinessId = await _storageService.getActiveBusinessId();
      if (storedBusinessId != null && storedBusinessId.isNotEmpty) {
        final business = _businesses.where((b) => b.id == storedBusinessId).firstOrNull;
        if (business != null) {
          print('🔄 BusinessProvider: Restoring active business: ${business.name}');
          await setActiveBusiness(business, notify: false);
        } else if (_businesses.isNotEmpty) {
          // Stored business not found, select first business
          print('⚠️ BusinessProvider: Stored business not found, selecting first...');
          await setActiveBusiness(_businesses.first, notify: false);
        }
      } else if (_businesses.isNotEmpty) {
        // No stored business, select first one
        print('📌 BusinessProvider: No stored business, selecting first...');
        await setActiveBusiness(_businesses.first, notify: false);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ BusinessProvider: Error loading businesses: $e');
      _error = 'Please log out and log in again to refresh your session.';
      _isLoading = false;
      notifyListeners();
      // Don't rethrow - just show error in UI
    }
  }

  /// Set the active business and load its details
  Future<void> setActiveBusiness(Business business, {bool notify = true}) async {
    print('🏢 BusinessProvider: Setting active business: ${business.name}');
    
    _activeBusiness = business;
    _settings = null;
    _members = [];
    _currentUserRole = null;
    
    // Save to storage
    await _storageService.setActiveBusinessId(business.id);

    if (notify) notifyListeners();

    // Load all data
    try {
      final fullBusiness = await _businessService.getBusinessDetails(business.id);
      _activeBusiness = fullBusiness;
      
      // Load settings and members in parallel
      await Future.wait([
        _loadSettings(business.id),
        _loadMembers(business.id),
      ]);
    } catch (e) {
      print('❌ BusinessProvider: Error loading full business details: $e');
      // Fallback to the passed business object if full details fetch fails
      _activeBusiness = business;
      // Still try to load settings and members
      await Future.wait([
        _loadSettings(business.id),
        _loadMembers(business.id),
      ]);
    }

    print('✅ BusinessProvider: Active business set and loaded');
  }

  /// Load settings for a specific business
  Future<void> _loadSettings(String businessId) async {
    _isLoadingSettings = true;
    notifyListeners();

    try {
      print('⚙️ BusinessProvider: Loading settings for business $businessId...');
      _settings = await _businessService.getSettings(businessId);
      print('✅ BusinessProvider: Settings loaded');
      _isLoadingSettings = false;
      notifyListeners();
    } catch (e) {
      print('❌ BusinessProvider: Error loading settings: $e');
      _isLoadingSettings = false;
      notifyListeners();
    }
  }

  /// Reload settings for the current active business
  Future<void> reloadSettings() async {
    if (_activeBusiness != null) {
      await _loadSettings(_activeBusiness!.id);
    }
  }

  /// Load members for a specific business and determine current user role
  Future<void> _loadMembers(String businessId) async {
    _isLoadingMembers = true;
    notifyListeners();

    try {
      print('👥 BusinessProvider: Loading members for business $businessId...');
      _members = await _businessService.getMembers(businessId);
      print('✅ BusinessProvider: Loaded ${_members.length} members');

      // Get current user's role
      _currentUserRole = await _businessService.getMyRole(businessId);
      print('👤 BusinessProvider: Current user role: $_currentUserRole');

      // Save role to storage
      if (_currentUserRole != null) {
        await _storageService.setCurrentBusinessRole(_currentUserRole!);
      }

      _isLoadingMembers = false;
      notifyListeners();
    } catch (e) {
      print('❌ BusinessProvider: Error loading members: $e');
      _isLoadingMembers = false;
      notifyListeners();
    }
  }

  /// Refresh all data for active business
  Future<void> refreshActiveBusiness() async {
    if (_activeBusiness == null) {
      print('⚠️ BusinessProvider: No active business to refresh');
      return;
    }

    print('🔄 BusinessProvider: Refreshing active business...');
    await setActiveBusiness(_activeBusiness!);
  }

  /// Reload businesses from API
  Future<void> reloadBusinesses() async {
    print('🔄 BusinessProvider: Reloading businesses...');
    await loadBusinesses();
  }

  /// Clear all business data (useful for logout)
  Future<void> clear() async {
    print('🗑️ BusinessProvider: Clearing all business data...');
    
    _businesses = [];
    _activeBusiness = null;
    _settings = null;
    _members = [];
    _currentUserRole = null;
    _error = null;
    _isLoading = false;
    _isLoadingSettings = false;
    _isLoadingMembers = false;

    // Clear storage
    await _storageService.clearBusinessContext();

    notifyListeners();
    print('✅ BusinessProvider: All data cleared');
  }

  // ========================================
  // UPDATE METHODS (Day 5)
  // ========================================

  /// Update business information
  /// This will be implemented in Day 5
  Future<void> updateBusiness(Map<String, dynamic> data) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('💾 BusinessProvider: Updating business...');
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedBusiness = await _businessService.updateBusiness(
        _activeBusiness!.id,
        data,
      );

      // Update in businesses list
      final index = _businesses.indexWhere((b) => b.id == updatedBusiness.id);
      if (index != -1) {
        _businesses[index] = updatedBusiness;
      }

      // Update active business
      _activeBusiness = updatedBusiness;

      _isLoading = false;
      notifyListeners();

      print('✅ BusinessProvider: Business updated successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error updating business: $e');
      _error = 'Failed to update business: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Update business settings
  /// This will be implemented in Day 5
  Future<void> updateSettings(Map<String, dynamic> data) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('💾 BusinessProvider: Updating settings...');
    
    _isLoadingSettings = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _businessService.updateSettings(
        _activeBusiness!.id,
        data,
      );

      _isLoadingSettings = false;
      notifyListeners();

      print('✅ BusinessProvider: Settings updated successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error updating settings: $e');
      _error = 'Failed to update settings: $e';
      _isLoadingSettings = false;
      notifyListeners();
      rethrow;
    }
  }

  // ========================================
  // UTILITY METHODS
  // ========================================

  /// Get business by ID
  Business? getBusinessById(String businessId) {
    try {
      return _businesses.firstWhere((b) => b.id == businessId);
    } catch (e) {
      return null;
    }
  }

  /// Check if a specific business is active
  bool isBusinessActive(String businessId) {
    return _activeBusiness?.id == businessId;
  }

  // ========================================
  // TEAM MANAGEMENT METHODS
  // ========================================

  /// Get current user ID from service
  String? get currentUserId => _businessService.currentUserId;

  /// Invite a new member to the business
  Future<void> inviteMember(String email, String role) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('📧 BusinessProvider: Inviting member: $email as $role');

    try {
      await _businessService.inviteMember(_activeBusiness!.id, email, role);
      
      // Reload members to show the new invitation
      await _loadMembers(_activeBusiness!.id);
      
      print('✅ BusinessProvider: Member invited successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error inviting member: $e');
      rethrow;
    }
  }

  /// Update a member's role
  Future<void> updateMemberRole(String memberId, String newRole) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('🔄 BusinessProvider: Updating member role to $newRole');

    try {
      await _businessService.updateMemberRole(
        _activeBusiness!.id,
        memberId,
        newRole,
      );
      
      // Reload members to get updated data
      await _loadMembers(_activeBusiness!.id);
      
      print('✅ BusinessProvider: Member role updated successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error updating member role: $e');
      rethrow;
    }
  }

  /// Remove a member from the business
  Future<void> removeMember(String memberId) async {
    if (_activeBusiness == null) {
      throw Exception('No active business selected');
    }

    print('🗑️ BusinessProvider: Removing member');

    try {
      await _businessService.removeMember(_activeBusiness!.id, memberId);
      
      // Remove from local list
      _members.removeWhere((m) => m.id == memberId);
      notifyListeners();
      
      print('✅ BusinessProvider: Member removed successfully');
    } catch (e) {
      print('❌ BusinessProvider: Error removing member: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    print('🔴 BusinessProvider: Disposing...');
    super.dispose();
  }
}
