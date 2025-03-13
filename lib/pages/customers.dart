import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/pages/Add_customer.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    List<Customer> customers =
        // getAllCustomers("agent_2d4e9868d2fe3573458a742012")
        //     as List<Customer>;
        UserService().getCustomers;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Customers',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.white : Colors.black,
        ),
        actions: [
          // Add Customer button
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(
                Icons.add,
                color: Colors.white,
                size: 18,
              ),
              label: Text(
                'Add Customer',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddCustomerPage(
                      onCustomerAdded: (Map<String, String> customer) {
                        // Handle customer addition logic here
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: customers.length,
          itemBuilder: (context, index) {
            return _buildCustomerCard(customers[index], context, isDarkMode);
          },
        ),
      ),
    );
  }

  Widget _buildCustomerCard(
    Customer customer,
    BuildContext context,
    bool isDarkMode,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 16),
      color: isDarkMode ? Colors.grey[850] : Colors.white,
      shadowColor: Colors.black26,
      child: ExpansionTile(
        iconColor: isDarkMode ? Colors.white : Colors.black,
        collapsedIconColor: isDarkMode ? Colors.white : Colors.black,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.deepPurpleAccent,
              child: Icon(
                Icons.person,
                color: isDarkMode ? Colors.black : Colors.black45,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              customer.name,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(Icons.phone, customer.phone, isDarkMode),
                _buildDetailRow(Icons.email, customer.email, isDarkMode),
                _buildDetailRow(
                  Icons.location_on,
                  customer.address,
                  isDarkMode,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDarkMode ? Colors.black45 : Colors.black45,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detail,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
