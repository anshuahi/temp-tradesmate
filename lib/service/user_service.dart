import 'package:tradesmate_flutter/api-integration/get-all-calls.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/models/user.dart';
import 'package:tradesmate_flutter/models/technician.dart';
import 'package:tradesmate_flutter/models/estimate.dart';
import 'package:tradesmate_flutter/models/invoice.dart';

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
  Map<int, String> customerIds = {}; // mpa to store customer id's
  String agentId = "";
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


