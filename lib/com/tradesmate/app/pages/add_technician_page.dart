// import 'package:flutter/material.dart';
// import 'package:tradesmate_flutter/models/technician_model.dart';
// import 'package:tradesmate_flutter/service/technician_service.dart';
//
// class AddTechnicianPage extends StatefulWidget {
//   const AddTechnicianPage({super.key});
//
//   @override
//   _AddTechnicianPageState createState() => _AddTechnicianPageState();
// }
//
// class _AddTechnicianPageState extends State<AddTechnicianPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _contactController = TextEditingController();
//   final _specializationController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _addressController = TextEditingController();
//   final _experienceController = TextEditingController();
//   final _hourlyRateController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Add Technician'),
//         backgroundColor: isDarkMode ? Colors.black : Colors.white,
//         elevation: 2,
//         iconTheme: IconThemeData(color: Colors.deepPurple.shade300),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               children: [
//                 _buildTextField(_nameController, 'Name', Icons.person),
//                 _buildTextField(_contactController, 'Contact', Icons.phone, keyboardType: TextInputType.phone),
//                 _buildTextField(_specializationController, 'Specialization', Icons.engineering),
//                 _buildTextField(_emailController, 'Email', Icons.email, keyboardType: TextInputType.emailAddress),
//                 _buildTextField(_addressController, 'Address', Icons.location_on),
//                 _buildTextField(_experienceController, 'Experience (Years)', Icons.timeline, keyboardType: TextInputType.number),
//                 _buildTextField(_hourlyRateController, 'Hourly Rate (\$)', Icons.attach_money, keyboardType: TextInputType.number),
//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                   onPressed: () {
//                     if (_formKey.currentState!.validate()) {
//                       Technician newTechnician = Technician(
//                         id: DateTime.now().millisecondsSinceEpoch.toString(),
//                         name: _nameController.text,
//                         contact: _contactController.text,
//                         specialization: _specializationController.text,
//                         email: _emailController.text,
//                         address: _addressController.text,
//                         experience: int.parse(_experienceController.text),
//                         hourlyRate: double.parse(_hourlyRateController.text),
//                       );
//                       TechnicianService.addTechnician(newTechnician);
//                       Navigator.pop(context); // Return to previous page
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.deepPurple.shade300,
//                     padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
//                   ),
//                   child: const Text('Save Technician', style: TextStyle(color: Colors.white)),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16.0),
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           decoration: InputDecoration(
//             labelText: label,
//             prefixIcon: Icon(icon, color: Colors.deepPurple.shade300),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter $label';
//             }
//             return null;
//           },
//         ),
//       ),
//     );
//   }
// }
