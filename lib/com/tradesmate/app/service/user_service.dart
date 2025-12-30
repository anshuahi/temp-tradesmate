// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../api-integration/get-all-calls.dart';
// import '../api-integration/get-customer-details.dart';
// import '../api-integration/get-jobs.dart';
// import '../api-integration/update_password.dart';
// import '../models/all-calls.dart';
// import '../models/customer.dart';
// import '../models/estimate.dart';
// import '../models/invoice.dart';
// import '../models/job.dart';
// import '../models/password_change.dart';
// import '../models/technician.dart';
// import '../models/user.dart';

// class UserService {
//   static final UserService _instance = UserService._internal();
//   Map<String, dynamic>? _userData;
//   User? user;
//   List<Customer> allCustomers = List.empty();
//   List<Technician> allTechnicians = [];
//   List<Estimate> allEstimates = List.empty();
//   List<Invoice> allInvoices = List.empty();
//   List<Job> allJobs = List.empty();
//   List<Job> upcomingSceduledJobs = List.empty();
//   Map<int, String> jobIds = {};   // map to store job id's
//   Map<int, String> customerIds = {}; // mpa to store customer id's
//   String agentId = "";
//   String userId = "";
//   bool _isLoggedIn = false;

//   // Keys for SharedPreferences
//   static const String _userDataKey = 'user_data';
//   static const String _isLoggedInKey = 'is_logged_in';

//   AllCall allCall = AllCall(
//     calls: List.empty(),
//     totalCalls: 0,
//     todaysCalls: 0,
//     creditsUsed: 0,
//   );
//   String baseUrl = //"https://mern-tradesmate-backend.onrender.com/";
//   //"http://localhost:5001/";
//       //"https://django-backend-1-rox1.onrender.com/";
//   "https://django-backend-wocs.onrender.com/";

//   factory UserService() {
//     return _instance;
//   }

//   fetchAllCalls() {
//     getAllCalls(agentId);
//   }

//   UserService._internal();

//   // Initialize the service - call this in main.dart
//   Future<void> initialize() async {
//     await _loadUserState();
//   }

//   // Check if user is logged in
//   Future<bool> checkLoginStatus() async {
//     // If we already know the state, return immediately
//     if (_isLoggedIn && _userData != null) {
//       return true;
//     }

//     // Otherwise, load from shared preferences
//     return await _loadUserState();
//   }

//   // Load user state from local storage
//   Future<bool> _loadUserState() async {
//     final prefs = await SharedPreferences.getInstance();

//     final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
//     if (!isLoggedIn) {
//       _isLoggedIn = false;
//       _userData = null;
//       return false;
//     }

//     final userDataString = prefs.getString(_userDataKey);
//     if (userDataString == null) {
//       _isLoggedIn = false;
//       _userData = null;
//       return false;
//     }

//     try {
//       final data = jsonDecode(userDataString) as Map<String, dynamic>;
//       _userData = data;

//       // Set user data from saved preferences
//       user = User(
//         name: data['name'],
//         phone: data['phone'],
//         agent_id: data['agent_id'],
//         email: data['email'],
//         credits: data['credit'].toDouble(),
//       );

//       agentId = data['agent_id'] ?? "";
//       userId = data['user_id'] ?? "";
//       _isLoggedIn = true;

//       return true;
//     } catch (e) {
//       _isLoggedIn = false;
//       _userData = null;
//       return false;
//     }
//   }

//   // Fetch data after login or app start
//   Future<void> fetchInitialData() async {
//     if (agentId.isNotEmpty) {
//       await Future.wait([
//         getAllCalls(agentId),
//         getAllJobs(agentId),
//         getAllCustomers(agentId),
//       ]);
//     }
//   }

//   Future<PasswordChangeResponse> changePassword({
//     required String currentPassword,
//     required String newPassword,
//   }) async {
//     return await updatePassword(
//       currentPassword: currentPassword,
//       newPassword: newPassword,
//     );
//   }

