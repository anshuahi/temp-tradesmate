import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart'; // Import customer API
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/models/customer.dart'; // Import Customer model
import 'package:tradesmate_flutter/pages/add_technician.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import '../components/HomePage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart'; // Import Lucide icons to match customers page
import 'package:tradesmate_flutter/pages/Add_customer.dart'; // Import AddCustomerPage
import 'package:tradesmate_flutter/api-integration/get-technician-details.dart';
import 'package:tradesmate_flutter/models/technician.dart';

class AddNewJobPage extends StatefulWidget {
  const AddNewJobPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddNewJobPageState createState() => _AddNewJobPageState();
}

class _AddNewJobPageState extends State<AddNewJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignToController = TextEditingController();
  final _customerController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;
  bool _isLoadingCustomers = true;
  bool _isLoadingTechnicians = true;
  List<Technician> _technicians = [];
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  Technician? _selectedTechnicianObj;
  String? _customerId; // Store customer ID separately

  // Assignee selection
  String? _selectedAssignee;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    _loadTechnicians();
  }

  // Load technicians from API
  Future<void> _loadTechnicians() async {
    setState(() {
      _isLoadingTechnicians = true;
    });

    try {
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isNotEmpty) {
        final techniciansList = await TechnicianService.getAllTechnicians(agentId);

        setState(() {
          _technicians = techniciansList;
          _isLoadingTechnicians = false;
        });
      } else {
        print("No agent ID available");
        setState(() {
          _technicians = []; // Ensure it's an empty list, not null
          _isLoadingTechnicians = false;
        });
      }
    } catch (e) {
      print("Error loading technicians: $e");

      // Make sure to set an empty list to prevent null issues
      setState(() {
        _technicians = []; // Always set to empty list, never null
        _isLoadingTechnicians = false;
      });
    }
  }

  // Load customers from API
  Future<void> _loadCustomers() async {
    setState(() {
      _isLoadingCustomers = true;
    });

    try {
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isNotEmpty) {
        final customersList = await getAllCustomers(agentId);
        setState(() {
          _customers = customersList;
          _isLoadingCustomers = false;
        });
      } else {
        setState(() {
          _isLoadingCustomers = false;
        });
      }
    } catch (e) {
      print("Error loading customers: $e");
      setState(() {
        _isLoadingCustomers = false;
      });
    }
  }

  // Navigate to add customer page
  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCustomerPage(
          onCustomerAdded: (Map<String, String> customer) {
            // Handle customer addition logic here
          },
        ),
      ),
    ).then((_) {
      // Refresh customer list after adding new customer
      _loadCustomers();
    });
  }

  // Navigate to add technician page
  void _navigateToAddTechnician() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTechnicianPage(
        ),
      ),
    ).then((_) {
      _loadTechnicians();
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data:
          Theme.of(context).brightness == Brightness.dark
              ? ThemeData.dark().copyWith(
            primaryColor: Colors.deepPurple.shade300,
            colorScheme: ColorScheme.dark(
              primary: Colors.deepPurple.shade300,
            ),
          )
              : ThemeData.light().copyWith(
            primaryColor: Colors.deepPurple.shade300,
            colorScheme: ColorScheme.light(
              primary: Colors.deepPurple.shade300,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      builder: (BuildContext builder) {
        return Container(
          height: MediaQuery.of(context).copyWith().size.height / 3,
          color:
          Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[900]
              : Colors.white,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: Colors.deepPurple.shade300),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.deepPurple.shade300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: DateTime(
                    2023,
                    1,
                    1,
                    _selectedTime?.hour ?? TimeOfDay.now().hour,
                    (_selectedTime?.minute ??
                        (TimeOfDay.now().minute ~/ 5) * 5),
                  ),
                  onDateTimeChanged: (DateTime newDateTime) {
                    setState(() {
                      _selectedTime = TimeOfDay(
                        hour: newDateTime.hour,
                        minute: newDateTime.minute,
                      );
                    });
                  },
                  use24hFormat: false,
                  minuteInterval: 5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _selectedTime != null) {
      // Check if user's agent_id is available
      if (UserService().user?.agent_id != null) {
        setState(() {
          _isSubmitting = true;
        });

        try {
          // Use selected assignee value or the text in controller
          String assignTo = _selectedAssignee ?? _assignToController.text;

          // Use selected customer's name or the text in controller
          String customer = _selectedCustomer?.name ?? _customerController.text;

          // Create job object for API with date and time
          Job job = Job(
            title: _titleController.text,
            description: _descriptionController.text,
            date:
            "${(_selectedDate ?? DateTime.now()).toIso8601String().split('T')[0]}T${_selectedTime != null ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}:00' : '00:00:00'}",
            assignTo: assignTo,
            customer: customer,
            agentId: UserService().user?.agent_id ?? "",
            email: UserService().user!.email,
            status: "SCHEDULED",
            createdAt: DateTime.now().toIso8601String(),
            updatedAt: DateTime.now().toIso8601String(),
          );

          var response = await addJob(job);

          if (response != null) {
            print("add job response ${response.toString()}");

            // Call getAllJobs to refresh the jobs list
            String agentId = UserService().user?.agent_id ?? "";
            await getAllJobs(agentId);

            // Show success popup
            _showSuccessDialog();

            // Navigate to HomePage after successful submission
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainScreen()),
            );
          } else {
            // Show error message if API call fails
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to add job. Please try again.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        } catch (e) {
          print("Error submitting job: $e");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        } finally {
          setState(() {
            _isSubmitting = false;
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agent_id not found'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      // Show error if time is not selected
      if (_selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a time for the job'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Success dialog method
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Success!",
            style: TextStyle(
              color: Colors.deepPurple.shade300,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text("Job added successfully."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                "OK",
                style: TextStyle(
                  color: Colors.deepPurple.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFormCard({required Widget child, required bool isDarkMode}) {
    return Card(
      color: isDarkMode ? Colors.grey[900] : Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(12.0), child: child),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isDarkMode = false,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.deepPurple.shade300),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  // Build "Add Technician" button
  Widget _buildAddTechnicianButton() {
    return ElevatedButton.icon(
      onPressed: _navigateToAddTechnician,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple.shade300,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.add, color: Colors.white, size: 16),
      label: Text(
        'Add Technician',
        style: GoogleFonts.inter(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }

  // Build "Add Customer" button
  Widget _buildAddCustomerButton() {
    return ElevatedButton.icon(
      onPressed: _navigateToAddCustomer,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple.shade300,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.add, color: Colors.white, size: 16),
      label: Text(
        'Add Customer',
        style: GoogleFonts.inter(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildAssignToDropdown(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Assign To',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
            _buildAddTechnicianButton(),
          ],
        ),
        const SizedBox(height: 12),
        _isLoadingTechnicians
            ? const Center(
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        )
            : DropdownButtonFormField<String>(
          value: _selectedAssignee,
          decoration: InputDecoration(
            hintText: 'Select assignee',
            prefixIcon: Icon(Icons.person, color: Colors.deepPurple.shade300),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          icon: Icon(Icons.arrow_drop_down, color: Colors.deepPurple.shade300),
          elevation: 16,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
          dropdownColor: isDarkMode ? Colors.grey[850] : Colors.white,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select an assignee';
            }
            return null;
          },
          onChanged: (String? newValue) {
            setState(() {
              _selectedAssignee = newValue;
              _assignToController.text = newValue ?? '';

              // Find and store the selected technician object
              if (newValue != null && newValue != 'Myself') {
                _selectedTechnicianObj = _technicians.firstWhere(
                      (tech) => tech.name == newValue,
                );
              } else {
                _selectedTechnicianObj = null;
              }
            });
          },
          items: [
            // Myself option
            DropdownMenuItem<String>(
              value: 'Myself',
              child: Container(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Row(
                  mainAxisSize: MainAxisSize.min, // This is the key fix!
                  children: [
                    Icon(
                      Icons.person_outline,
                      color: Colors.deepPurple.shade300,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    const Text('Myself'),
                  ],
                ),
              ),
            ),
            // Divider when we have technicians
            if (_technicians.isNotEmpty)
              DropdownMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1, thickness: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Technicians:',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.grey[300] : Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            // Dynamic technician items
            ..._technicians.map((Technician technician) {
              return DropdownMenuItem<String>(
                value: technician.name,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // This is the key fix!
                    children: [
                      Icon(
                        Icons.engineering,
                        color: Colors.deepPurple.shade300,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          technician.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }


  // Build customer dropdown (now with the same style as assign to dropdown)
  Widget _buildCustomerDropdown(bool isDarkMode) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
            _buildAddCustomerButton(),
          ],
        ),
        const SizedBox(height: 12),
        _isLoadingCustomers
            ? const Center(
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        )
            : DropdownButtonFormField<String>(
          value: _selectedCustomer?.id,
          decoration: InputDecoration(
            hintText: 'Select customer',
            prefixIcon: Icon(Icons.business, color: Colors.deepPurple.shade300),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          icon: Icon(Icons.arrow_drop_down, color: Colors.deepPurple.shade300),
          elevation: 16,
          isExpanded: true,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
          dropdownColor: isDarkMode ? Colors.grey[850] : Colors.white,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a customer';
            }
            return null;
          },
          onChanged: (String? newValue) {
            setState(() {
              if (newValue != null) {
                // Find the customer with the matching ID
                _selectedCustomer = _customers.firstWhere(
                      (customer) => customer.id == newValue,
                  orElse: () => _customers.first,
                );
                _customerController.text = _selectedCustomer!.name;
              }
            });
          },
          items: [
            // Divider when we have customers
            if (_customers.isNotEmpty)
              DropdownMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Existing Customers:',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.grey[300] : Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            // Customer items
            ..._customers.map((Customer customer) {
              return DropdownMenuItem<String>(
                value: customer.id,
                child: Row(
                  children: [
                    Icon(
                      Icons.business,
                      color: Colors.deepPurple.shade300,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        customer.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  Widget _buildDateTimeField(bool isDarkMode) {
    return Column(
      children: [
        TextFormField(
          readOnly: true,
          onTap: () => _selectDate(context),
          decoration: InputDecoration(
            labelText:
            _selectedDate != null
                ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                : 'Select Date',
            prefixIcon: Icon(
              Icons.calendar_today,
              color: Colors.deepPurple.shade300,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          validator: (value) {
            if (_selectedDate == null) {
              return 'Please select a date';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          readOnly: true,
          onTap: () => _selectTime(context),
          decoration: InputDecoration(
            labelText:
            _selectedTime != null
                ? _selectedTime!.format(context)
                : 'Select Time',
            prefixIcon: Icon(
              Icons.access_time,
              color: Colors.deepPurple.shade300,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          validator: (value) {
            if (_selectedTime == null) {
              return 'Please select a time';
            }
            return null;
          },
        ),
      ],
    );
  }

  // Build detail row for customer info (similar to customers page)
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

  // Build customer card with expandable details
  Widget _buildCustomerCard(bool isDarkMode) {
    if (_selectedCustomer == null) {
      return _buildFormCard(
        child: _buildCustomerDropdown(isDarkMode),
        isDarkMode: isDarkMode,
      );
    }

    // If a customer is selected, show an expandable card with details
    final mainColor = const Color(0xFF7B61FF);
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;

    // Get customer initials for avatar (similar to customers page)
    final initials = _selectedCustomer!.name.isNotEmpty
        ? _selectedCustomer!.name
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
            initiallyExpanded: true,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCustomer!.name,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Customer',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isDarkMode ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.edit, color: mainColor, size: 20),
                  onPressed: () {
                    // Clear selection to allow picking a different customer
                    setState(() {
                      _selectedCustomer = null;
                      _customerId = null;
                      _customerController.text = "";
                    });
                  },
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
                      _selectedCustomer!.phone,
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      LucideIcons.mail,
                      _selectedCustomer!.email,
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      LucideIcons.mapPin,
                      _selectedCustomer!.address,
                      isDarkMode,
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

  // Create a new method to build the technician card with details
  Widget _buildTechnicianCard(bool isDarkMode) {
    if (_selectedTechnicianObj == null || _selectedAssignee == 'Myself') {
      return _buildFormCard(
        child: _buildAssignToDropdown(isDarkMode),
        isDarkMode: isDarkMode,
      );
    }

    // If a technician is selected, show an expandable card with details
    final mainColor = Colors.deepPurple.shade300;
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;

    // Get technician initials for avatar
    final initials = _selectedTechnicianObj!.name.isNotEmpty
        ? _selectedTechnicianObj!.name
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
            initiallyExpanded: true,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedTechnicianObj!.name,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Technician - ${_selectedTechnicianObj!.specialization}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isDarkMode ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.edit, color: mainColor, size: 20),
                  onPressed: () {
                    // Clear selection to allow picking a different technician
                    setState(() {
                      _selectedTechnicianObj = null;
                      _selectedAssignee = null;
                      _assignToController.text = "";
                    });
                  },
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
                      Icons.phone,
                      _selectedTechnicianObj!.contact,
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      Icons.mail,
                      _selectedTechnicianObj!.email,
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      Icons.engineering,
                      'Specialization: ${_selectedTechnicianObj!.specialization}',
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      Icons.attach_money,
                      'Hourly Rate: \$${_selectedTechnicianObj!.hourlyRate.toStringAsFixed(2)}',
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      Icons.timeline,
                      'Experience: ${_selectedTechnicianObj!.experience} years',
                      isDarkMode,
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

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text(
          'Add New Job',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.deepPurple.shade300,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.deepPurple.shade300 : Colors.deepPurple.shade300,
        ),
        actions: [
          _isSubmitting
              ? Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.deepPurple.shade300,
                  strokeWidth: 2,
                ),
              ),
            ),
          )
              : IconButton(
            icon: const Icon(Icons.check),
            onPressed: _submitForm,
            color: Colors.deepPurple.shade300,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer selection at the top
                _isLoadingCustomers
                    ? _buildFormCard(
                  child: const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  isDarkMode: isDarkMode,
                )
                    : _buildCustomerCard(isDarkMode),

                _buildFormCard(
                  child: _buildTextField(
                    controller: _titleController,
                    label: 'Enter Title',
                    icon: Icons.title,
                    isDarkMode: isDarkMode,
                  ),
                  isDarkMode: isDarkMode,
                ),
                _buildFormCard(
                  child: _buildTextField(
                    controller: _descriptionController,
                    label: 'Add Description',
                    icon: Icons.description,
                    maxLines: 5,
                    isDarkMode: isDarkMode,
                  ),
                  isDarkMode: isDarkMode,
                ),
                _buildFormCard(
                  child: _buildDateTimeField(isDarkMode),
                  isDarkMode: isDarkMode,
                ),
                _buildTechnicianCard(isDarkMode),

                const SizedBox(height: 20),

                // Submit Button
                Center(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple.shade300,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: isDarkMode ? 10 : 5,
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child:
                    _isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text(
                      'Submit Job',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}