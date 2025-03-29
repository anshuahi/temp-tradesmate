import 'package:flutter/material.dart';

class BillingPage extends StatefulWidget {
  @override
  _BillingPageState createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _invoiceNumberController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  List<Map<String, dynamic>> items = [];
  double totalAmount = 0.0;

  void _addItem() {
    setState(() {
      items.add({
        "name": "",
        "quantity": 1,
        "price": 0.0,
      });
    });
  }

  void _calculateTotal() {
    setState(() {
      totalAmount = items.fold(0, (sum, item) => sum + (item["quantity"] * item["price"]));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Billing Page"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _customerNameController,
              decoration: InputDecoration(labelText: "Customer Name"),
            ),
            TextField(
              controller: _invoiceNumberController,
              decoration: InputDecoration(labelText: "Invoice Number"),
            ),
            TextField(
              controller: _dateController,
              decoration: InputDecoration(labelText: "Date"),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: TextField(
                      decoration: InputDecoration(labelText: "Item Name"),
                      onChanged: (value) {
                        items[index]["name"] = value;
                      },
                    ),
                    subtitle: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(labelText: "Quantity"),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              items[index]["quantity"] = int.tryParse(value) ?? 1;
                              _calculateTotal();
                            },
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(labelText: "Price"),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              items[index]["price"] = double.tryParse(value) ?? 0.0;
                              _calculateTotal();
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Text("Total: \$${totalAmount.toStringAsFixed(2)}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addItem,
              child: Text("Add Item"),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {}, // Implement PDF generation or save functionality
              child: Text("Generate Invoice"),
            ),
          ],
        ),
      ),
    );
  }
}