//   // Log out the user
//   Future<void> logout() async {
//     _userData = null;
//     user = null;
//     _isLoggedIn = false;
//     agentId = "";
//     userId = "";

//     // Clear cached data
//     allCustomers = List.empty();
//     allTechnicians = [];
//     allEstimates = List.empty();
//     allInvoices = List.empty();
//     allJobs = List.empty();
//     upcomingSceduledJobs = List.empty();

//     // Clear from SharedPreferences
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_userDataKey);
//     await prefs.setBool(_isLoggedInKey, false);
//   }

//   // Set user data with persistence
//   Future<void> setUserData(Map<String, dynamic> data) async {
//     user = User(
//       name: data['name'],
//       phone: data['phone'],
//       agent_id: data['agent_id'],
//       email: data['email'],
//       credits: data['credit'].toDouble(),
//     );

//     _userData = data;
//     agentId = data['agent_id'] ?? "";
//     userId = data['user_id'] ?? "";
//     _isLoggedIn = true;

//     // Save to SharedPreferences
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_userDataKey, jsonEncode(data));
//     await prefs.setBool(_isLoggedInKey, true);
//   }

//   User? get getUser => user;
//   bool get isLoggedIn => _isLoggedIn;

//   void setAllCalls(AllCall allCalls) {
//     allCall = allCalls;
//   }

//   void setAllCustomers(List<Customer> customers) {
//     allCustomers = customers;
//   }

//   void addCustomer(Customer customer) {
//     allCustomers.add(customer);
//   }

//   void setAllJobs(List<Job> jobs) {
//     allJobs = jobs;
//     setScheduledJobs();
//   }

//   void setScheduledJobs() {
//     upcomingSceduledJobs =
//         allJobs.where((job) => job.status == "SCHEDULED").toList();
//   }

//   void addNewJob(Job job) {
//     allJobs.add(job);
//     setScheduledJobs();
//   }

//   void setAllTechnicians(List<Technician> technicians) {
//     allTechnicians = List<Technician>.from(technicians);
//   }

//   void addTechnician(Technician technician) {
//     allTechnicians.add(technician);
//   }

//   void setAllEstimates(List<Estimate> estimates) {
//     allEstimates = estimates;
//   }

//   void addEstimate(Estimate estimate) {
//     allEstimates.add(estimate);
//   }

//   void setAllInvoices(List<Invoice> invoices) {
//     allInvoices = invoices;
//   }

//   void addInvoice(Invoice invoice) {
//     allInvoices.add(invoice);
//   }

//   // method to update a job's status in the local list
//   void updateJobStatus(String jobId, String newStatus) {
//     final index = allJobs.indexWhere((job) => job.id == jobId);
//     if (index != -1) {
//       allJobs[index].status = newStatus;
//       setScheduledJobs();
//     }
//   }

//   void updateEstimateDetails(String? estimateId, Estimate updatedEstimate) {
//     if (estimateId == null || estimateId.isEmpty) return;

//     final index = allEstimates.indexWhere((estimate) => estimate.id == estimateId);
//     if (index != -1) {
//       allEstimates[index] = updatedEstimate;
//     }
//   }

//   void updateInvoiceDetails(String? invoiceId, Invoice updatedInvoice) {
//     if (invoiceId == null || invoiceId.isEmpty) return;

//     final index = allInvoices.indexWhere((invoice) => invoice.id == invoiceId);
//     if (index != -1) {
//       allInvoices[index] = updatedInvoice;
//     }
//   }

//   // method to remove a job from the local list
//   void removeJob(String? jobId) {
//     if (jobId == null || jobId.isEmpty) return;

//     allJobs.removeWhere((job) => job.id == jobId);
//     setScheduledJobs();
//   }

//   void updateJobDetails(String? jobId, Job updatedJob) {
//     if (jobId == null || jobId.isEmpty) return;

//     final index = allJobs.indexWhere((job) => job.id == jobId);
//     if (index != -1) {
//       allJobs[index] = updatedJob;
//       setScheduledJobs();
//     }
//   }

