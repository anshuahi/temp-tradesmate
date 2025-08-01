import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradesmate_flutter/api-integration/get-all-calls.dart';

import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';

import '../models/all-calls.dart';
import '../models/customer.dart';
import '../models/estimate.dart';
import '../models/invoice.dart';
import '../models/job.dart';
import '../models/technician.dart';
import '../models/user.dart';



class UserService {
  static final UserService _instance = UserService._internal();
  Map<String, dynamic>? _userData;
  User? user;
  List<Customer> allCustomers = List.empty();
  List<Technician> allTechnicians = [];
  List<Estimate> allEstimates = List.empty();
  List<Invoice> allInvoices = List.empty();
  List<Job> allJobs = List.empty();
  List<Job> upcomingSceduledJobs = List.empty();
  Map<int, String> jobIds = {};   // map to store job id's
  Map<int, String> customerIds = {}; // map to store customer id's
  String agentId = "";
  bool _isLoggedIn = false;
  String? _deviceToken;

  // Keys for SharedPreferences
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _deviceTokenKey = 'device_token';

  AllCall allCall = AllCall(
    calls: List.empty(),
    totalCalls: 0,
    todaysCalls: 0,
    creditsUsed: 0,
  );
  String baseUrl = "https://mern-tradesmate-backend.onrender.com/";
  //"http://localhost:5001/";

  factory UserService() {
    return _instance;
  }

  fetchAllCalls() {
    getAllCalls(agentId);
  }

  UserService._internal();

  // Initialize the service - call this in main.dart
  Future<void> initialize() async {
    await _loadUserState();
    await _initDeviceToken();
  }

  // Device token initialization
  Future<void> _initDeviceToken() async {
    try {
      // First check if we already have a device token
      final prefs = await SharedPreferences.getInstance();
      String? existingToken = prefs.getString(_deviceTokenKey);
      if (existingToken != null) {
        _deviceToken = existingToken;
        return;
      }

      // Generate a new device token based on device information
      final deviceInfo = DeviceInfoPlugin();
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String deviceId = '';
      String deviceModel = '';
      String osVersion = '';
      String appVersion = packageInfo.version;

      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id;
        deviceModel = androidInfo.model;
        osVersion = androidInfo.version.release;
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? '';
        deviceModel = iosInfo.model ?? '';
        osVersion = iosInfo.systemVersion ?? '';
      } else {
        // Fallback for web or other platforms
        deviceId = 'unknown_${DateTime.now().millisecondsSinceEpoch}';
        deviceModel = 'unknown';
        osVersion = 'unknown';
      }

      // Create a unique device identifier that can be used as a token
      final tokenData = {
        'deviceId': deviceId,
        'model': deviceModel,
        'osVersion': osVersion,
        'appVersion': appVersion,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      _deviceToken = base64Encode(utf8.encode(json.encode(tokenData)));

      // Save the token for future use
      await prefs.setString(_deviceTokenKey, _deviceToken!);
      print('Device Token generated: ${_deviceToken!.substring(0, 20)}...');
    } catch (e) {
      print('Error generating device token: $e');
      // Fallback to a basic token if there's an error
      _deviceToken = 'device_${DateTime.now().millisecondsSinceEpoch}';
      // Save the fallback token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_deviceTokenKey, _deviceToken!);
    }
  }

  // Check if user is logged in
  Future<bool> checkLoginStatus() async {
    // If we already know the state, return immediately
    if (_isLoggedIn && _userData != null) {
      return true;
    }

    // Otherwise, load from shared preferences
    return await _loadUserState();
  }

  // Load user state from local storage
  Future<bool> _loadUserState() async {
    final prefs = await SharedPreferences.getInstance();

    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    if (!isLoggedIn) {
      _isLoggedIn = false;
      _userData = null;
      return false;
    }

    final userDataString = prefs.getString(_userDataKey);
    if (userDataString == null) {
      _isLoggedIn = false;
      _userData = null;
      return false;
    }

    try {
      final data = jsonDecode(userDataString) as Map<String, dynamic>;
      _userData = data;

      // Set user data from saved preferences
      user = User(
        name: data['name'],
        phone: data['phone'],
        agent_id: data['agent_id'],
        email: data['email'],
        credits: data['credit'].toDouble(),
      );

      agentId = data['agent_id'] ?? "";
      _isLoggedIn = true;

      return true;
    } catch (e) {
      _isLoggedIn = false;
      _userData = null;
      return false;
    }
  }

  // Fetch data after login or app start
  Future<void> fetchInitialData() async {
    if (agentId.isNotEmpty) {
      await Future.wait([
        getAllCalls(agentId),
        getAllJobs(agentId),
        getAllCustomers(agentId),
      ]);
    }
  }

  // Log out the user
  Future<void> logout() async {
    _userData = null;
    user = null;
    _isLoggedIn = false;
    agentId = "";

    // Clear cached data
    allCustomers = List.empty();
    allTechnicians = [];
    allEstimates = List.empty();
    allInvoices = List.empty();
    allJobs = List.empty();
    upcomingSceduledJobs = List.empty();

    // Clear from SharedPreferences (but keep device token)
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
    await prefs.setBool(_isLoggedInKey, false);
    // Note: We don't remove the device token on logout as it should persist
  }

