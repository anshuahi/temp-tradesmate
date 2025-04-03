import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Model classes for Estimate and Invoice
class EstimateModel {
  final int id;
  final DateTime date;
  final double amount;
  final String status;

  EstimateModel({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
  });
}

class InvoiceModel {
  final int id;
  final DateTime date;
  final double amount;
  final String status;

  InvoiceModel({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
  });
}

class BillingPage extends StatefulWidget {
  const BillingPage({Key? key}) : super(key: key);

  @override
  _BillingPageState createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  bool isInvoiceSelected = true;

  final List<EstimateModel> estimateData = [
    EstimateModel(id: 101, date: DateTime(2024, 3, 15), amount: 5000, status: 'Pending'),
    EstimateModel(id: 102, date: DateTime(2024, 3, 20), amount: 7500, status: 'Approved'),
    EstimateModel(id: 103, date: DateTime(2024, 3, 25), amount: 3200, status: 'Draft'),
  ];

  final List<InvoiceModel> invoiceData = [
    InvoiceModel(id: 201, date: DateTime(2024, 2, 15), amount: 4500, status: 'Paid'),
    InvoiceModel(id: 202, date: DateTime(2024, 2, 20), amount: 6700, status: 'Overdue'),
    InvoiceModel(id: 203, date: DateTime(2024, 2, 25), amount: 2800, status: 'Pending'),
  ];

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Approved':
        return Colors.green;
      case 'Draft':
        return Colors.grey;
      case 'Paid':
        return Colors.blue;
      case 'Overdue':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  Widget _buildCompactTable(List<dynamic> dataList, String type) {
    return ListView.builder(
      itemCount: dataList.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        final item = dataList[index];
        return Card(
          margin: EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // Header row with ID and Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type == 'Estimates' ? 'Estimate.No: ${item.id}' : 'Invoice.No: ${item.id}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Customer: ', // Hardcoded customer name
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[850],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _getStatusColor(item.status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.status,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),

                // Date and Amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                        SizedBox(width: 4),
                        Text(
                          DateFormat('dd/MM/yyyy').format(item.date),
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.attach_money, size: 14, color: Colors.grey),
                        SizedBox(width: 4),
                        Text(
                          '\$${item.amount.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: Colors.deepPurple.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 10),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size(0, 36),
                      ),
                      icon: Icon(Icons.remove_red_eye, size: 16),
                      label: Text('View'),
                      onPressed: () {},
                    ),
                    SizedBox(width: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size(0, 36),
                      ),
                      icon: Icon(Icons.download, size: 16),
                      label: Text('Get PDF'),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Billing', style: TextStyle(color: Colors.deepPurple.shade300)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.deepPurple.shade300),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // The toggle buttons at the top
            Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: Colors.grey.shade200,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isInvoiceSelected = true;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: isInvoiceSelected
                              ? Colors.deepPurple.shade300
                              : Colors.transparent,
                        ),
                        child: Center(
                          child: Text(
                            'Invoices',
                            style: TextStyle(
                              color: isInvoiceSelected ? Colors.white : Colors.black54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isInvoiceSelected = false;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: !isInvoiceSelected
                              ? Colors.deepPurple.shade300
                              : Colors.transparent,
                        ),
                        child: Center(
                          child: Text(
                            'Estimates',
                            style: TextStyle(
                              color: !isInvoiceSelected ? Colors.white : Colors.black54,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Count and Filter option
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${isInvoiceSelected ? invoiceData.length : estimateData.length} ${isInvoiceSelected ? 'Invoices' : 'Estimates'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.filter_list),
                  onPressed: () {},
                ),
              ],
            ),
            SizedBox(height: 8),

            // Data listing
            Expanded(
              child: _buildCompactTable(
                isInvoiceSelected ? invoiceData : estimateData,
                isInvoiceSelected ? 'Invoices' : 'Estimates',
              ),
            ),
          ],
        ),
      ),
    );
  }
}