//   // method to update customer details
//   void updateCustomerDetails(String? customerId, Customer updatedCustomer) {
//     if (customerId == null || customerId.isEmpty) return;

//     final index = allCustomers.indexWhere((customer) => customer.id == customerId);
//     if (index != -1) {
//       allCustomers[index] = updatedCustomer;
//     }
//   }

//   // method to remove a customer from the local list
//   void removeCustomer(String? customerId) {
//     if (customerId == null || customerId.isEmpty) return;

//     allCustomers.removeWhere((customer) => customer.id == customerId);
//     setScheduledJobs();
//   }

//   void updateTechniciansDetails(String? technicianId, Technician updatedTechnician) {
//     if (technicianId == null || technicianId.isEmpty) return;

//     final index = allTechnicians.indexWhere((technician) => technician.id == technicianId);
//     if (index != -1) {
//       allTechnicians[index] = updatedTechnician;
//     }
//   }

// // method to remove a customer from the local list
//   void removeTechnician(String? technicianId) {
//     if (technicianId == null || technicianId.isEmpty) return;

//     allTechnicians.removeWhere((technician) => technician.id == technicianId);
//   }

//   void removeEstimate(String? estimateId) {
//     if (estimateId == null || estimateId.isEmpty) return;

//     allEstimates.removeWhere((estimate) => estimate.id == estimateId);
//   }

//   void removeInvoice(String? invoiceId) {
//     if (invoiceId == null || invoiceId.isEmpty) return;

//     allInvoices.removeWhere((invoice) => invoice.id == invoiceId);
//   }


//   List<Customer> get getCustomers => allCustomers;
//   List<Estimate> get getEstimates => allEstimates;
//   List<Invoice> get getInvoices => allInvoices;
//   List<Technician> get getTechnicians => allTechnicians;
//   List<Job> get getJobs => allJobs;
//   AllCall? get getAllCall => allCall;

//   Map<String, dynamic>? get userData => _userData;

//   String get getAgentId => agentId;
//   String get getUserId => userId;
// }

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../api-integration/get-all-calls.dart';
<<<<<<< HEAD
=======
import '../api-integration/get-business-details.dart';
>>>>>>> phase1task
import '../api-integration/get-customer-details.dart';
import '../api-integration/get-jobs.dart';
import '../api-integration/update_password.dart';
import '../models/all-calls.dart';
import '../models/customer.dart';
import '../models/estimate.dart';
import '../models/invoice.dart';
import '../models/job.dart';
import '../models/password_change.dart';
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
  Map<int, String> jobIds = {};
  Map<int, String> customerIds = {};
  
  // Auth tokens - NEW
  String accessToken = "";
  String refreshToken = "";
<<<<<<< HEAD
=======
  String authScheme = "Bearer"; // Default to Bearer
  
  // Business ID for CRM operations
  String businessId = "";
>>>>>>> phase1task
  
  // These will be populated from business settings API later
  // For now, using dummy values to prevent compile errors
  String agentId = "";
  double credits = 0.0;
  
  String userId = "";
  bool _isLoggedIn = false;

  // Keys for SharedPreferences
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
<<<<<<< HEAD
=======
  static const String _authSchemeKey = 'auth_scheme';
  static const String _businessIdKey = 'business_id';
