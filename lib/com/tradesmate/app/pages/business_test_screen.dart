// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../models/business.dart';
// import '../provider/business_provider.dart';
//
// class BusinessTestScreen extends StatefulWidget {
//   const BusinessTestScreen({Key? key}) : super(key: key);
//
//   @override
//   State<BusinessTestScreen> createState() => _BusinessTestScreenState();
// }
//
// class _BusinessTestScreenState extends State<BusinessTestScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = Provider.of<BusinessProvider>(context, listen: false);
//       if (provider.businesses.isEmpty) {
//         provider.loadBusinesses();
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<BusinessProvider>(
//       builder: (context, provider, _) {
//         final business = provider.activeBusiness;
//
//         return Scaffold(
//           backgroundColor: const Color(0xFFF5F7FA),
//           appBar: AppBar(
//             title: Text(
//               'Business Details',
//               style: GoogleFonts.poppins(
//                 color: Colors.black87,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             backgroundColor: Colors.white,
//             elevation: 0,
//             iconTheme: const IconThemeData(color: Colors.black87),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.refresh),
//                 onPressed: () => provider.reloadBusinesses(),
//               ),
//             ],
//           ),
//           body: provider.isLoading
//               ? const Center(child: CircularProgressIndicator())
//               : provider.error != null
//                   ? Center(child: Text(provider.error!))
//                   : business == null
//                       ? const Center(child: Text("No business selected"))
//                       : SingleChildScrollView(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildSectionTitle('Basic Information'),
//                               _buildInfoCard(business),
//                               const SizedBox(height: 24),
//
//                               _buildSectionTitle('My Role'),
//                               _buildRoleCard(provider),
//                               const SizedBox(height: 24),
//
//                               _buildSectionTitle('Settings Configuration'),
//                               _buildSettingsCard(provider),
//                               const SizedBox(height: 24),
//
//                               _buildSectionTitle('Team Members (${provider.members.length})'),
//                               _buildMembersCard(provider),
//                             ],
//                           ),
//                         ),
//         );
//       },
//     );
//   }
//
//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12, left: 4),
//       child: Text(
//         title,
//         style: GoogleFonts.poppins(
//           fontSize: 16,
//           fontWeight: FontWeight.w600,
//           color: Colors.black87,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoCard(Business business) {
//     return Card(
//       elevation: 0,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             _buildDetailRow(Icons.business, 'Business Name', business.businessName),
//             const Divider(),
//             _buildDetailRow(Icons.category, 'Trade Type', business.tradeTypeLabel),
//             const Divider(),
//             _buildDetailRow(Icons.email, 'Email', business.businessEmail ?? 'Not set'),
//             const Divider(),
//             _buildDetailRow(Icons.phone, 'Phone', business.businessPhone ?? 'Not set'),
//             const Divider(),
//             _buildDetailRow(Icons.location_on, 'Address', business.fullAddress),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildRoleCard(BusinessProvider provider) {
//     final role = provider.currentUserRole?.toUpperCase() ?? 'UNKNOWN';
//     Color roleColor = Colors.grey;
//     if (role == 'OWNER') roleColor = Colors.purple;
//     if (role == 'ADMIN') roleColor = Colors.orange;
//     if (role == 'MEMBER') roleColor = Colors.blue;
//
//     return Card(
//       elevation: 0,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             CircleAvatar(
//               backgroundColor: roleColor.withOpacity(0.1),
//               child: Icon(Icons.badge, color: roleColor),
//             ),
//             const SizedBox(width: 16),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   role,
//                   style: GoogleFonts.poppins(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: roleColor,
//                   ),
//                 ),
//                 Text(
//                   'Current Permissions',
//                   style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
//                 ),
//               ],
//             ),
//             const Spacer(),
//             if (provider.canEditBusiness)
//               Chip(
//                 label: const Text('Admin Access'),
//                 backgroundColor:  Colors.green.withOpacity(0.1),
//                 labelStyle: const TextStyle(color: Colors.green, fontSize: 12),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSettingsCard(BusinessProvider provider) {
//     final settings = provider.settings;
//     if (settings == null) {
//       return Card(
//         elevation: 0,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: const [
//               Icon(Icons.warning_amber_rounded, color: Colors.orange),
//               SizedBox(width: 12),
//               Text('Settings not configured yet'),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return Card(
//       elevation: 0,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             _buildDetailRow(Icons.percent, 'Tax Rate', '${settings.taxRate}%'),
//             const Divider(),
//             _buildDetailRow(Icons.numbers, 'Invoice Prefix', settings.invoiceNumberPrefix),
//             const Divider(),
//             _buildDetailRow(Icons.calendar_today, 'Payment Terms', '${settings.defaultPaymentTerms} Days'),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMembersCard(BusinessProvider provider) {
//     if (provider.members.isEmpty) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: Text('No members found'),
//         ),
//       );
//     }
//
//     return Card(
//       elevation: 0,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: ListView.separated(
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         itemCount: provider.members.length,
//         separatorBuilder: (_, __) => const Divider(height: 1),
//         itemBuilder: (context, index) {
//           final member = provider.members[index];
//           return ListTile(
//             leading: CircleAvatar(
//               backgroundColor: Colors.indigo.withOpacity(0.1),
//               child: Text(
//                 member.displayName.isNotEmpty ? member.displayName[0].toUpperCase() : '?',
//                 style: const TextStyle(color: Colors.indigo),
//               ),
//             ),
//             title: Text(member.displayName),
//             subtitle: Text(member.roleLabel),
//             trailing: member.isActive
//                 ? const Icon(Icons.check_circle, color: Colors.green, size: 16)
//                 : const Icon(Icons.pending, color: Colors.orange, size: 16),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Icon(icon, size: 20, color: Colors.grey[600]),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 Text(
//                   value,
//                   style: GoogleFonts.poppins(
//                     fontSize: 14,
//                     color: Colors.black87,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
