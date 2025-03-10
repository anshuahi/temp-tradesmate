import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddNewJobPage extends StatefulWidget {
  const AddNewJobPage({super.key});

  @override
  _AddNewJobPageState createState() => _AddNewJobPageState();
}

class _AddNewJobPageState extends State<AddNewJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedTimeSlot;

  // Dropdown options
  String? _selectedAssignTo;
  String? _selectedCustomer;

  final List<String> _assignToOptions = ['Technician', 'Self'];
  final List<String> _customerOptions = ['Customer 1', 'Customer 2', 'Customer 3'];

  // Predefined Time Slots
  final List<String> _timeSlots = [
    "09:00 AM - 10:00 AM",
    "10:00 AM - 11:00 AM",
    "11:00 AM - 12:00 PM",
    "01:00 PM - 02:00 PM",
    "02:00 PM - 03:00 PM",
    "03:00 PM - 04:00 PM",
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).brightness == Brightness.dark
              ? ThemeData.dark().copyWith(
            primaryColor: Colors.deepPurple,
            colorScheme: const ColorScheme.dark(primary: Colors.deepPurple),
          )
              : ThemeData.light().copyWith(
            primaryColor: Colors.deepPurple,
            colorScheme: const ColorScheme.light(primary: Colors.deepPurple),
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


  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      print("Title: ${_titleController.text}");
      print("Description: ${_descriptionController.text}");
      print(
          "Date: ${_selectedDate != null ? DateFormat('yyyy-MM-dd').format(_selectedDate!) : 'No date selected'}");
      print("Assign To: $_selectedAssignTo");
      print("Customer: $_selectedCustomer");
      print("Time Slot: $_selectedTimeSlot");

      // Navigate to the next screen or perform other actions
    }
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
          IconButton(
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
                _buildTextField(
                  controller: _titleController,
                  label: 'Enter Title',
                  icon: Icons.title,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Add Description',
                  icon: Icons.description,
                  maxLines: 3,
                ),
                const SizedBox(height: 15),

                // Combined Date and Time Slot Box
                _buildDateAndTimeSlotBox(isDarkMode),
                const SizedBox(height: 15),

                // Assign To Dropdown with Icon
                _buildDropdown(
                  label: 'Assign To',
                  icon: Icons.person,
                  options: _assignToOptions,
                  selectedValue: _selectedAssignTo,
                  onChanged: (value) {
                    setState(() {
                      _selectedAssignTo = value;
                    });
                  },
                ),
                const SizedBox(height: 15),

                // Customer Dropdown with Icon
                _buildDropdown(
                  label: 'Customer',
                  icon: Icons.business,
                  options: _customerOptions,
                  selectedValue: _selectedCustomer,
                  onChanged: (value) {
                    setState(() {
                      _selectedCustomer = value;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Submit Button
                Center(
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: isDarkMode ? 10 : 5,
                    ),
                    child: const Text('Submit Job',
                        style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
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

  Widget _buildDateAndTimeSlotBox(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        children: [
          // Date Field
          TextFormField(
            readOnly: true,
            onTap: () => _selectDate(context),
            decoration: InputDecoration(
              labelText: _selectedDate != null
                  ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
                  : 'Select Date',
              prefixIcon:
              Icon(Icons.calendar_today, color: Colors.deepPurpleAccent),
              border: InputBorder.none,
            ),
            validator: (value) {
              if (_selectedDate == null) {
                return 'Please select a date';
              }
              return null;
            },
          ),
          const Divider(height: 1, color: Colors.grey),
          // Time Slot Dropdown
          DropdownButtonFormField<String>(
            value: _selectedTimeSlot,
            decoration: InputDecoration(
              labelText: 'Select Time Slot',
              prefixIcon: Icon(Icons.access_time, color: Colors.deepPurpleAccent),
              border: InputBorder.none,
            ),
            items: _timeSlots.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedTimeSlot = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a time slot';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required List<String> options,
    required String? selectedValue,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: DropdownButtonFormField<String>(
        value: selectedValue,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.deepPurpleAccent),
          border: InputBorder.none,
        ),
        items: options.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select $label';
          }
          return null;
        },
      ),
    );
  }
}