  // Set user data with persistence
  Future<void> setUserData(Map<String, dynamic> data) async {
    user = User(
      name: data['name'],
      phone: data['phone'],
      agent_id: data['agent_id'],
      email: data['email'],
      credits: data['credit'].toDouble(),
    );

    _userData = data;
    agentId = data['agent_id'] ?? "";
    _isLoggedIn = true;

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(data));
    await prefs.setBool(_isLoggedInKey, true);
  }

  User? get getUser => user;
  bool get isLoggedIn => _isLoggedIn;
  String? get deviceToken => _deviceToken;

  void setAllCalls(AllCall allCalls) {
    allCall = allCalls;
  }

  void setAllCustomers(List<Customer> customers) {
    allCustomers = customers;
  }

  void addCustomer(Customer customer) {
    allCustomers.add(customer);
  }

  void setAllJobs(List<Job> jobs) {
    allJobs = jobs;
    setScheduledJobs();
  }

  void setScheduledJobs() {
    upcomingSceduledJobs =
        allJobs.where((job) => job.status == "SCHEDULED").toList();
  }

  void addNewJob(Job job) {
    allJobs.add(job);
    setScheduledJobs();
  }

  void setAllTechnicians(List<Technician> technicians) {
    allTechnicians = List<Technician>.from(technicians);
  }

  void addTechnician(Technician technician) {
    allTechnicians.add(technician);
  }

  void setAllEstimates(List<Estimate> estimates) {
    allEstimates = estimates;
  }

  void addEstimate(Estimate estimate) {
    allEstimates.add(estimate);
  }

  void setAllInvoices(List<Invoice> invoices) {
    allInvoices = invoices;
  }

  void addInvoice(Invoice invoice) {
    allInvoices.add(invoice);
  }

  // method to update a job's status in the local list
  void updateJobStatus(String jobId, String newStatus) {
    final index = allJobs.indexWhere((job) => job.id == jobId);
    if (index != -1) {
      allJobs[index].status = newStatus;
      setScheduledJobs();
    }
  }

  void updateEstimateDetails(String? estimateId, Estimate updatedEstimate) {
    if (estimateId == null || estimateId.isEmpty) return;

    final index = allEstimates.indexWhere((estimate) => estimate.id == estimateId);
    if (index != -1) {
      allEstimates[index] = updatedEstimate;
    }
  }

  void updateInvoiceDetails(String? invoiceId, Invoice updatedInvoice) {
    if (invoiceId == null || invoiceId.isEmpty) return;

    final index = allInvoices.indexWhere((invoice) => invoice.id == invoiceId);
    if (index != -1) {
      allInvoices[index] = updatedInvoice;
    }
  }

  // method to remove a job from the local list
  void removeJob(String? jobId) {
    if (jobId == null || jobId.isEmpty) return;

    allJobs.removeWhere((job) => job.id == jobId);
    setScheduledJobs();
  }

  void updateJobDetails(String? jobId, Job updatedJob) {
    if (jobId == null || jobId.isEmpty) return;

    final index = allJobs.indexWhere((job) => job.id == jobId);
    if (index != -1) {
      allJobs[index] = updatedJob;
      setScheduledJobs();
    }
  }

  // method to update customer details
  void updateCustomerDetails(String? customerId, Customer updatedCustomer) {
    if (customerId == null || customerId.isEmpty) return;

    final index = allCustomers.indexWhere((customer) => customer.id == customerId);
    if (index != -1) {
      allCustomers[index] = updatedCustomer;
    }
  }

  // method to remove a customer from the local list
  void removeCustomer(String? customerId) {
    if (customerId == null || customerId.isEmpty) return;

    allCustomers.removeWhere((customer) => customer.id == customerId);
    setScheduledJobs();
  }

  void updateTechniciansDetails(String? technicianId, Technician updatedTechnician) {
    if (technicianId == null || technicianId.isEmpty) return;

    final index = allTechnicians.indexWhere((technician) => technician.id == technicianId);
    if (index != -1) {
      allTechnicians[index] = updatedTechnician;
    }
  }

// method to remove a customer from the local list
  void removeTechnician(String? technicianId) {
    if (technicianId == null || technicianId.isEmpty) return;

    allTechnicians.removeWhere((technician) => technician.id == technicianId);
  }

  void removeEstimate(String? estimateId) {
    if (estimateId == null || estimateId.isEmpty) return;

    allEstimates.removeWhere((estimate) => estimate.id == estimateId);
  }

  void removeInvoice(String? invoiceId) {
    if (invoiceId == null || invoiceId.isEmpty) return;

    allInvoices.removeWhere((invoice) => invoice.id == invoiceId);
  }

  List<Customer> get getCustomers => allCustomers;
  List<Estimate> get getEstimates => allEstimates;
  List<Invoice> get getInvoices => allInvoices;
  List<Technician> get getTechnicians => allTechnicians;
  List<Job> get getJobs => allJobs;
  AllCall? get getAllCall => allCall;

  Map<String, dynamic>? get userData => _userData;

  String get getAgentId => agentId;
}