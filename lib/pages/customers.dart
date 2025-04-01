import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/pages/Add_customer.dart';
import 'package:tradesmate_flutter/pages/editCustomerPage.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart'; // Import your API file

import '../components/HomePage.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  String _searchQuery = '';
  late List<Customer> customers;
  bool _isLoading = false; // Add loading state

  @override
  void initState() {
    super.initState();
    customers = UserService().getCustomers;
  }

  List<Customer> get filteredCustomers {
    if (_searchQuery.isEmpty) {
      return customers.reversed.toList(); //reversing the list
    } else {
      return customers
          .where(
            (customer) => customer.name.toLowerCase().contains(
          _searchQuery.toLowerCase(),
        ),
      )
          .toList()
          .reversed
          .toList(); // reverse the filtered list
    }
  }

  // Function to navigate to edit customer page
  void _navigateToEditCustomer(Customer customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCustomerPage(customer: customer),
      ),
    ).then((result) {
      // If customer was edited successfully, refresh the list
      if (result == true) {
        setState(() {
          customers = UserService().getCustomers;
        });
      }
    });
  }

  // Add delete customer function
  void _deleteCustomer(int index) async {
    // Show confirmation dialog first
    bool confirmDelete = await _showDeleteConfirmationDialog();

    if (!confirmDelete) return; // User canceled the delete operation

    setState(() {
      _isLoading = true;
    });

    try {
      // Call the API function from get-customer-details.dart
      final success = await deleteCustomerByIndex(index);

      if (success) {
        // Remove the customer from the local list
        setState(() {
          customers.removeAt(index);
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Customer deleted successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete customer'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Add confirmation dialog for delete
  Future<bool> _showDeleteConfirmationDialog() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Confirm Delete',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this customer? This action cannot be undone.',
          style: GoogleFonts.inter(
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ) ?? false; // Return false if dialog is dismissed
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDarkMode ? Colors.black : const Color(0xFFF8F9FE);
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Customers',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          color: isDarkMode ? Colors.white : Colors.black,
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainScreen()),
            );
          }, // Simple back navigation
        ),
      ),
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => AddCustomerPage(
                onCustomerAdded: (Map<String, String> customer) {
                  // Handle customer addition logic here
                },
              ),
            ),
          ).then((_) {
            // Refresh customer list after adding new customer
            setState(() {
              customers = UserService().getCustomers;
            });
          });
        },
        backgroundColor: const Color(0xFF7B61FF),
        elevation: 4,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Customer',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildSearchBar(isDarkMode),
              Expanded(
                child:
                filteredCustomers.isEmpty
                    ? _buildEmptyState(isDarkMode)
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: filteredCustomers.length,
                  itemBuilder: (context, index) {
                    return _buildCustomerCard(
                      filteredCustomers[index],
                      context,
                      isDarkMode,
                      customers.indexOf(filteredCustomers[index]), // Pass the original index for deletion
                    );
                  },
                ),
              ),
            ],
          ),
          // Add loading overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          style: GoogleFonts.inter(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Search customers',
            hintStyle: GoogleFonts.inter(
              color: isDarkMode ? Colors.white54 : Colors.black45,
              fontSize: 14,
            ),
            prefixIcon: Icon(
              LucideIcons.search,
              color: isDarkMode ? Colors.white54 : Colors.black45,
              size: 18,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.users,
            size: 64,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[350],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'No customers yet' : 'No matching customers',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Add your first customer to get started'
                : 'Try a different search term',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(
      Customer customer,
      BuildContext context,
      bool isDarkMode,
      int index, // Add index parameter
      ) {
    final mainColor = const Color(0xFF7B61FF);
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;

    // Get initials for avatar
    final initials =
    customer.name.isNotEmpty
        ? customer.name
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .join('')
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            childrenPadding: EdgeInsets.zero,
            iconColor: isDarkMode ? Colors.white70 : Colors.black87,
            collapsedIconColor: isDarkMode ? Colors.white54 : Colors.black54,
            title: Row(
              children: [
                CircleAvatar(
                  backgroundColor: mainColor,
                  radius: 24,
                  child: Text(
                    initials.length > 2 ? initials.substring(0, 2) : initials,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    customer.name,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 24),
                    _buildDetailRow(
                      LucideIcons.phone,
                      customer.phone,
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      LucideIcons.mail,
                      customer.email,
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      LucideIcons.mapPin,
                      customer.address,
                      isDarkMode,
                    ),
                    // if (customer.notes.isNotEmpty) ...[
                    //   const SizedBox(height: 12),
                    //   _buildDetailRow(
                    //     LucideIcons.fileText,
                    //     customer.notes,
                    //     isDarkMode,
                    //   ),
                    // ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildActionButton(
                          'Call',
                          LucideIcons.phoneCall,
                          mainColor,
                          isDarkMode,
                              () {
                            // Call functionality (you can implement this later)
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildActionButton(
                          'Edit',
                          LucideIcons.edit,
                          mainColor,
                          isDarkMode,
                              () {
                            // Navigate to edit customer page
                            _navigateToEditCustomer(customer);
                          },
                        ),
                        const SizedBox(width: 8),
                        // Add Delete button
                        _buildActionButton(
                          'Delete',
                          LucideIcons.trash2,
                          Colors.red.shade300,
                          isDarkMode,
                              () {
                            // Delete customer
                            _deleteCustomer(index);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF7B61FF), size: 16),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            detail,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
      String label,
      IconData icon,
      Color color,
      bool isDarkMode,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}