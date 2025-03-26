import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:tradesmate_flutter/models/job.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/pages/add_newjob.dart';
import 'package:tradesmate_flutter/pages/editJobPage.dart';
import 'package:tradesmate_flutter/api-integration/get-jobs.dart';

import '../components/HomePage.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({Key? key}) : super(key: key);

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final List<String> statusOptions = [
    'IN_REVIEW',
    'SCHEDULED',
    'IN_PROGRESS',
    'COMPLETED',
  ];
  late List<Job> jobs;
  String _filterStatus = 'ALL';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    jobs = UserService().getJobs;
  }

  void _updateJobStatus(int index, String newStatus) async {
    // Save the current status in case we need to revert
    final currentStatus = jobs[index].status;

    // Show loading indicator and update UI immediately
    setState(() {
      _isLoading = true;
      jobs[index].status = newStatus;
    });

    try {
      // Call the API function from get-jobs.dart
      final success = await updateJobStatusByIndex(index, newStatus);

      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Job status updated to ${newStatus.replaceAll('_', ' ')}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        // Update failed - revert UI
        setState(() {
          jobs[index].status = currentStatus;
        });

        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update job status'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Error occurred - revert UI
      setState(() {
        jobs[index].status = currentStatus;
      });

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      // Turn off loading indicator
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Delete job function
  void _deleteJob(int index) async {
    // Show confirmation dialog first
    bool confirmDelete = await _showDeleteConfirmationDialog();

    if (!confirmDelete) return; // User canceled the delete operation

    setState(() {
      _isLoading = true;
    });

    try {
      // Call the API function from get-jobs.dart
      final success = await deleteJobByIndex(index);

      if (success) {
        // Remove the job from the local list
        setState(() {
          jobs.removeAt(index);
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job deleted successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete job'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Edit job function
  void _editJob(int index) async {
    // Navigate to the EditJobPage and wait for the result
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditJobPage(
          job: jobs[index],
          index: index,
        ),
      ),
    );

    // If the edit was successful, refresh the jobs list
    if (result == true) {
      setState(() {
        // The job data is already updated in UserService by EditJobPage
        // This setState call just ensures the UI refreshes
        jobs = UserService().getJobs;
      });
    }
  }

  // Show delete confirmation dialog
  Future<bool> _showDeleteConfirmationDialog() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Confirm Delete',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this job? This action cannot be undone.',
          style: GoogleFonts.poppins(
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ) ?? false; // Return false if dialog is dismissed
  }

  void _showStatusDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (BuildContext dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Status',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    letterSpacing: -0.5,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                ...statusOptions.map((status) {
                  return _buildStatusOption(status, index, dialogContext);
                }).toList(),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 24,
                      ),
                      backgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(
                        color: Colors.black45,
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(
      String status,
      int index,
      BuildContext dialogContext,
      ) {
    Map<String, Color> statusColors = {
      'SCHEDULED': const Color(0xFF4A89DC),
      'IN_PROGRESS': const Color(0xFFF6B042),
      'IN_REVIEW': const Color(0xFF7B61FF),
      'COMPLETED': const Color(0xFF37BC9B),
    };

    Color color = statusColors[status] ?? const Color(0xFF4A89DC);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          _updateJobStatus(index, status);
          Navigator.of(dialogContext).pop();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        child: Text(
          status.replaceAll('_', ' '),
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.2,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        // ignore: deprecated_member_use
        border: Border.all(color: color.withOpacity(0.4), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status.replaceAll('_', ' '),
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(width: 3),
          Icon(Icons.edit, size: 10, color: color),
        ],
      ),
    );
  }

  List<Job> get filteredJobs {
    if (_filterStatus == 'ALL') {
      return jobs;
    } else {
      return jobs.where((job) => job.status == _filterStatus).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDarkMode ? Colors.black : const Color(0xFFF8F9FE);

    return Scaffold(
        appBar: AppBar(
          title: Text(
            'Jobs',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          backgroundColor: isDarkMode ? Colors.black : Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            color: isDarkMode ? Colors.white : Colors.black,
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => MainScreen()),
              );
            },
          ),
        ),
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNewJobPage()),
          );
        },
        backgroundColor: const Color(0xFF7B61FF),
        elevation: 4,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Job',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildStatusFilter(isDarkMode),
              Expanded(
                child:
                filteredJobs.isEmpty
                    ? _buildEmptyState(isDarkMode)
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: filteredJobs.length,
                  itemBuilder: (context, index) {
                    return _buildJobCard(
                      filteredJobs[index],
                      context,
                      isDarkMode,
                      jobs.indexOf(filteredJobs[index]),
                    );
                  },
                ),
              ),
            ],
          ),
          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(bool isDarkMode) {
    final textColor = isDarkMode ? Colors.white : Colors.black;

    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip('ALL', textColor, isDarkMode),
          ...statusOptions.map(
                (status) => _buildFilterChip(status, textColor, isDarkMode),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String status, Color textColor, bool isDarkMode) {
    final isSelected = _filterStatus == status;
    final bgColor =
    isSelected
        ? const Color(0xFF7B61FF)
        : isDarkMode
        ? Colors.grey[800]
        : Colors.grey[200];
    final labelColor = isSelected ? Colors.white : textColor;

    return GestureDetector(
      onTap: () {
        setState(() {
          _filterStatus = status;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          status == 'ALL' ? 'All Jobs' : status.replaceAll('_', ' '),
          style: GoogleFonts.poppins(
            color: labelColor,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.clipboardList,
            size: 64,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[350],
          ),
          const SizedBox(height: 16),
          Text(
            'No jobs found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _filterStatus == 'ALL'
                ? 'Add your first job to get started'
                : 'No jobs with this status',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(
      Job job,
      BuildContext context,
      bool isDarkMode,
      int index,
      ) {
    Map<String, Color> statusColors = {
      'SCHEDULED': Colors.blue,
      'IN_PROGRESS': Colors.orange,
      'IN_REVIEW': const Color(0xFF7B61FF),
      'COMPLETED': Colors.green,
    };

    Color statusColor = statusColors[job.status] ?? Colors.blue;
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            childrenPadding: EdgeInsets.zero,
            iconColor: isDarkMode ? Colors.white70 : Colors.black87,
            collapsedIconColor: isDarkMode ? Colors.white54 : Colors.black54,
            title: Row(
              children: [
                CircleAvatar(
                  // ignore: deprecated_member_use
                  backgroundColor: statusColor.withOpacity(0.15),
                  radius: 24,
                  child: Icon(
                    LucideIcons.briefcase,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        job.customer,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            trailing: GestureDetector(
              onTap: () {
                _showStatusDialog(context, index);
              },
              child: _buildStatusChip(job.status, statusColor),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildDetailRow(LucideIcons.calendar, job.date, isDarkMode),
                    const SizedBox(height: 8),
                    _buildDetailRow(
                      LucideIcons.mapPin,
                      job.description,
                      isDarkMode,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildActionButton(
                          'Edit',
                          LucideIcons.edit,
                          const Color(0xFF7B61FF),
                          isDarkMode,
                              () {
                            // Call edit job function
                            _editJob(index);
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildActionButton(
                          'Delete',
                          LucideIcons.trash2,
                          Colors.red.shade300,
                          isDarkMode,
                              () {
                            // Call delete job function
                            _deleteJob(index);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
      String label,
      IconData icon,
      Color color,
      bool isDarkMode,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          // ignore: deprecated_member_use
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          // ignore: deprecated_member_use
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    // Check if this is a date field (we're assuming the date field contains a 'T' character)
    if (icon == LucideIcons.calendar && detail.contains('T')) {
      try {
        // Parse the ISO date string
        final dateTime = DateTime.parse(detail);

        // Format the date and time
        final dateStr = '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';

        // Format time in AM/PM format
        String period = dateTime.hour >= 12 ? 'PM' : 'AM';
        int hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
        final timeStr = '${hour.toString()}:${dateTime.minute.toString().padLeft(2, '0')} $period';

        // Create a row with date and time
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF7B61FF), size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      dateStr,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(LucideIcons.clock, color: const Color(0xFF7B61FF), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    timeStr,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      } catch (e) {
        // If date parsing fails, fall back to the regular display
        print('Error parsing date: $e');
      }
    }

    // Default display for non-date fields or if date parsing fails
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF7B61FF), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            detail,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}