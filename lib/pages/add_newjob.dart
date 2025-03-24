import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import '../components/HomePage.dart';
import 'package:google_fonts/google_fonts.dart';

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

  // Add list of assignees and selected assignee
  // final List<String> _assigneeOptions = ['Myself', 'James', 'Mike'];
  String? _selectedAssignee;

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

          // Create job object for API with date and time
          Job job = Job(
            title: _titleController.text,
            description: _descriptionController.text,
            date:
                "${(_selectedDate ?? DateTime.now()).toIso8601String().split('T')[0]}T${_selectedTime != null ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}:00' : '00:00:00'}",
            assignTo: assignTo,
            customer: _customerController.text,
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
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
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
      onPressed: () {
        // Placeholder for future functionality
      },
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
            prefixIcon: Icon(Icons.person, color: Colors.deepPurple.shade300),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
            });
          },
          items: [
            DropdownMenuItem<String>(
              value: 'Myself',
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    color: Colors.deepPurple.shade300,
                    size: 18,
                  ),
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
                  Icon(
                    Icons.engineering,
                    color: Colors.deepPurple.shade300,
                    size: 18,
                  ),
                  SizedBox(width: 10),
                  Text('James'),
                ],
              ),
            ),
            DropdownMenuItem<String>(
              value: 'Mike',
              child: Row(
                children: [
                  Icon(
                    Icons.engineering,
                    color: Colors.deepPurple.shade300,
                    size: 18,
                  ),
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
        SizedBox(height: 12),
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
          color:
              isDarkMode
                  ? Colors.deepPurple.shade300
                  : Colors.deepPurple.shade300,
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