>>>>>>> phase1task

  AllCall allCall = AllCall(
    calls: List.empty(),
    totalCalls: 0,
    todaysCalls: 0,
    creditsUsed: 0,
  );
  
  String baseUrl = "https://django-backend-wocs.onrender.com/";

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
  }

  // Check if user is logged in
  Future<bool> checkLoginStatus() async {
    if (_isLoggedIn && _userData != null) {
      return true;
    }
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

<<<<<<< HEAD
      // CHANGED: Use User.fromJson() instead of manual construction
      user = User.fromJson(data);

      // CHANGED: Load tokens from SharedPreferences
      accessToken = prefs.getString(_accessTokenKey) ?? "";
      refreshToken = prefs.getString(_refreshTokenKey) ?? "";

      // CHANGED: userId now comes from user.id
      userId = user?.id ?? "";
      
      // TODO: agentId and credits should be fetched from business settings API
      // For now, using dummy values - agentId defaults to empty, credits to 0.0
      // These are already initialized above, but you could also load from prefs if stored
      
      _isLoggedIn = true;
      return true;
    } catch (e) {
=======
      // Use User.fromJson() instead of manual construction
      user = User.fromJson(data);

      // Load tokens and settings from SharedPreferences
      accessToken = prefs.getString(_accessTokenKey) ?? "";
      refreshToken = prefs.getString(_refreshTokenKey) ?? "";
      authScheme = prefs.getString(_authSchemeKey) ?? "Bearer";
      businessId = prefs.getString(_businessIdKey) ?? "";

      // CRITICAL: If we think we are logged in but have no token, return false
      if (accessToken.isEmpty) {
        print('Warning: User is marked as logged in but token is missing. Resetting status.');
        _isLoggedIn = false;
        return false;
      }

      // userId now comes from user.id
      userId = user?.id ?? "";
      
      _isLoggedIn = true;
      return true;
    } catch (e) {
      print('Error parsing user data: $e');
>>>>>>> phase1task
      _isLoggedIn = false;
      _userData = null;
      return false;
    }
  }

  // Fetch data after login or app start
  Future<void> fetchInitialData() async {
<<<<<<< HEAD
    // TODO: Fetch business settings first to get agentId and credits
    // await fetchBusinessSettings();
    
    if (agentId.isNotEmpty) {
      await Future.wait([
        getAllCalls(agentId),
        getAllJobs(agentId),
        getAllCustomers(agentId),
      ]);
=======
    try {
      // 1. Fetch businesses to get businessId
      await getAllBusinesses();
      
      // 2. Fetch CRM data if we have a businessId
      final activeBusinessId = businessId;
      if (activeBusinessId.isNotEmpty) {
        print('Fetching CRM data for business: $activeBusinessId');
        await Future.wait([
          getAllJobs(""),
          getAllCustomers(""),
        ]);
      }
      
      // 3. Fetch legacy data if we have an agentId
      if (agentId.isNotEmpty) {
        print('Fetching legacy data for agent: $agentId');
        await getAllCalls(agentId);
      }
    } catch (e) {
      print('Error during initial data fetch: $e');
>>>>>>> phase1task
    }
  }

  Future<PasswordChangeResponse> changePassword({
    required String currentPassword,
    required String newPassword,
<<<<<<< HEAD
=======
    required String confirmPassword,
>>>>>>> phase1task
  }) async {
    return await updatePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
<<<<<<< HEAD
=======
      confirmPassword: confirmPassword,
>>>>>>> phase1task
    );
  }

  // Log out the user
  Future<void> logout() async {
    _userData = null;
    user = null;
    _isLoggedIn = false;
    agentId = "";
    credits = 0.0;
    userId = "";
    accessToken = "";
    refreshToken = "";
<<<<<<< HEAD
=======
    businessId = "";
    authScheme = "Bearer";
>>>>>>> phase1task

    // Clear cached data
    allCustomers = List.empty();
    allTechnicians = [];
    allEstimates = List.empty();
    allInvoices = List.empty();
    allJobs = List.empty();
    upcomingSceduledJobs = List.empty();

    // Clear from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
<<<<<<< HEAD
=======
    await prefs.remove(_authSchemeKey);
    await prefs.remove(_businessIdKey);
>>>>>>> phase1task
    await prefs.setBool(_isLoggedInKey, false);
  }

  // CHANGED: Updated to work with new User model and AuthResponse
  // Set user data with persistence
  Future<void> setUserData(Map<String, dynamic> data) async {
    // CHANGED: Use User.fromJson() for proper deserialization
    user = User.fromJson(data);

    _userData = data;
    
    // CHANGED: userId now comes from user.id
    userId = user?.id ?? "";
    
<<<<<<< HEAD
    // TODO: agentId and credits will come from business settings API
    // For now, keeping dummy values (empty string and 0.0)
    // agentId = "";
    // credits = 0.0;
    
=======
>>>>>>> phase1task
    _isLoggedIn = true;

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(data));
    await prefs.setBool(_isLoggedInKey, true);
  }

  // NEW: Set auth tokens separately (call after login)
