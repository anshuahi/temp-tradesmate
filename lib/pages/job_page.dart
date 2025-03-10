import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/job.dart';
import '../service/user_service.dart';
import 'package:intl/intl.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  _JobsPageState createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  int? expandedIndex;
  String filterOption = 'All';
  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    List<Job> jobs = UserService().getJobs;

    // Filtering logic
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime yesterday = today.subtract(Duration(days: 1));

    jobs = jobs.where((job) {
      DateTime jobDate = DateFormat('yyyy-MM-dd').parse(job.date!);
      if (filterOption == 'Today' && jobDate != today) return false;
      if (filterOption == 'Yesterday' && jobDate != yesterday) return false;
      return true;
    }).toList();

    // Search logic
    String searchText = searchController.text.toLowerCase();
    jobs = jobs.where((job) => job.title!.toLowerCase().contains(searchText)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Jobs',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: DropdownButton<String>(
              value: filterOption,
              icon: Icon(Icons.filter_list, color: isDarkMode ? Colors.white : Colors.black),
              dropdownColor: isDarkMode ? Colors.grey[850] : Colors.white,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              underline: SizedBox(),
              onChanged: (String? newValue) {
                setState(() {
                  filterOption = newValue!;
                });
              },
              items: ['All', 'Today', 'Yesterday'].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: Colors.deepPurpleAccent),
                hintText: 'Search jobs...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDarkMode ? Colors.grey[850] : Colors.grey[200],
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  return _buildJobCard(jobs[index], context, isDarkMode, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobCard(Job job, BuildContext context, bool isDarkMode, int index) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      color: isDarkMode ? Colors.grey[850] : Colors.white,
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(
              child: Text(
                job.title!,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(job.status!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                job.status!,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          job.customer!,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isDarkMode ? Colors.grey[400] : Colors.grey,
          ),
        ),
        trailing: Icon(
          expandedIndex == index ? Icons.expand_less : Icons.expand_more,
          color: Colors.deepPurpleAccent,
        ),
        onExpansionChanged: (isExpanded) {
          setState(() {
            if (isExpanded) {
              expandedIndex = index;
            } else {
              expandedIndex = null;
            }
          });
        },
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(Icons.calendar_today, '', job.date!, isDarkMode),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.location_on, ' ', job.description!, isDarkMode),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, bool isDarkMode) {
    return Row(
      children: [
        Icon(icon, color: Colors.deepPurpleAccent, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label$value',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green;
      case 'IN_PROGRESS':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
