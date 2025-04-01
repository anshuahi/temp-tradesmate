import 'package:tradesmate_flutter/api-integration/get-all-calls.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/models/user.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  Map<String, dynamic>? _userData;
  User? user;
  List<Customer> allCustomers = List.empty();
  List<Job> allJobs = List.empty();
  List<Job> upcomingSceduledJobs = List.empty();
  Map<int, String> jobIds = {};   // map to store job id's
  Map<int, String> customerIds = {}; // mpa to store customer id's
  String agentId = "";
  AllCall allCall = AllCall(
    calls: List.empty(),
    totalCalls: 0,
    todaysCalls: 0,
    creditsUsed: 0,
  );
  String baseUrl = //"https://mern-tradesmate-backend.onrender.com/";
    "http://localhost:5001/";
  factory UserService() {
    return _instance;
  }

  fetchAllCalls() {
    getAllCalls(agentId);
  }

  UserService._internal();

  void setUserData(Map<String, dynamic> data) {
    user = User(
      name: data['name'],
      phone: data['phone'],
      agent_id: data['agent_id'],
      email: data['email'],
      credits: data['credit'].toDouble(),
    );
    _userData = data;
  }

  User? get getUser => user;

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

  List<Customer> get getCustomers => allCustomers;
  List<Job> get getJobs => allJobs;
  AllCall? get getAllCall => allCall;

  Map<String, dynamic>? get userData => _userData;

  String get getAgentId => agentId;
}
