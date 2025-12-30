// import 'package:flutter/material.dart';
//
// class InvoicePage extends StatefulWidget {
//   const InvoicePage({super.key});
//
//   @override
//   _InvoicePageState createState() => _InvoicePageState();
// }
//
// class _InvoicePageState extends State<InvoicePage> {
//   final List<Map<String, dynamic>> _invoiceItems = [
//     {'item': 'Service Charge', 'price': 200.0},
//     {'item': 'Repair Cost', 'price': 350.0},
//     {'item': 'Additional Fee', 'price': 50.0},
//   ];
//
//   double get totalAmount =>
//       _invoiceItems.fold(0, (sum, item) => sum + item['price']);
//
//   @override
//   Widget build(BuildContext context) {
//     bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       backgroundColor: isDarkMode ? Colors.black : Colors.white,
//       appBar: AppBar(
//         title: const Text(
//           'Invoice',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: isDarkMode ? Colors.black : Colors.white,
//         elevation: 2,
//         iconTheme: IconThemeData(color: Colors.deepPurpleAccent),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Card(
//               color: isDarkMode ? Colors.grey[900] : Colors.deepPurpleAccent,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               elevation: 5,
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Customer: John Doe',
//                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'Invoice #12345',
//                       style: TextStyle(fontSize: 16, color: Colors.white70),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'Date: 26-Feb-2025',
//                       style: TextStyle(fontSize: 16, color: Colors.white70),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _invoiceItems.length,
//                 itemBuilder: (context, index) {
//                   final item = _invoiceItems[index];
//                   return ListTile(
//                     title: Text(
//                       item['item'],
//                       style: const TextStyle(fontSize: 16, color: Colors.deepPurpleAccent),
//                     ),
//                     trailing: Text(
//                       '₹${item['price'].toStringAsFixed(2)}',
//                       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             const Divider(color: Colors.white70),
//             ListTile(
//               title: const Text(
//                 'Total',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//               ),
//               trailing: Text(
//                 '₹${totalAmount.toStringAsFixed(2)}',
//                 style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent),
//               ),
//             ),
//             const SizedBox(height: 20),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   // Implement Download Invoice Functionality
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.deepPurpleAccent,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   elevation: 6,
//                 ),
//                 child: const Text(
//                   'Download Invoice',
//                   style: TextStyle(fontSize: 18, color: Colors.white),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
