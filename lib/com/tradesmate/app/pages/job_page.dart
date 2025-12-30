import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../api-integration/get-jobs.dart';
import '../components/HomePage.dart';
import '../models/job.dart';
import '../service/user_service.dart';
import 'add_newjob.dart';
import 'editJobPage.dart';

class JobsPage extends StatefulWidget {
  final int? initialTabIndex;
  const JobsPage({Key? key, this.initialTabIndex}) : super(key: key);

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = ['Today', 'Pending', 'Completed', 'All'];

  List<Job> jobs = [];
  bool _isLoading = false;
  String _searchQuery = '';
  bool _showSearchBar = false;

  // Date filter
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  bool _isFilterActive = false;

  // View mode
  bool _isListView = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: widget.initialTabIndex ?? 0,
    );
    _tabController.addListener(_handleTabSelection);
    _loadJobs();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatAddress(String address) {
    // Simple formatting for address
    if (address.isEmpty) return 'No address provided';

    // Return the address as a single line
    return address.replaceAll('\n', ', ');
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      setState(() {});
    }
  }

  Future<void> _loadJobs() async {
    setState(() {
      _isLoading = true;
    });

    try {
<<<<<<< HEAD
      // Simulating API call
      await Future.delayed(Duration(milliseconds: 800));
      jobs = UserService().getJobs;
=======
      String agentId = UserService().agentId ?? "";
      if (agentId.isNotEmpty) {
        final jobsList = await getAllJobs(agentId);
        setState(() {
          jobs = jobsList;
        });
      } else {
        setState(() {
          jobs = UserService().getJobs;
        });
      }
>>>>>>> phase1task
    } catch (e) {
      print('Failed to load jobs: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Helper function to get status color
  Color _getStatusColor(String status, bool isDarkMode) {
    switch (status) {
      case 'SCHEDULED':
        return isDarkMode ? const Color(0xFF3A7BF7) : const Color(0xFF2563EB);
      case 'IN_PROGRESS':
        return isDarkMode ? const Color(0xFFFFB020) : const Color(0xFFEA9A3E);
      case 'IN_REVIEW':
        return isDarkMode ? const Color(0xFF9271FF) : const Color(0xFF7B61FF);
      case 'COMPLETED':
        return isDarkMode ? const Color(0xFF1ED760) : const Color(0xFF10B981);
      default:
        return isDarkMode ? Colors.blue.shade700 : Colors.indigo.shade700;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'SCHEDULED':
        return LucideIcons.calendar;
      case 'IN_PROGRESS':
        return LucideIcons.wrench;
      case 'IN_REVIEW':
        return LucideIcons.clipboardCheck;
      case 'COMPLETED':
        return LucideIcons.checkCircle;
      default:
        return LucideIcons.helpCircle;
    }
  }

  String _getJobStatusLabel(String status) {
    switch (status) {
      case 'SCHEDULED':
        return 'Scheduled';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'IN_REVIEW':
        return 'Needs Review';
      case 'COMPLETED':
        return 'Completed';
      default:
        return status.replaceAll('_', ' ');
    }
  }

  void _updateJobStatus(int index, String newStatus) async {
    // First get the actual job from the filtered list
    final Job jobToUpdate = filteredJobs[index];

    // Find this job in the main jobs list
    final int mainListIndex = jobs.indexWhere(
      (job) =>
          job.title == jobToUpdate.title &&
          job.date == jobToUpdate.date &&
          job.customer == jobToUpdate.customer,
    );

    if (mainListIndex == -1) {
      _showErrorSnackBar('Could not find job to update');
      return;
    }

    // Show loading indicator
    setState(() {
      _isLoading = true;
    });

    try {
      // Update the job in the main list
      jobs[mainListIndex].status = newStatus;

      // Update in the UserService
      UserService().getJobs[mainListIndex].status = newStatus;

      // Force a complete UI refresh
      setState(() {
        // This empty setState forces the UI to rebuild
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Job status updated to ${_getJobStatusLabel(newStatus)}',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
          ),
          backgroundColor: Colors.green[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(12),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Show error message
      _showErrorSnackBar('Error updating status: $e');
    } finally {
      // Turn off loading indicator
      setState(() {
        _isLoading = false;
      });
    }

    // Force a tab rebuild after a short delay to ensure UI updates
    Future.delayed(Duration(milliseconds: 300), () {
      setState(() {
        // This forces the filteredJobs to be recalculated
      });
    });
  }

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
        _showSuccessSnackBar('Job deleted successfully');
      } else {
        _showErrorSnackBar('Failed to delete job');
      }
    } catch (e) {
      _showErrorSnackBar('Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _editJob(int index) async {
    // Navigate to the EditJobPage and wait for the result
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditJobPage(job: jobs[index], index: index),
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

  // Show success snackbar
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 14)),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(12),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Show error snackbar
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 14)),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(12),
        duration: Duration(seconds: 3),
      ),
    );
  }

  // Show delete confirmation dialog
  Future<bool> _showDeleteConfirmationDialog() async {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dialogBgColor = isDarkMode ? Color(0xFF2D2D2D) : Colors.white;

    return await showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                backgroundColor: dialogBgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  'Delete Work Order',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                content: Text(
                  'Are you sure you want to delete this work order?',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDarkMode ? Colors.white70 : Colors.black54,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Delete',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
        ) ??
        false; // Return false if dialog is dismissed
  }

  void _showStatusDialog(BuildContext context, int index) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dialogBgColor = isDarkMode ? Color(0xFF2D2D2D) : Colors.white;

    final List<Map<String, dynamic>> statuses = [
      {
        'status': 'IN_REVIEW',
        'label': 'Needs Review',
        'icon': LucideIcons.clipboardCheck,
        'description': 'Job is waiting for review',
      },
      {
        'status': 'SCHEDULED',
        'label': 'Scheduled',
        'icon': LucideIcons.calendar,
        'description': 'Job is scheduled for a future date',
      },
      {
        'status': 'IN_PROGRESS',
        'label': 'In Progress',
        'icon': LucideIcons.wrench,
        'description': 'Work is currently being done',
      },
      {
        'status': 'COMPLETED',
        'label': 'Completed',
        'icon': LucideIcons.checkCircle,
        'description': 'Job has been completed',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: dialogBgColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.fromLTRB(20, 24, 20, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Update Status',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      LucideIcons.x,
                      size: 20,
                      color: isDarkMode ? Colors.white60 : Colors.black45,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      // Force UI refresh when dialog is closed
                      setState(() {});
                    },
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'Select the new status for this work order',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white60 : Colors.black45,
                ),
              ),
              SizedBox(height: 20),
              ...statuses.map((status) {
                Color color = _getStatusColor(status['status'], isDarkMode);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  width: double.infinity,
                  child: InkWell(
                    onTap: () {
                      // Update the job status
                      _updateJobStatus(index, status['status']);
                      Navigator.pop(context);

                      // Force UI refresh after dialog closes
                      Future.delayed(Duration(milliseconds: 300), () {
                        setState(() {});
                        _loadJobs(); // Re-load all jobs to ensure data consistency
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      // Rest of your container code remains the same
                      padding: EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: color.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(status['icon'], size: 18, color: color),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  status['label'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isDarkMode
                                            ? Colors.white
                                            : Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  status['description'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color:
                                        isDarkMode
                                            ? Colors.white60
                                            : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    ).then((_) {
      // This ensures the UI refreshes after the bottom sheet is dismissed
      setState(() {});
    });
  }

  // Show date filter dialog
  void _showDateFilterDialog() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dialogBgColor = isDarkMode ? Color(0xFF2D2D2D) : Colors.white;

    DateTime? tempStartDate = _selectedStartDate;
    DateTime? tempEndDate = _selectedEndDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(
                color: dialogBgColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 24, 20, 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter by Date',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          LucideIcons.x,
                          size: 20,
                          color: isDarkMode ? Colors.white60 : Colors.black45,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Date range options
                  Wrap(
                    spacing: 10,
                    children: [
                      _buildDateFilterChip('Today', isDarkMode, () {
                        setState(() {
                          final now = DateTime.now();
                          tempStartDate = DateTime(
                            now.year,
                            now.month,
                            now.day,
                          );
                          tempEndDate = tempStartDate;
                        });
                      }),
                      _buildDateFilterChip('This Week', isDarkMode, () {
                        setState(() {
                          final now = DateTime.now();
                          // Find the first day of the week (Monday)
                          tempStartDate = now.subtract(
                            Duration(days: now.weekday - 1),
                          );
                          // Find the last day of the week (Sunday)
                          tempEndDate = tempStartDate!.add(Duration(days: 6));
                        });
                      }),
                      _buildDateFilterChip('This Month', isDarkMode, () {
                        setState(() {
                          final now = DateTime.now();
                          tempStartDate = DateTime(now.year, now.month, 1);
                          // Last day of the month
                          tempEndDate = DateTime(now.year, now.month + 1, 0);
                        });
                      }),
                      _buildDateFilterChip('Custom', isDarkMode, () async {
                        // Allow user to pick custom date range
                        final DateTimeRange? picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2025),
                          initialDateRange:
                              tempStartDate != null && tempEndDate != null
                                  ? DateTimeRange(
                                    start: tempStartDate!,
                                    end: tempEndDate!,
                                  )
                                  : null,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Color(0xFF7B61FF),
                                  onPrimary: Colors.white,
                                  surface: dialogBgColor,
                                  onSurface:
                                      isDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                ),
                                dialogBackgroundColor: dialogBgColor,
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (picked != null) {
                          setState(() {
                            tempStartDate = picked.start;
                            tempEndDate = picked.end;
                          });
                        }
                      }),
                    ],
                  ),

                  SizedBox(height: 16),

                  // Date range display
                  if (tempStartDate != null && tempEndDate != null)
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFF7B61FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Color(0xFF7B61FF).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.calendar,
                            size: 18,
                            color: Color(0xFF7B61FF),
                          ),
                          SizedBox(width: 8),
                          Text(
                            tempStartDate == tempEndDate
                                ? DateFormat.yMMMd().format(tempStartDate!)
                                : '${DateFormat.yMMMd().format(tempStartDate!)} - ${DateFormat.yMMMd().format(tempEndDate!)}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF7B61FF),
                            ),
                          ),
                          Spacer(),
                          IconButton(
                            icon: Icon(
                              LucideIcons.x,
                              size: 16,
                              color: Color(0xFF7B61FF),
                            ),
                            constraints: BoxConstraints(),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              setState(() {
                                tempStartDate = null;
                                tempEndDate = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: 24),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Color(0xFF7B61FF)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF7B61FF),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            this.setState(() {
                              _selectedStartDate = tempStartDate;
                              _selectedEndDate = tempEndDate;
                              _isFilterActive =
                                  tempStartDate != null && tempEndDate != null;
                            });
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF7B61FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Apply Filter',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDateFilterChip(
    String label,
    bool isDarkMode,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: EdgeInsets.only(bottom: 8),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDarkMode ? Color(0xFF333333) : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDarkMode ? Colors.white70 : Colors.black87,
          ),
        ),
      ),
    );
  }

  // Format date string to readable format
  String _formatDate(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(Duration(days: 1));
      final yesterday = today.subtract(Duration(days: 1));

      if (dateTime.year == today.year &&
          dateTime.month == today.month &&
          dateTime.day == today.day) {
        return 'Today';
      } else if (dateTime.year == tomorrow.year &&
          dateTime.month == tomorrow.month &&
          dateTime.day == tomorrow.day) {
        return 'Tomorrow';
      } else if (dateTime.year == yesterday.year &&
          dateTime.month == yesterday.month &&
          dateTime.day == yesterday.day) {
        return 'Yesterday';
      } else {
        // Format date based on how far in the future/past it is
        return DateFormat.MMMd().format(dateTime);
      }
    } catch (e) {
      return dateStr;
    }
  }

  // Format time string to readable format
  String _formatTime(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat.jm().format(dateTime);
    } catch (e) {
      return '';
    }
  }

  // Format address to single line

  // Get short customer name (first name + last initial)
  String _getShortCustomerName(String fullName) {
    final parts = fullName.split(' ');
    if (parts.length > 1) {
      return '${parts[0]} ${parts[1][0]}.';
    }
    return fullName;
  }

  List<Job> get filteredJobs {
    List<Job> result = [...jobs];

    // Apply search filter if search query exists
    if (_searchQuery.isNotEmpty) {
      result =
          result
              .where(
                (job) =>
                    job.title.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    job.customer.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    job.description.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ),
              )
              .toList();
    }

    // Apply date filter if active
    if (_isFilterActive &&
        _selectedStartDate != null &&
        _selectedEndDate != null) {
      result =
          result.where((job) {
            final jobDate = DateTime.parse(job.date);
            final startOfDay = DateTime(
              _selectedStartDate!.year,
              _selectedStartDate!.month,
              _selectedStartDate!.day,
            );
            final endOfDay = DateTime(
              _selectedEndDate!.year,
              _selectedEndDate!.month,
              _selectedEndDate!.day,
              23,
              59,
              59,
            );
            return jobDate.isAfter(startOfDay.subtract(Duration(seconds: 1))) &&
                jobDate.isBefore(endOfDay.add(Duration(seconds: 1)));
          }).toList();
    }

    // Apply tab filter
    switch (_tabs[_tabController.index]) {
      case 'Today':
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final tomorrow = today.add(Duration(days: 1));

        result =
            result.where((job) {
              final jobDate = DateTime.parse(job.date);
              return jobDate.isAfter(today.subtract(Duration(seconds: 1))) &&
                  jobDate.isBefore(tomorrow);
            }).toList();
        break;

      case 'Upcoming':
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final tomorrow = today.add(Duration(days: 1));

        result =
            result.where((job) {
              final jobDate = DateTime.parse(job.date);
              return jobDate.isAfter(tomorrow.subtract(Duration(seconds: 1))) &&
                  (job.status == 'SCHEDULED' || job.status == 'IN_REVIEW');
            }).toList();
        break;

      case 'Pending':
        // Only show jobs with 'IN_PROGRESS' or 'SCHEDULED' status
        result =
            result
                .where(
                  (job) =>
                      job.status == 'IN_PROGRESS' || job.status == 'SCHEDULED',
                )
                .toList();
        break;

      case 'Completed':
        result = result.where((job) => job.status == 'COMPLETED').toList();
        break;

      case 'All':
        // No additional filtering
        break;
    }

    // Sort by date (newest first by default)
    result.sort(
      (a, b) => DateTime.parse(a.date).compareTo(DateTime.parse(b.date)),
    );

    return result;
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDarkMode ? Color(0xFF141414) : const Color(0xFFF7F7FA);
    final appBarColor = isDarkMode ? Color(0xFF1A1A1A) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        leadingWidth: 40,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: IconButton(
            icon: Icon(
              LucideIcons.arrowLeft,
              size: 22,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => MainScreen()),
              );
            },
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
        ),
        title:
            _showSearchBar
                ? _buildSearchField()
                : Text(
                  'Work Orders',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
        actions: [
          // Search button
          IconButton(
            icon: Icon(
              _showSearchBar ? LucideIcons.x : LucideIcons.search,
              size: 20,
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
            onPressed: () {
              setState(() {
                _showSearchBar = !_showSearchBar;
                if (!_showSearchBar) {
                  _searchQuery = ''; // Clear search when closing search bar
                }
              });
            },
          ),

          // Toggle view mode button
          IconButton(
            icon: Icon(
              _isListView ? LucideIcons.layoutGrid : LucideIcons.layoutList,
              size: 20,
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
            onPressed: () {
              setState(() {
                _isListView = !_isListView;
              });
            },
          ),

          SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Color(0xFF7B61FF),
          labelColor: Color(0xFF7B61FF),
          unselectedLabelColor: isDarkMode ? Colors.white70 : Colors.black54,
          labelStyle: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body:
          _isLoading
              ? Center(
                child: CircularProgressIndicator(color: Color(0xFF7B61FF)),
              )
              : filteredJobs.isEmpty
              ? _buildEmptyState(isDarkMode)
              : _isListView
              ? _buildListView(isDarkMode)
              : _buildGridView(isDarkMode),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddNewJobPage()),
          );

          if (result == true) {
            _loadJobs();
          }
        },
        backgroundColor: Color(0xFF7B61FF),
        child: Icon(LucideIcons.plus, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchField() {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      autofocus: true,
      style: GoogleFonts.poppins(
        fontSize: 16,
        color: isDarkMode ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: 'Search work orders...',
        hintStyle: GoogleFonts.poppins(
          fontSize: 16,
          color: isDarkMode ? Colors.white38 : Colors.black38,
        ),
        border: InputBorder.none,
      ),
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.clipboardList,
            size: 70,
            color: isDarkMode ? Colors.white30 : Colors.black12,
          ),
          SizedBox(height: 16),
          Text(
            'No work orders found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _isFilterActive
                ? 'Try adjusting your filter'
                : _searchQuery.isNotEmpty
                ? 'Try a different search term'
                : 'Add a new work order to get started',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? Colors.white38 : Colors.black38,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          if (_isFilterActive)
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _selectedStartDate = null;
                  _selectedEndDate = null;
                  _isFilterActive = false;
                });
              },
              icon: Icon(LucideIcons.filterX, size: 18),
              label: Text(
                'Clear Filter',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF7B61FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildListView(bool isDarkMode) {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: filteredJobs.length,
      itemBuilder: (context, index) {
        final job = filteredJobs[index];
        final Color statusColor = _getStatusColor(job.status, isDarkMode);

        // Hardcoded technician name
        final String technicianName = "John Smith";

        return Container(
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isDarkMode ? Color(0xFF1D1D1D) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Job header with status
              Container(
                padding: EdgeInsets.fromLTRB(16, 12, 12, 12),
                decoration: BoxDecoration(
                  color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getStatusIcon(job.status),
                        size: 18,
                        color: statusColor,
                      ),
                    ),
                    SizedBox(width: 12),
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          Text(
                            _getJobStatusLabel(job.status),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(
                        LucideIcons.moreVertical,
                        size: 20,
                        color: isDarkMode ? Colors.white60 : Colors.black45,
                      ),
                      onSelected: (value) {
                        switch (value) {
                          case 'status':
                            _showStatusDialog(context, index);
                            break;
                          case 'edit':
                            _editJob(index);
                            break;
                          case 'delete':
                            _deleteJob(index);
                            break;
                        }
                      },
                      itemBuilder:
                          (context) => [
                            PopupMenuItem(
                              value: 'status',
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.tag,
                                    size: 18,
                                    color:
                                        isDarkMode
                                            ? Colors.white70
                                            : Colors.black54,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Change Status',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color:
                                          isDarkMode
                                              ? Colors.white
                                              : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.edit,
                                    size: 18,
                                    color:
                                        isDarkMode
                                            ? Colors.white70
                                            : Colors.black54,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Edit',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color:
                                          isDarkMode
                                              ? Colors.white
                                              : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.trash,
                                    size: 18,
                                    color: Colors.red[400],
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Delete',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.red[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                    ),
                  ],
                ),
              ),

              // Job details
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer and Date row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Customer info
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                LucideIcons.user,
                                size: 16,
                                color:
                                    isDarkMode
                                        ? Colors.white60
                                        : Colors.black45,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Customer',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDarkMode
                                                ? Colors.white38
                                                : Colors.black38,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      job.customer,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            isDarkMode
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 16),

                        // Date info
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                LucideIcons.calendar,
                                size: 16,
                                color:
                                    isDarkMode
                                        ? Colors.white60
                                        : Colors.black45,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Date',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDarkMode
                                                ? Colors.white38
                                                : Colors.black38,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      '${_formatDate(job.date)} • ${_formatTime(job.date)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            isDarkMode
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12),

                    // Second row with Technician and Location
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Technician info - NEW ADDITION
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                LucideIcons.hammer,
                                size: 16,
                                color:
                                    isDarkMode
                                        ? Colors.white60
                                        : Colors.black45,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Technician',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDarkMode
                                                ? Colors.white38
                                                : Colors.black38,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      technicianName,
                                      // Using hardcoded technician name
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            isDarkMode
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 16),

                        // Location info
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                LucideIcons.mapPin,
                                size: 16,
                                color:
                                    isDarkMode
                                        ? Colors.white60
                                        : Colors.black45,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Location',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDarkMode
                                                ? Colors.white38
                                                : Colors.black38,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'On site', // Simple placeholder text
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            isDarkMode
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    if (job.description.isNotEmpty) ...[
                      SizedBox(height: 12),
                      // Description
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            LucideIcons.fileText,
                            size: 16,
                            color: isDarkMode ? Colors.white60 : Colors.black45,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Description', // Added label for description
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color:
                                        isDarkMode
                                            ? Colors.white38
                                            : Colors.black38,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  job.description,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color:
                                        isDarkMode
                                            ? Colors.white
                                            : Colors.black87,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Updated GridView with Customer Name Added
  Widget _buildGridView(bool isDarkMode) {
    return GridView.builder(
      padding: EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // Changed from 2 to 3 for 3x3 layout
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 0.8, // Adjusted aspect ratio for 3x3 layout
      ),
      itemCount: filteredJobs.length,
      itemBuilder: (context, index) {
        final job = filteredJobs[index];
        final Color statusColor = _getStatusColor(job.status, isDarkMode);

        // Hardcoded technician name
        final String technicianName = "John Smith";

        return GestureDetector(
          onTap: () {
            _editJob(index);
          },
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode ? Color(0xFF1D1D1D) : Colors.white,
              borderRadius: BorderRadius.circular(10), // Reduced from 12
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4, // Reduced from 6
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Job header with status
                Container(
                  padding: EdgeInsets.all(8), // Reduced from 12
                  decoration: BoxDecoration(
                    color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10), // Reduced from 12
                      topRight: Radius.circular(10), // Reduced from 12
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6), // Reduced from 8
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getStatusIcon(job.status),
                          size: 14, // Reduced from 18
                          color: statusColor,
                        ),
                      ),
                      SizedBox(width: 4), // Reduced from 6
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDate(job.date),
                              style: GoogleFonts.poppins(
                                fontSize: 10, // Reduced from 13
                                color:
                                    isDarkMode
                                        ? Colors.white60
                                        : Colors.black54,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _formatTime(job.date),
                              style: GoogleFonts.poppins(
                                fontSize: 9, // Reduced from 14
                                fontWeight: FontWeight.w500,
                                color:
                                    isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Make the popup menu more compact
                      PopupMenuButton<String>(
                        icon: Icon(
                          LucideIcons.moreVertical,
                          size: 14, // Reduced from 16
                          color: isDarkMode ? Colors.white60 : Colors.black45,
                        ),
                        padding: EdgeInsets.zero,
                        onSelected: (value) {
                          switch (value) {
                            case 'status':
                              _showStatusDialog(context, index);
                              break;
                            case 'edit':
                              _editJob(index);
                              break;
                            case 'delete':
                              _deleteJob(index);
                              break;
                          }
                        },
                        itemBuilder:
                            (context) => [
                              PopupMenuItem(
                                value: 'status',
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.tag,
                                      size: 14,
                                      color:
                                          isDarkMode
                                              ? Colors.white70
                                              : Colors.black54,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Change Status',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDarkMode
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.edit,
                                      size: 14,
                                      color:
                                          isDarkMode
                                              ? Colors.white70
                                              : Colors.black54,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Edit',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDarkMode
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.trash,
                                      size: 14,
                                      color: Colors.red[400],
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Delete',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.red[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                      ),
                    ],
                  ),
                ),

                // Job details
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(6), // Reduced from 8
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Job title
                        Text(
                          job.title,
                          style: GoogleFonts.poppins(
                            fontSize: 12, // Reduced from 15
                            fontWeight: FontWeight.w600,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3), // Reduced from 4
                        // Status pill
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ), // Reduced from 6,2
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              3,
                            ), // Reduced from 4
                          ),
                          child: Text(
                            _getJobStatusLabel(job.status),
                            style: GoogleFonts.poppins(
                              fontSize: 9, // Reduced from 12
                              fontWeight: FontWeight.w500,
                              color: statusColor,
                            ),
                          ),
                        ),
                        SizedBox(height: 4), // Reduced from 6
                        // Customer
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.userCircle,
                              size: 11, // Reduced from 14
                              color:
                                  isDarkMode ? Colors.white60 : Colors.black45,
                            ),
                            SizedBox(width: 3), // Reduced from 4
                            Expanded(
                              child: Text(
                                job.customer,
                                style: GoogleFonts.poppins(
                                  fontSize: 10, // Reduced from 13
                                  color:
                                      isDarkMode
                                          ? Colors.white70
                                          : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3), // Reduced from 4
                        // Technician
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.hammer,
                              size: 11, // Reduced from 14
                              color:
                                  isDarkMode ? Colors.white60 : Colors.black45,
                            ),
                            SizedBox(width: 3), // Reduced from 4
                            Expanded(
                              child: Text(
                                technicianName,
                                style: GoogleFonts.poppins(
                                  fontSize: 10, // Reduced from 13
                                  color:
                                      isDarkMode
                                          ? Colors.white70
                                          : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3), // Reduced from 4
                        // Location
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.mapPin,
                              size: 11, // Reduced from 14
                              color:
                                  isDarkMode ? Colors.white60 : Colors.black45,
                            ),
                            SizedBox(width: 3), // Reduced from 4
                            Expanded(
                              child: Text(
                                'On site',
                                style: GoogleFonts.poppins(
                                  fontSize: 10, // Reduced from 13
                                  color:
                                      isDarkMode
                                          ? Colors.white70
                                          : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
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
}
