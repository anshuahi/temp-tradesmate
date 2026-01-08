import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/estimate.dart';
import '../models/invoice.dart';

/// Singleton service to manage persistent storage of invoices and estimates
class LocalStorageService {
  // Singleton instance
  static final LocalStorageService _instance = LocalStorageService._internal();

  factory LocalStorageService() {
    return _instance;
  }

  LocalStorageService._internal();

  // Storage keys
  static const String _invoicesKey = 'saved_invoices';
  static const String _estimatesKey = 'saved_estimates';
  
  // Phase 2: Business context keys
  static const String _activeBusinessIdKey = 'active_business_id';
  static const String _currentBusinessRoleKey = 'current_business_role';

  // In-memory storage (cache)
  List<Invoice> _invoices = [];
  List<Estimate> _estimates = [];

  bool _isInitialized = false;

  // Getters for data
  List<Invoice> get invoices => List.unmodifiable(_invoices);
  List<Estimate> get estimates => List.unmodifiable(_estimates);

  // Initialize - Load data from SharedPreferences
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // Load invoices
      final invoicesJson = prefs.getString(_invoicesKey);
      if (invoicesJson != null && invoicesJson.isNotEmpty) {
        final List<dynamic> invoicesList = jsonDecode(invoicesJson);
        _invoices = invoicesList.map((json) => Invoice.fromJson(json)).toList();
      }

      // Load estimates
      final estimatesJson = prefs.getString(_estimatesKey);
      if (estimatesJson != null && estimatesJson.isNotEmpty) {
        final List<dynamic> estimatesList = jsonDecode(estimatesJson);
        _estimates = estimatesList.map((json) => Estimate.fromJson(json)).toList();
      }

      _isInitialized = true;
      print('LocalStorageService initialized: ${_invoices.length} invoices, ${_estimates.length} estimates');
    } catch (e) {
      print('Error initializing LocalStorageService: $e');
      _invoices = [];
      _estimates = [];
      _isInitialized = true;
    }
  }

  // Save invoices to SharedPreferences
  Future<void> _saveInvoices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _invoices.map((invoice) => invoice.toJson()).toList();
      await prefs.setString(_invoicesKey, jsonEncode(jsonList));
      print('Saved ${_invoices.length} invoices');
    } catch (e) {
      print('Error saving invoices: $e');
    }
  }

  // Save estimates to SharedPreferences
  Future<void> _saveEstimates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _estimates.map((estimate) => estimate.toJson()).toList();
      await prefs.setString(_estimatesKey, jsonEncode(jsonList));
      print('Saved ${_estimates.length} estimates');
    } catch (e) {
      print('Error saving estimates: $e');
    }
  }

  // Add invoice
  Future<void> addInvoice(Invoice invoice) async {
    await initialize(); // Ensure initialized
    _invoices.insert(0, invoice); // Insert at beginning for newest first
    await _saveInvoices();
  }

  // Add estimate
  Future<void> addEstimate(Estimate estimate) async {
    await initialize(); // Ensure initialized
    _estimates.insert(0, estimate); // Insert at beginning for newest first
    await _saveEstimates();
  }

  // Remove invoice
  Future<void> removeInvoice(String invoiceNumber) async {
    await initialize();
    _invoices.removeWhere((invoice) => invoice.invoiceNumber == invoiceNumber);
    await _saveInvoices();
  }

  // Remove estimate
  Future<void> removeEstimate(String? estimateId) async {
    await initialize();
    _estimates.removeWhere((estimate) => estimate.estimateId == estimateId);
    await _saveEstimates();
  }

  // Clear all data
  Future<void> clearAll() async {
    _invoices.clear();
    _estimates.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_invoicesKey);
    await prefs.remove(_estimatesKey);
    print('Cleared all data');
  }

  // Get invoice by number
  Invoice? getInvoiceByNumber(String invoiceNumber) {
    try {
      return _invoices.firstWhere((invoice) => invoice.invoiceNumber == invoiceNumber);
    } catch (e) {
      return null;
    }
  }

  // Get estimate by ID
  Estimate? getEstimateById(String? estimateId) {
    try {
      return _estimates.firstWhere((estimate) => estimate.estimateId == estimateId);
    } catch (e) {
      return null;
    }
  }

  // ========================================
  // Phase 2: Business Context Methods
  // ========================================

  /// Set the active business ID
  Future<void> setActiveBusinessId(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeBusinessIdKey, businessId);
      print('✅ Active business ID saved: $businessId');
    } catch (e) {
      print('❌ Error saving active business ID: $e');
    }
  }

  /// Get the active business ID
  Future<String?> getActiveBusinessId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final businessId = prefs.getString(_activeBusinessIdKey);
      print('📦 Retrieved active business ID: ${businessId ?? "none"}');
      return businessId;
    } catch (e) {
      print('❌ Error retrieving active business ID: $e');
      return null;
    }
  }

  /// Set the current user's role in the active business
  Future<void> setCurrentBusinessRole(String role) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentBusinessRoleKey, role);
      print('✅ Current business role saved: $role');
    } catch (e) {
      print('❌ Error saving current business role: $e');
    }
  }

  /// Get the current user's role in the active business
  Future<String?> getCurrentBusinessRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final role = prefs.getString(_currentBusinessRoleKey);
      print('📦 Retrieved current business role: ${role ?? "none"}');
      return role;
    } catch (e) {
      print('❌ Error retrieving current business role: $e');
      return null;
    }
  }

  /// Check if there is an active business ID set
  Future<bool> hasActiveBusinessId() async {
    final businessId = await getActiveBusinessId();
    return businessId != null && businessId.isNotEmpty;
  }

  /// Clear business context (business ID and role)
  Future<void> clearBusinessContext() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_activeBusinessIdKey);
      await prefs.remove(_currentBusinessRoleKey);
      print('🗑️ Business context cleared');
    } catch (e) {
      print('❌ Error clearing business context: $e');
    }
  }

  /// Get both business ID and role in one call
  Future<Map<String, String?>> getBusinessContext() async {
    final businessId = await getActiveBusinessId();
    final role = await getCurrentBusinessRole();
    return {
      'businessId': businessId,
      'role': role,
    };
  }
}