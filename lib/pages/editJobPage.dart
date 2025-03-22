import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/pages/job_page.dart';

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

  // Add list of assignees and selected assignee
  final List<String> _assigneeOptions = ['Myself', 'James', 'Mike'];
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
      onPressed: () {
        // Placeholder for future functionality
      },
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
        DropdownButtonFormField<String>(
          value: _selectedAssignee,
          decoration: InputDecoration(
            hintText: 'Select assignee',
            prefixIcon: Icon(Icons.person, color: Color(0xFF7B61FF)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          icon: Icon(Icons.arrow_drop_down, color: Color(0xFF7B61FF)),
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
            });
          },
          items: [
            DropdownMenuItem<String>(
              value: 'Myself',
              child: Row(
                children: [
                  Icon(Icons.person_outline, color: Color(0xFF7B61FF), size: 18),
                  SizedBox(width: 10),
                  Text('Myself'),
                ],
              ),
            ),
            // Divider item
            DropdownMenuItem<String>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(height: 1, thickness: 1),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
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
            // Technician items
            DropdownMenuItem<String>(
              value: 'James',
              child: Row(
                children: [
                  Icon(Icons.engineering, color: Color(0xFF7B61FF), size: 18),
                  SizedBox(width: 10),
                  Text('James'),
                ],
              ),
            ),
            DropdownMenuItem<String>(
              value: 'Mike',
              child: Row(
                children: [
                  Icon(Icons.engineering, color: Color(0xFF7B61FF), size: 18),
                  SizedBox(width: 10),
                  Text('Mike'),
                ],
              ),
            ),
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
                _buildFormCard(
                  child: _buildAssignToDropdown(isDarkMode),
                  isDarkMode: isDarkMode,
                ),
                _buildFormCard(
                  child: _buildTextField(
                    controller: _customerController,
                    label: 'Customer',
                    icon: Icons.business,
                    isDarkMode: isDarkMode,
                  ),
                  isDarkMode: isDarkMode,
                ),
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