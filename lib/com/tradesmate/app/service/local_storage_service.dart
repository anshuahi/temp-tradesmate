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
}