<<<<<<< HEAD
  Future<void> setAuthTokens(String access, String refresh) async {
    accessToken = access;
    refreshToken = refresh;
=======
  Future<void> setAuthTokens(String access, String refresh, {String scheme = "Bearer"}) async {
    accessToken = access;
    refreshToken = refresh;
    authScheme = scheme;
>>>>>>> phase1task
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, access);
    await prefs.setString(_refreshTokenKey, refresh);
<<<<<<< HEAD
=======
    await prefs.setString(_authSchemeKey, scheme);
>>>>>>> phase1task
  }

  // NEW: Convenience method to set user data from AuthResponse
  Future<void> setAuthResponse(Map<String, dynamic> authResponseJson) async {
<<<<<<< HEAD
    // Extract and set tokens
    final access = authResponseJson['access'] ?? "";
    final refresh = authResponseJson['refresh'] ?? "";
    await setAuthTokens(access, refresh);
    
    // Extract and set user data
    final userData = authResponseJson['user'] as Map<String, dynamic>;
    await setUserData(userData);
=======
    print('=== SET AUTH RESPONSE DEBUG ===');
    print('Keys in response: ${authResponseJson.keys.toList()}');
    
    // Extract and set tokens - Support both 'access' (SimpleJWT) and 'token' (TokenAuth)
    String scheme = "Bearer";
    String access = "";
    
    if (authResponseJson.containsKey('access')) {
      access = authResponseJson['access'] ?? "";
      scheme = "Bearer";
    } else if (authResponseJson.containsKey('token')) {
      access = authResponseJson['token'] ?? "";
      scheme = "Token";
    }
    
    final refresh = authResponseJson['refresh'] ?? "";
    
    print('Token found: ${access.isNotEmpty}, Scheme: $scheme');
    await setAuthTokens(access, refresh, scheme: scheme);
    
    // Extract and set user data
    if (authResponseJson.containsKey('user')) {
      final userData = authResponseJson['user'] as Map<String, dynamic>;
      await setUserData(userData);
    } else {
      print('Warning: No "user" key in auth response');
      // If the response itself is the user data (some APIs do this)
      if (authResponseJson.containsKey('email') || authResponseJson.containsKey('username')) {
        await setUserData(authResponseJson);
      }
    }
    print('================================');
>>>>>>> phase1task
  }

  // NEW: Method to set business settings (call this after fetching from API)
  void setBusinessSettings({required String agentId, required double credits}) {
    this.agentId = agentId;
    this.credits = credits;
  }

  // NEW: Update credits (useful after operations that consume credits)
  void updateCredits(double newCredits) {
    credits = newCredits;
  }

<<<<<<< HEAD
=======
  // NEW: Set business ID for CRM operations
  Future<void> setBusinessId(String id) async {
    businessId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_businessIdKey, id);
  }

>>>>>>> phase1task
  User? get getUser => user;
  bool get isLoggedIn => _isLoggedIn;
  
  // NEW: Getter for credits
  double get getCredits => credits;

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

  void updateCustomerDetails(String? customerId, Customer updatedCustomer) {
    if (customerId == null || customerId.isEmpty) return;

    final index = allCustomers.indexWhere((customer) => customer.id == customerId);
    if (index != -1) {
      allCustomers[index] = updatedCustomer;
    }
  }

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
  String get getUserId => userId;
<<<<<<< HEAD
=======
  String get getBusinessId => businessId;
>>>>>>> phase1task
  
  // NEW: Getters for tokens
  String get getAccessToken => accessToken;
  String get getRefreshToken => refreshToken;
}