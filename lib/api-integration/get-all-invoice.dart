import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/models/invoice.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

Future<List<Invoice>> getAllInvoices(String agentId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/all?agent_id=$agentId',
  );

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Invoice> invoices =
      (parsedJson['invoices'] as List)
          .map((invoiceJson) => Invoice.fromJson(invoiceJson))
          .toList();
      UserService().setAllInvoices(invoices);
      return invoices;
    } else {
      return List.empty();
    }
  } catch (e) {
    return List.empty();
  }
}

Future<List<Invoice>> getCustomerInvoices(String agentId, String customerId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/customer/$customerId?agent_id=$agentId',
  );

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      List<Invoice> invoices =
      (parsedJson['invoices'] as List)
          .map((invoiceJson) => Invoice.fromJson(invoiceJson))
          .toList();
      return invoices;
    } else {
      return List.empty();
    }
  } catch (e) {
    return List.empty();
  }
}

Future<Invoice?> getInvoiceById(String invoiceId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/$invoiceId',
  );

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> parsedJson = jsonDecode(response.body);
      return Invoice.fromJson(parsedJson['invoice']);
    } else {
      return null;
    }
  } catch (e) {
    return null;
  }
}

Future<Map<String, dynamic>?> addInvoice(Invoice invoice) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/add',
  );

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(invoice.toJson()),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  } catch (e) {
    return null;
  }
}

Future<bool> updateInvoice(String? invoiceId, Invoice updatedInvoice) async {
  if (invoiceId == null || invoiceId.isEmpty) {
    return false;
  }

  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/update/$invoiceId',
  );

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(updatedInvoice.toJson()),
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final invoice = Invoice.fromJson(responseData['invoice']);
      UserService().updateInvoiceDetails(invoiceId, invoice);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

Future<bool> updateInvoiceStatus(String invoiceId, String status) async {
  // Check valid statuses from the MongoDB schema
  if (!['Due', 'Paid', 'Overdue', 'Cancelled'].contains(status)) {
    return false;
  }

  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/status/$invoiceId',
  );

  try {
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final invoice = Invoice.fromJson(responseData['invoice']);
      UserService().updateInvoiceDetails(invoiceId, invoice);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}

Future<bool> deleteInvoiceByIndex(int index) async {
  final invoice = UserService().getInvoices[index];
  final invoiceId = invoice.id;

  if (invoiceId == null || invoiceId.isEmpty) {
    return false;
  }

  return await deleteInvoice(invoiceId);
}

Future<bool> deleteInvoice(String invoiceId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/invoices/delete/$invoiceId',
  );

  try {
    final response = await http.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      UserService().removeInvoice(invoiceId);
      return true;
    } else {
      return false;
    }
  } catch (e) {
    return false;
  }
}