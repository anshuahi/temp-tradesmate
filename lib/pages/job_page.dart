import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/pages/add_newjob.dart'; // Import the Add New Job page

class JobsPage extends StatelessWidget {
  const JobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    // List<Map<String, String>> jobs = [
    // ];

    List<Job> jobs = UserService().getJobs;
    print(jobs);
    print("34567890-098765ER67890");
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
          // Add Job button
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(
                Icons.add,
                color: Colors.white,
                size: 18,
              ),
              label: Text(
                'Add Job',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddNewJobPage()),
                );
              },
            ),
          ),
        ],
      ),
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            return _buildJobCard(jobs[index], context, isDarkMode);
          },
        ),
      ),
    );
  }

  Widget _buildJobCard(Job job, BuildContext context, bool isDarkMode) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      color: isDarkMode ? Colors.grey[850] : Colors.white,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: isDarkMode ? Colors.white : Colors.black,
          collapsedIconColor: isDarkMode ? Colors.white : Colors.black,
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.blueAccent.shade100,
                child: Icon(
                  LucideIcons.briefcase,
                  color: isDarkMode ? Colors.black : Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title!,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    job.status!,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color:
                      job.status == 'COMPLETED'
                          ? Colors.green
                          : job.status == "IN_PROGRESS"
                          ? Colors.orange
                          : Colors.blue,
                    ),
                  ),
                ],
              ),
            ],
          ),
          children: [
            Container(
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(LucideIcons.user, job.customer, isDarkMode),
                  _buildDetailRow(LucideIcons.calendar, job.date, isDarkMode),
                  _buildDetailRow(
                    LucideIcons.mapPin,
                    job.description,
                    isDarkMode,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent.shade100, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detail,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}