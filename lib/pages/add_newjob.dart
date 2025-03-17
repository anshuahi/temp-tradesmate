import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

import '../components/HomePage.dart';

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
  // final _emailController = TextEditingController(); // Added email controller
  DateTime? _selectedDate;
  bool _isSubmitting = false;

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
                    primaryColor: Colors.deepPurple,
                    colorScheme: ColorScheme.dark(primary: Colors.deepPurple),
                  )
                  : ThemeData.light().copyWith(
                    primaryColor: Colors.deepPurple,
                    colorScheme: ColorScheme.light(primary: Colors.deepPurple),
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

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Check if user's agent_id is available
      if (UserService().user?.agent_id != null) {
        setState(() {
          _isSubmitting = true;
        });

        try {
          // Create job object for API
          Job job = Job(
            title: _titleController.text,
            description: _descriptionController.text,
            date: (_selectedDate ?? DateTime.now()).toIso8601String(),
            assignTo: _assignToController.text,
            customer: _customerController.text,
            agentId: UserService().user?.agent_id ?? "",
            email: UserService().user!.email, //added agent's email instead
            status: "IN_REVIEW",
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
          title: const Text(
            "Success!",
            style: TextStyle(
              color: Colors.deepPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text("Job added successfully."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  color: Colors.deepPurpleAccent,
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
        prefixIcon: Icon(icon, color: Colors.deepPurpleAccent),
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

  Widget _buildDateField(bool isDarkMode) {
    return TextFormField(
      readOnly: true,
      onTap: () => _selectDate(context),
      decoration: InputDecoration(
        labelText:
            _selectedDate != null
                ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                : 'Select Date',
        prefixIcon: Icon(Icons.calendar_today, color: Colors.deepPurpleAccent),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: (value) {
        if (_selectedDate == null) {
          return 'Please select a date';
        }
        return null;
      },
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
            color: isDarkMode ? Colors.white : Colors.deepPurple,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        iconTheme: IconThemeData(
          color: isDarkMode ? Colors.deepPurple : Colors.deepPurple,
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
                      color: Colors.deepPurple,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              )
              : IconButton(
                icon: const Icon(Icons.check),
                onPressed: _submitForm,
                color: Colors.deepPurple,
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
                  child: _buildDateField(isDarkMode),
                  isDarkMode: isDarkMode,
                ),
                _buildFormCard(
                  child: _buildTextField(
                    controller: _assignToController,
                    label: 'Assign To',
                    icon: Icons.person,
                    isDarkMode: isDarkMode,
                  ),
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
                // _buildFormCard(
                //   child: _buildTextField(
                //     controller: _emailController,
                //     label: 'Email',
                //     icon: Icons.email,
                //     isDarkMode: isDarkMode,
                //   ),
                //   isDarkMode: isDarkMode,
                // ),
                const SizedBox(height: 20),

                // Submit Button
                Center(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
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
