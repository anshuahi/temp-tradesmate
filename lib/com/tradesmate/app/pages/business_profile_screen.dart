// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../provider/business_provider.dart';
// import 'business/edit_business_screen.dart';
//
//
// class BusinessProfileScreen extends StatefulWidget {
//   const BusinessProfileScreen({Key? key}) : super(key: key);
//
//   @override
//   State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
// }
//
// class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = Provider.of<BusinessProvider>(context, listen: false);
//       // Force reload to get fresh data
//       provider.reloadBusinesses();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text(
//           'Business Profile',
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: false,
//         actions: [
//           Consumer<BusinessProvider>(
//             builder: (context, provider, _) {
//               if (!provider.canEditBusiness) return const SizedBox.shrink();
//               return IconButton(
//                 icon: const Icon(Icons.edit_outlined, color: Color(0xFF2563EB)),
//                 onPressed: () async {
//                   final result = await Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => const EditBusinessScreen()),
//                   );
//                   if (result == true && mounted) {
//                     // Force reload after edit
//                     await Provider.of<BusinessProvider>(context, listen: false).reloadBusinesses();
//                   }
//                 },
//               );
//             },
//           ),
//         ],
//       ),
//       body: Consumer<BusinessProvider>(
//         builder: (context, provider, child) {
//           if (provider.isLoading) {
//             return const Center(
//               child: CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
//               ),
//             );
//           }
//
//           if (provider.activeBusiness == null) {
//             return _buildNoBusiness(context);
//           }
//
//           final business = provider.activeBusiness!;
//
//           // DEBUG: Print all address fields
//           print('===== ADDRESS DEBUG =====');
//           print('Address Line 1: ${business.addressLine1}');
//           print('Address Line 2: ${business.addressLine2}');
//           print('City: ${business.city}');
//           print('State Code: ${business.stateCode}');
//           print('ZIP Code: ${business.zipCode}');
//           print('Country Code: ${business.countryCode}');
//           print('Full Address: ${business.fullAddress}');
//           print('========================');
//
//           return RefreshIndicator(
//             onRefresh: () async {
//               await provider.reloadBusinesses();
//             },
//             child: SingleChildScrollView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildSection(
//                     title: 'Business Information',
//                     children: [
//                       _buildInfoItem(
//                         icon: Icons.construction_outlined,
//                         label: 'Trade Type',
//                         value: business.tradeTypeLabel,
//                       ),
//                       const SizedBox(height: 16),
//                       _buildInfoItem(
//                         icon: Icons.business_outlined,
//                         label: 'Legal Name',
//                         value: business.legalName ?? 'Not provided',
//                       ),
//                       const SizedBox(height: 16),
//                       _buildInfoItem(
//                         icon: Icons.store_outlined,
//                         label: 'DBA Name',
//                         value: business.dbaName ?? business.displayName ?? business.name ?? 'Not provided',
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 24),
//                   _buildSection(
//                     title: 'Contact Information',
//                     children: [
//                       _buildInfoItem(
//                         icon: Icons.email_outlined,
//                         label: 'Email',
//                         value: business.businessEmail ?? 'Not provided',
//                       ),
//                       const SizedBox(height: 16),
//                       _buildInfoItem(
//                         icon: Icons.phone_outlined,
//                         label: 'Phone',
//                         value: business.businessPhone ?? 'Not provided',
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 24),
//                   _buildSection(
//                     title: 'Address',
//                     children: _buildAddressChildren(business),
//                   ),
//                   const SizedBox(height: 40),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   List<Widget> _buildAddressChildren(business) {
//     final List<Widget> children = [];
//
//     print('Building address children...');
//
//     // Address Line 1
//     if (business.addressLine1 != null && business.addressLine1!.trim().isNotEmpty) {
//       print('Adding Address Line 1: ${business.addressLine1}');
//       children.add(_buildInfoItem(
//         icon: Icons.location_on_outlined,
//         label: 'Street',
//         value: business.addressLine1!,
//       ));
//       children.add(const SizedBox(height: 16));
//     }
//
//     // Address Line 2 (if exists)
//     if (business.addressLine2 != null && business.addressLine2!.trim().isNotEmpty) {
//       print('Adding Address Line 2: ${business.addressLine2}');
//       children.add(_buildInfoItem(
//         icon: Icons.location_on_outlined,
//         label: 'Street Line 2',
//         value: business.addressLine2!,
//       ));
//       children.add(const SizedBox(height: 16));
//     }
//
//     // City and State
//     if (business.city != null && business.city!.trim().isNotEmpty) {
//       String cityStateValue = business.city!;
//       String label = 'City';
//
//       if (business.stateCode != null && business.stateCode!.trim().isNotEmpty) {
//         cityStateValue = '${business.city}, ${business.stateCode}';
//         label = 'City, State';
//       }
//
//       print('Adding City/State: $cityStateValue');
//       children.add(_buildInfoItem(
//         icon: Icons.location_on_outlined,
//         label: label,
//         value: cityStateValue,
//       ));
//       children.add(const SizedBox(height: 16));
//     } else if (business.stateCode != null && business.stateCode!.trim().isNotEmpty) {
//       print('Adding State only: ${business.stateCode}');
//       children.add(_buildInfoItem(
//         icon: Icons.location_on_outlined,
//         label: 'State',
//         value: business.stateCode!,
//       ));
//       children.add(const SizedBox(height: 16));
//     }
//
//     // ZIP Code
//     if (business.zipCode != null && business.zipCode!.trim().isNotEmpty) {
//       print('Adding ZIP Code: ${business.zipCode}');
//       children.add(_buildInfoItem(
//         icon: Icons.location_on_outlined,
//         label: 'ZIP Code',
//         value: business.zipCode!,
//       ));
//       children.add(const SizedBox(height: 16));
//     }
//
//     // Country
//     if (business.countryCode != null && business.countryCode!.trim().isNotEmpty) {
//       print('Adding Country: ${business.countryCode}');
//       children.add(_buildInfoItem(
//         icon: Icons.public_outlined,
//         label: 'Country',
//         value: business.countryCode!,
//       ));
//     } else {
//       // Remove trailing SizedBox
//       if (children.isNotEmpty && children.last is SizedBox) {
//         children.removeLast();
//       }
//     }
//
//     // If no address components, show "Not provided"
//     if (children.isEmpty) {
//       print('No address fields found, showing Not provided');
//       children.add(_buildInfoItem(
//         icon: Icons.location_on_outlined,
//         label: 'Address',
//         value: 'Not provided',
//       ));
//     }
//
//     print('Total address children: ${children.length}');
//     return children;
//   }
//
//   Widget _buildNoBusiness(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.business, size: 64, color: Color(0xFF9CA3AF)),
//           const SizedBox(height: 16),
//           const Text(
//             'No active business selected',
//             style: TextStyle(color: Color(0xFF6B7280)),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF6366F1),
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('Go Back'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSection({required String title, required List<Widget> children}) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w600,
//               color: Colors.black,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Container(
//             width: 40,
//             height: 3,
//             decoration: BoxDecoration(
//               color: const Color(0xFF2563EB),
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//           const SizedBox(height: 20),
//           ...children,
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoItem({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: 40,
//           height: 40,
//           decoration: BoxDecoration(
//             color: const Color(0xFFEFF6FF),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(
//             icon,
//             size: 20,
//             color: const Color(0xFF2563EB),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: const TextStyle(
//                   fontSize: 12,
//                   color: Color(0xFF6B7280),
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontSize: 15,
//                   color: Colors.black,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }