import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradesmate_flutter/api-integration/get-all-calls.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/models/user.dart';
import 'package:tradesmate_flutter/models/technician.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  Map<String, dynamic>? _userData;
  User? user;
  List<Customer> allCustomers = List.empty();
  List<Technician> allTechnicians = [];
  List<Job> allJobs = List.empty();
  List<Job> upcomingSceduledJobs = List.empty();
  Map<int, String> jobIds = {};   // map to store job id's
  Map<int, String> customerIds = {}; // map to store customer id's
  String agentId = "";
  bool _isLoggedIn = false;

  AllCall allCall = AllCall(
    calls: List.empty(),
    totalCalls: 0,
    todaysCalls: 0,
    creditsUsed: 0,
  );

  String baseUrl = "https://mern-tradesmate-backend.onrender.com/";

  // Keys for SharedPreferences
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';

  factory UserService() {
    return _instance;
  }

  UserService._internal();

  // Getters
  User? get getUser => user;
  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic>? get userData => _userData;
  String get getAgentId => agentId;
  List<Customer> get getCustomers => allCustomers;
  List<Technician> get getTechnicians => allTechnicians;
  List<Job> get getJobs => allJobs;
  AllCall? get getAllCall => allCall;

  // Initialize the service - call this in main.dart
  Future<void> initialize() async {
    await _loadUserState();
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

  // Set user data and mark as logged in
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

  // Log out the user
  Future<void> logout() async {
    _userData = null;
    user = null;
    _isLoggedIn = false;
    agentId = "";

    // Clear cached data
    allCustomers = List.empty();
    allTechnicians = [];
    allJobs = List.empty();
    upcomingSceduledJobs = List.empty();

    // Clear from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
    await prefs.setBool(_isLoggedInKey, false);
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

  fetchAllCalls() {
    getAllCalls(agentId);
  }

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

  // method to update a job's status in the local list
  void updateJobStatus(String jobId, String newStatus) {
    final index = allJobs.indexWhere((job) => job.id == jobId);
    if (index != -1) {
      allJobs[index].status = newStatus;
      setScheduledJobs();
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
}