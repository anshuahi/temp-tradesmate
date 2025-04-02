import 'package:flutter/material.dart';
import 'package:tradesmate_flutter/api-integration/get-technician-details.dart';
import 'package:tradesmate_flutter/models/technician.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import '../components/HomePage.dart';

class AddTechnicianPage extends StatefulWidget {
  const AddTechnicianPage({super.key});

  @override
  _AddTechnicianPageState createState() => _AddTechnicianPageState();
}

class _AddTechnicianPageState extends State<AddTechnicianPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _specializationController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _experienceController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _specializationController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _experienceController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _saveTechnician() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (UserService().user?.agent_id != null) {
        Technician newTechnician = Technician(
          name: _nameController.text,
          contact: _contactController.text,
          specialization: _specializationController.text,
          email: _emailController.text,
          address: _addressController.text,
          experience: int.parse(_experienceController.text),
          hourlyRate: double.parse(_hourlyRateController.text),
          agent_id: UserService().user?.agent_id ?? "",
        );

        final success = await TechnicianService.addTechnician(newTechnician);

        setState(() {
          _isSubmitting = false;
        });

        if (success) {
          // Refresh the list of technicians
          String agentId = UserService().user?.agent_id ?? "";
          await TechnicianService.getAllTechnicians(agentId);

          // Show success dialog
          _showSuccessDialog();

          // Navigate back to main screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to add technician. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agent_id not found'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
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
          content: const Text("Technician added successfully."),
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

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Technician'),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        iconTheme: IconThemeData(color: Colors.deepPurple.shade300),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(_nameController, 'Name', Icons.person),
                _buildTextField(_contactController, 'Contact', Icons.phone, keyboardType: TextInputType.phone),
                _buildTextField(_specializationController, 'Specialization', Icons.engineering),
                _buildTextField(_emailController, 'Email', Icons.email, keyboardType: TextInputType.emailAddress),
                _buildTextField(_addressController, 'Address', Icons.location_on),
                _buildTextField(_experienceController, 'Experience (Years)', Icons.timeline, keyboardType: TextInputType.number),
                _buildTextField(_hourlyRateController, 'Hourly Rate (\$)', Icons.attach_money, keyboardType: TextInputType.number),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saveTechnician,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple.shade300,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: const Text('Save Technician', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: Colors.deepPurple.shade300),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter $label';
            }
            if (label == 'Email' && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email address';
            }
            if (label == 'Experience (Years)' && int.tryParse(value) == null) {
              return 'Please enter a valid number';
            }
            if (label == 'Hourly Rate (\$)' && double.tryParse(value) == null) {
              return 'Please enter a valid rate';
            }
            return null;
          },
        ),
      ),
    );
  }
}