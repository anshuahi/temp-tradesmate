import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/pages/job_page.dart';
import 'package:tradesmate_flutter/pages/add_technician.dart';
import 'package:tradesmate_flutter/models/technician.dart';
import 'package:tradesmate_flutter/api-integration/get-technician-details.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';
import 'package:tradesmate_flutter/pages/Add_customer.dart';

class EditJobPage extends StatefulWidget {
  final Job job;
  final int index;

  const EditJobPage({
    Key? key,
    required this.job,
    required this.index,
  }) : super(key: key);

  @override
  State<EditJobPage> createState() => _EditJobPageState();
}

class _EditJobPageState extends State<EditJobPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _customerController;
  late TextEditingController _assignToController;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;


  bool _isLoadingTechnicians = true;
  bool _isLoadingCustomers = true;
  List<Technician> _technicians = [];
  List<Customer> _customers = [];
  Technician? _selectedTechnicianObj;
  Customer? _selectedCustomer;
  String? _selectedAssignee;

  @override
  void initState() {
    super.initState();

    // initialize controllers with existing job data
    _titleController = TextEditingController(text: widget.job.title);
    _descriptionController = TextEditingController(text: widget.job.description);
    _customerController = TextEditingController(text: widget.job.customer);
    _assignToController = TextEditingController(text: widget.job.assignTo);
    _selectedAssignee = widget.job.assignTo;

    _loadTechnicians();
    _loadCustomers();

    if (widget.job.date.isNotEmpty) {
      try {
        DateTime dateTime = DateTime.parse(widget.job.date);
        _selectedDate = dateTime;
        _selectedTime = TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
      } catch (e) {
        // Handle invalid date format
        _selectedDate = DateTime.now();
        _selectedTime = TimeOfDay.now();
      }
    } else {
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    }
  }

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

          // Find the customer from the job and set it as selected
          if (widget.job.customer.isNotEmpty) {
            for (var customer in _customers) {
              if (customer.name == widget.job.customer) {
                _selectedCustomer = customer;
                break;
              }
            }
          }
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

          // Find the technician from the job and set it as selected
          if (widget.job.assignTo.isNotEmpty && widget.job.assignTo != 'Myself') {
            for (var technician in _technicians) {
              if (technician.name == widget.job.assignTo) {
                _selectedTechnicianObj = technician;
                break;
              }
            }
          }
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
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _customerController.dispose();
    _assignToController.dispose();
    super.dispose();
  }

  // function to pick a date
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data:
          Theme.of(context).brightness == Brightness.dark
              ? ThemeData.dark().copyWith(
            primaryColor: Color(0xFF7B61FF),
            colorScheme: ColorScheme.dark(primary: Color(0xFF7B61FF)),
          )
              : ThemeData.light().copyWith(
            primaryColor: Color(0xFF7B61FF),
            colorScheme: ColorScheme.light(primary: Color(0xFF7B61FF)),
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

  // Function to pick time
  Future<void> _selectTime(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      builder: (BuildContext builder) {
        return Container(
          height: MediaQuery.of(context).copyWith().size.height / 3,
          color: Theme.of(context).brightness == Brightness.dark ?
          Colors.grey[900] : Colors.white,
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
                      style: TextStyle(
                        color: Color(0xFF7B61FF),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Done',
                      style: TextStyle(
                        color: Color(0xFF7B61FF),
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
                      2023, 1, 1,
                      _selectedTime?.hour ?? TimeOfDay.now().hour,
                      (_selectedTime?.minute ?? (TimeOfDay.now().minute ~/ 5) * 5)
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

  // function to update job
  Future<void> _updateJob() async {
    if (_formKey.currentState!.validate() && _selectedTime != null) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        // Create date string with both date and time components
        final DateTime combinedDateTime = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );

        // Use selected assignee value or the text in controller
        String assignTo = _selectedAssignee ?? _assignToController.text;

        final success = await updateJobByIndex(
          widget.index,
          title: _titleController.text,
          description: _descriptionController.text,
          assignTo: assignTo,
          customer: _customerController.text,
          date: combinedDateTime.toIso8601String(),
        );

        if (success) {
          if (!mounted) return;

          // success message and navigate back
          _showSuccessDialog();
        } else {
          if (!mounted) return;

          // error
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update job. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;

        // error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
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

  // success dialog
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Success!",
            style: TextStyle(
              color: Color(0xFF7B61FF),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text("Job updated successfully."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // close dialog

                // Instead of just Navigator.pop(context, true), navigate to JobsPage
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const JobsPage()),
                      (route) => false, // This will remove all previous routes from the stack
                );
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  color: Color(0xFF7B61FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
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

  Widget _buildFormCard({required Widget child, required bool isDarkMode}) {
    return Card(
      color: isDarkMode ? Colors.grey[900] : Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(12.0), child: child),
    );
  }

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


  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isDarkMode = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Color(0xFF7B61FF)),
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
        backgroundColor: const Color(0xFF7B61FF),
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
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
            prefixIcon: Icon(Icons.business, color: const Color(0xFF7B61FF)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          icon: Icon(Icons.arrow_drop_down, color: const Color(0xFF7B61FF)),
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
                      color: const Color(0xFF7B61FF),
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

    // Get customer initials for avatar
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
                  orElse: () => _technicians.isNotEmpty ? _technicians.first : null!,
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

  Widget _buildTechnicianCard(bool isDarkMode) {
    if (_selectedTechnicianObj == null || _selectedAssignee == 'Myself') {
      return _buildFormCard(
        child: _buildAssignToDropdown(isDarkMode),
        isDarkMode: isDarkMode,
      );
    }

    // If a technician is selected, show an expandable card with details
    final mainColor = const Color(0xFF7B61FF);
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

  Widget _buildDateTimeField(bool isDarkMode) {
    return Column(
      children: [
        TextFormField(
          readOnly: true,
          onTap: () => _selectDate(context),
          decoration: InputDecoration(
            labelText: _selectedDate != null
                ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                : 'Select Date',
            prefixIcon: Icon(Icons.calendar_today, color: Color(0xFF7B61FF)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          validator: (value) {
            if (_selectedDate == null) {
              return 'Please select a date';
            }
            return null;
          },
        ),
        SizedBox(height: 12),
        TextFormField(
          readOnly: true,
          onTap: () => _selectTime(context),
          decoration: InputDecoration(
            labelText: _selectedTime != null
                ? _selectedTime!.format(context)
                : 'Select Time',
            prefixIcon: Icon(Icons.access_time, color: Color(0xFF7B61FF)),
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

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text(
          'Edit Job',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Color(0xFF7B61FF),
          ),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        iconTheme: IconThemeData(
          color: isDarkMode ? Color(0xFF7B61FF) : Color(0xFF7B61FF),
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
                  color: Color(0xFF7B61FF),
                  strokeWidth: 2,
                ),
              ),
            ),
          )
              : IconButton(
            icon: const Icon(Icons.check),
            onPressed: _updateJob,
            color: Color(0xFF7B61FF),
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
                    label: 'Job Title',
                    icon: Icons.title,
                    isDarkMode: isDarkMode,
                  ),
                  isDarkMode: isDarkMode,
                ),
                _buildFormCard(
                  child: _buildTextField(
                    controller: _titleController,
                    label: 'Job Title',
                    icon: Icons.title,
                    isDarkMode: isDarkMode,
                  ),
                  isDarkMode: isDarkMode,
                ),
                _buildFormCard(
                  child: _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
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

                // Update Button
                Center(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _updateJob,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF7B61FF),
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
                      'Update Job',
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