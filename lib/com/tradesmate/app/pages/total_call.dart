import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../components/HomePage.dart';
import '../models/call.dart';
import '../service/user_service.dart';

class TotalCallPage extends StatefulWidget {
  @override
  _TotalCallPageState createState() => _TotalCallPageState();
}

class ModernFilterBottomSheet extends StatefulWidget {
  final bool isDarkMode;
  final Function(List<String>, DateTime?, DateTime?) onApplyFilters;
  final List<String> initialSentiments; // Add initial values

  const ModernFilterBottomSheet({
    Key? key,
    required this.isDarkMode,
    required this.onApplyFilters,
    this.initialSentiments = const [], // Default to empty list
  }) : super(key: key);

  @override
  _ModernFilterBottomSheetState createState() =>
      _ModernFilterBottomSheetState();
}

class _ModernFilterBottomSheetState extends State<ModernFilterBottomSheet> {
  List<String> _selectedSentiments = [];
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedDuration = 'Any';

  final List<String> _durations = [
    'Any',
    'Short (<2m)',
    'Medium (2-5m)',
    'Long (>5m)',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with any passed-in values
    if (widget.initialSentiments.isNotEmpty) {
      _selectedSentiments = List.from(widget.initialSentiments);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.6, // Reduced from 0.7
      minChildSize: 0.4, // Reduced from 0.5
      maxChildSize: 0.9, // Reduced from 0.95
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ), // Reduced from 24
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: EdgeInsets.symmetric(vertical: 10), // Reduced from 12
                width: 36, // Reduced from 40
                height: 4, // Reduced from 5
                decoration: BoxDecoration(
                  color:
                      widget.isDarkMode ? Colors.grey[700] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2), // Reduced from 3
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ), // Reduced padding
                child: Row(
                  children: [
                    Text(
                      'Filter Calls',
                      style: TextStyle(
                        fontSize: 18, // Reduced from 20
                        fontWeight: FontWeight.bold,
                        color:
                            widget.isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 20), // Reduced size
                      padding: EdgeInsets.all(6), // Reduced padding
                      constraints:
                          BoxConstraints(), // Removes minimum constraints
                      onPressed: () => Navigator.pop(context),
                      color:
                          widget.isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                  ],
                ),
              ),

              Divider(),

              // Filter Options
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20,
                  ), // Reduced from 24
                  children: [
                    // Sentiment Filter
                    _buildSectionTitle('Sentiment'),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildSentimentFilter('Positive', Colors.green),
                          SizedBox(width: 8),
                          _buildSentimentFilter('Neutral', Colors.amber),
                          SizedBox(width: 8),
                          _buildSentimentFilter('Negative', Colors.redAccent),
                        ],
                      ),
                    ),

                    SizedBox(height: 20), // Reduced from 24
                    // Date Range
                    _buildSectionTitle('Date Range'),
                    _buildPresetDateChips(),
                    SizedBox(height: 10), // Reduced from 12
                    // Use a Column instead of Row to avoid overflow
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildDatePickerField(
                          context,
                          'Start Date',
                          _startDate,
                          (date) => setState(() => _startDate = date),
                        ),
                        SizedBox(height: 10),
                        _buildDatePickerField(
                          context,
                          'End Date',
                          _endDate,
                          (date) => setState(() => _endDate = date),
                        ),
                      ],
                    ),

                    SizedBox(height: 20), // Reduced from 24
                    // Duration
                    _buildSectionTitle('Call Duration'),
                    SizedBox(
                      height: 36, // Fixed height to avoid overflow
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children:
                            _durations
                                .map(
                                  (duration) => Padding(
                                    padding: EdgeInsets.only(right: 8),
                                    child: _buildDurationChip(duration),
                                  ),
                                )
                                .toList(),
                      ),
                    ),

                    SizedBox(height: 20), // Reduced from 24
                    // Call Type
                    _buildSectionTitle('Call Type'),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCallTypeChip(
                            'Incoming',
                            Icons.call_received_rounded,
                            Colors.green,
                          ),
                          SizedBox(width: 10), // Reduced from 12
                          _buildCallTypeChip(
                            'Outgoing',
                            Icons.call_made_rounded,
                            Colors.blue,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20), // Reduced from 32
                  ],
                ),
              ),

              // Action Buttons
              Container(
                padding: EdgeInsets.all(12), // Reduced from 16
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Color(0xFF262626) : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8, // Reduced from 10
                      offset: Offset(0, -3), // Reduced from (0, -4)
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedSentiments.clear();
                            _startDate = null;
                            _endDate = null;
                            _selectedDuration = 'Any';
                          });
                        },
                        child: Text(
                          'Reset',
                          style: TextStyle(fontSize: 12),
                        ), // Reduced font size
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              widget.isDarkMode ? Colors.white : Colors.black87,
                          side: BorderSide(
                            color:
                                widget.isDarkMode
                                    ? Colors.grey[700]!
                                    : Colors.grey[400]!,
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: 12,
                          ), // Reduced from 16
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              10,
                            ), // Reduced from 12
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12), // Reduced from 16
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          widget.onApplyFilters(
                            _selectedSentiments,
                            _startDate,
                            _endDate,
                          );
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Apply',
                          style: TextStyle(fontSize: 12),
                        ), // Reduced text and font size
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: 12,
                          ), // Reduced from 16
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              10,
                            ), // Reduced from 12
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10), // Reduced from 12
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14, // Reduced from 16
          fontWeight: FontWeight.w600,
          color: widget.isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSentimentFilter(String label, Color color) {
    final isSelected = _selectedSentiments.contains(label);

    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12, // Reduced font size
          color:
              isSelected
                  ? color
                  : widget.isDarkMode
                  ? Colors.white70
                  : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: color.withOpacity(0.2),
      checkmarkColor: color,
      backgroundColor: widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
      padding: EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 0,
      ), // Reduced padding
      visualDensity: VisualDensity.compact, // More compact
      onSelected: (selected) {
        setState(() {
          if (selected) {
            // Clear previous selections for single selection behavior
            _selectedSentiments.clear();
            _selectedSentiments.add(label);
          } else {
            _selectedSentiments.remove(label);
          }
        });
      },
    );
  }

  Widget _buildPresetDateChips() {
    final chips = ['Today', 'Last Week', 'Last Month', 'Last 3 Months'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            chips.map((label) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(
                    label,
                    style: TextStyle(fontSize: 12), // Reduced font size
                  ),
                  selected: false,
                  visualDensity: VisualDensity.compact, // More compact
                  onSelected: (selected) {
                    if (selected) {
                      // Apply preset date range
                      setState(() {
                        final now = DateTime.now();
                        _endDate = now;

                        if (label == 'Today') {
                          _startDate = DateTime(now.year, now.month, now.day);
                        } else if (label == 'Last Week') {
                          _startDate = now.subtract(Duration(days: 7));
                        } else if (label == 'Last Month') {
                          _startDate = DateTime(
                            now.year,
                            now.month - 1,
                            now.day,
                          );
                        } else if (label == 'Last 3 Months') {
                          _startDate = DateTime(
                            now.year,
                            now.month - 3,
                            now.day,
                          );
                        }
                      });
                    }
                  },
                  backgroundColor:
                      widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildDatePickerField(
    BuildContext context,
    String label,
    DateTime? selectedDate,
    Function(DateTime) onDateSelected,
  ) {
    final formattedDate =
        selectedDate != null
            ? DateFormat('MMM d, yyyy').format(selectedDate)
            : 'Select';

    return GestureDetector(
      onTap: () async {
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(Duration(days: 1)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: Theme.of(context).primaryColor,
                  onPrimary: Colors.white,
                  surface: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                  onSurface: widget.isDarkMode ? Colors.white : Colors.black87,
                ),
                dialogBackgroundColor:
                    widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
              ),
              child: child!,
            );
          },
        );

        if (pickedDate != null) {
          onDateSelected(pickedDate);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ), // Reduced padding
        decoration: BoxDecoration(
          color: widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
          borderRadius: BorderRadius.circular(10), // Reduced from 12
          border: Border.all(
            color:
                selectedDate != null
                    ? Theme.of(context).primaryColor
                    : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 14, // Reduced from 16
              color:
                  selectedDate != null
                      ? Theme.of(context).primaryColor
                      : widget.isDarkMode
                      ? Colors.white60
                      : Colors.grey[700],
            ),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10, // Reduced from 12
                    color:
                        widget.isDarkMode ? Colors.white60 : Colors.grey[700],
                  ),
                ),
                SizedBox(height: 2), // Reduced from 4
                Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: 12, // Reduced font size
                    fontWeight:
                        selectedDate != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                    color:
                        selectedDate != null
                            ? widget.isDarkMode
                                ? Colors.white
                                : Colors.black87
                            : widget.isDarkMode
                            ? Colors.white60
                            : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationChip(String duration) {
    final isSelected = _selectedDuration == duration;

    return ChoiceChip(
      label: Text(
        duration,
        style: TextStyle(
          fontSize: 12, // Reduced font size
          color:
              isSelected
                  ? Theme.of(context).primaryColor
                  : widget.isDarkMode
                  ? Colors.white70
                  : Colors.black87,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedDuration = duration;
          });
        }
      },
      backgroundColor: widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      visualDensity: VisualDensity.compact, // More compact
      padding: EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 0,
      ), // Reduced padding
    );
  }

  Widget _buildCallTypeChip(String label, IconData icon, Color color) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12, // Reduced from 14
            color: widget.isDarkMode ? Colors.white70 : Colors.black87,
          ),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12), // Reduced font size
          ),
        ],
      ),
      selected: false,
      visualDensity: VisualDensity.compact, // More compact
      padding: EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 0,
      ), // Reduced padding
      onSelected: (selected) {
        // Implement selection
      },
      backgroundColor: widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
    );
  }
}

class _TotalCallPageState extends State<TotalCallPage> {
  String _searchQuery = '';
  final AudioPlayer _audioPlayer = AudioPlayer();
  int currentlyPlayingIndex = -1;

  @override
  void initState() {
    super.initState();
    _refreshCalls();
  }

  String _formatTimestamp(String timestamp) {
    try {
      int timeInt = int.parse(timestamp);
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timeInt);
      return DateFormat('h:mm a, MMM d').format(dateTime);
    } catch (e) {
      return timestamp;
    }
  }

  void _togglePlayPause(int index, String url) async {
    if (currentlyPlayingIndex == index) {
      await _audioPlayer.pause();
      setState(() {
        currentlyPlayingIndex = -1;
      });
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
      setState(() {
        currentlyPlayingIndex = index;
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  List<Call> calls = UserService().getAllCall?.calls ?? [];
  String _selectedSentiment = 'All';

  Future<void> _refreshCalls() async {
    setState(() {
      calls = [];
    });

    await UserService().fetchAllCalls();

    setState(() {
      calls = UserService().getAllCall?.calls ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    // Filter calls based on search query and selected sentiment
    var filteredCalls =
        calls.where((call) {
          final matchesSearch =
              _searchQuery.isEmpty ||
              call.fromNumber.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              call.callSummary.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              );

          final matchesSentiment =
              _selectedSentiment == 'All' ||
              call.sentiment == _selectedSentiment;

          return matchesSearch && matchesSentiment;
        }).toList();

    // Calculate stats
    final positiveCount = calls.where((c) => c.sentiment == 'Positive').length;
    final neutralCount = calls.where((c) => c.sentiment == 'Neutral').length;
    final negativeCount = calls.where((c) => c.sentiment == 'Negative').length;
    final totalCount = calls.length;

    return Scaffold(
      backgroundColor: isDarkMode ? Color(0xFF121212) : Color(0xFFF8F9FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              pinned: true,
              floating: true,
              backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
              elevation: 0,
              expandedHeight: 80, // Reduced from 100
              title: Text(
                'Call Insights',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                onPressed:
                    () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => MainScreen()),
                    ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.refresh_rounded, color: theme.primaryColor),
                  onPressed: _refreshCalls,
                ),
                IconButton(
                  icon: Icon(
                    Icons.tune_rounded,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                  onPressed: () => _showFilterBottomSheet(context, isDarkMode),
                ),
              ],
              // Removed flexibleSpace that was causing the title to move with scroll
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search calls',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDarkMode ? Colors.white60 : Colors.black45,
                      size: 20, // Smaller icon
                    ),
                    suffixIcon:
                        _searchQuery.isNotEmpty
                            ? IconButton(
                              icon: Icon(Icons.clear_rounded, size: 20),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                            : null,
                    filled: true,
                    fillColor:
                        isDarkMode ? Color(0xFF2A2A2A) : Color(0xFFF1F3F4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8,
                    ), // Reduced padding
                  ),
                ),
              ),
            ),

            // Filter Chips
            SliverToBoxAdapter(
              child: Container(
                color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', totalCount),
                      SizedBox(width: 8),
                      _buildFilterChip(
                        'Positive',
                        positiveCount,
                        color: Colors.green,
                      ),
                      SizedBox(width: 8),
                      _buildFilterChip(
                        'Neutral',
                        neutralCount,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 8),
                      _buildFilterChip(
                        'Negative',
                        negativeCount,
                        color: Colors.redAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Stats Cards
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overview',
                      style: TextStyle(
                        fontSize: 16, // Reduced font size
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 12),
                    // First row of stat cards
                    Row(
                      children: [
                        _buildSmallStatCard(
                          'Total Calls',
                          totalCount.toString(),
                          Icons.call,
                          theme.primaryColor,
                        ),
                        SizedBox(width: 10),
                        _buildSmallStatCard(
                          'Avg. Duration',
                          '3:24',
                          Icons.timer,
                          Colors.purple,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    // Second row of stat cards
                    Row(
                      children: [
                        _buildSmallStatCard(
                          'Positive',
                          '$positiveCount',
                          Icons.thumb_up_alt_rounded,
                          Colors.green,
                        ),
                        SizedBox(width: 10),
                        _buildSmallStatCard(
                          'Negative',
                          '$negativeCount',
                          Icons.thumb_down_alt_rounded,
                          Colors.redAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Section Title - Recent Calls (Increased Size)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Calls',
                      style: TextStyle(
                        fontSize: 18, // Increased from 16
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    TextButton.icon(
                      icon: Icon(
                        Icons.sort,
                        size: 16, // Increased from 14
                      ),
                      label: Text(
                        'Latest',
                        style: TextStyle(fontSize: 14), // Increased from 12
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: theme.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ), // Increased padding
                      ),
                      onPressed: () {
                        // Sort functionality
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Call List
            filteredCalls.isEmpty
                ? SliverFillRemaining(child: _buildEmptyState(isDarkMode))
                : SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final call = filteredCalls[index];
                    return ModernCallCard(
                      call: call,
                      isPlaying: currentlyPlayingIndex == index,
                      onPlayPause:
                          () => _togglePlayPause(index, call.recordingUrl),
                      formatTimestamp: _formatTimestamp,
                      isDarkMode: isDarkMode,
                    );
                  }, childCount: filteredCalls.length),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int count, {Color? color}) {
    final isSelected = _selectedSentiment == label;
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(
        '$label ($count)',
        style: TextStyle(
          fontSize: 12, // Reduced font size
          color:
              isSelected
                  ? Colors.white
                  : Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: color ?? theme.primaryColor,
      backgroundColor:
          Theme.of(context).brightness == Brightness.dark
              ? Color(0xFF2A2A2A)
              : Color(0xFFF1F3F4),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedSentiment = label;
            // Force refresh to update filtered calls
            _refreshCalls();
          });
        }
      },
      padding: EdgeInsets.symmetric(horizontal: 6), // Reduced padding
      visualDensity: VisualDensity.compact, // More compact chip
    );
  }

  Widget _buildSmallStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 14),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDarkMode ? Colors.white54 : Colors.black54,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(16), // Reduced from 20
            decoration: BoxDecoration(
              color: isDarkMode ? Color(0xFF2A2A2A) : Color(0xFFF1F3F4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.call_missed_outlined,
              size: 36, // Reduced from 48
              color: Theme.of(context).primaryColor.withOpacity(0.7),
            ),
          ),
          SizedBox(height: 20), // Reduced from 24
          Text(
            'No Calls Found',
            style: TextStyle(
              fontSize: 18, // Reduced from 20
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 13, // Reduced from 14
              color: isDarkMode ? Colors.white54 : Colors.black54,
            ),
          ),
          SizedBox(height: 20), // Reduced from 24
          OutlinedButton.icon(
            icon: Icon(Icons.refresh, size: 16), // Reduced icon size
            label: Text(
              'Refresh',
              style: TextStyle(fontSize: 13),
            ), // Reduced font size
            onPressed: _refreshCalls,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ), // Reduced padding
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16), // Reduced from 20
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context, bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => ModernFilterBottomSheet(
            isDarkMode: isDarkMode,
            onApplyFilters: (sentiments, startDate, endDate) {
              // Implement filtering logic
              setState(() {
                if (sentiments.isNotEmpty) {
                  _selectedSentiment =
                      sentiments.first; // Update the selected sentiment
                } else {
                  _selectedSentiment =
                      'All'; // Reset to All if no sentiment is selected
                }
                // You could also store startDate and endDate in state variables if needed
              });
            },
            initialSentiments: [_selectedSentiment], // Pass current selection
          ),
    );
  }
}

class ModernCallCard extends StatefulWidget {
  final Call call;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final String Function(String) formatTimestamp;
  final bool isDarkMode;

  const ModernCallCard({
    Key? key,
    required this.call,
    required this.isPlaying,
    required this.onPlayPause,
    required this.formatTimestamp,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  _ModernCallCardState createState() => _ModernCallCardState();
}

class _ModernCallCardState extends State<ModernCallCard> {
  bool _isExpanded = false;

  Color _getSentimentColor() {
    switch (widget.call.sentiment) {
      case 'Positive':
        return Colors.green;
      case 'Negative':
        return Colors.redAccent;
      case 'Neutral':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  // Helper method to get caller display name based on sentiment
  String _getCallerDisplayName() {
    if (widget.call.sentiment == 'Positive') {
      return 'New Customer';
    } else {
      return 'Unknown Caller';
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentimentColor = _getSentimentColor();
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.fromLTRB(16, 6, 16, 12), // Increased bottom margin
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(18), // Increased from 16
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07), // Slightly stronger shadow
            blurRadius: 10, // Increased from 8
            offset: Offset(0, 4), // Increased from (0, 3)
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(18), // Increased from 16
          child: Padding(
            padding: EdgeInsets.all(14), // Increased from 12
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Call Header
                Row(
                  children: [
                    _buildCallTypeIndicator(sentimentColor),
                    SizedBox(width: 10), // Reduced from 12
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getCallerDisplayName(),
                            style: TextStyle(
                              fontSize: 14, // Reduced from 16
                              fontWeight: FontWeight.w600,
                              color:
                                  widget.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            widget.call.fromNumber,
                            style: TextStyle(
                              fontSize: 12, // Reduced from 13
                              color:
                                  widget.isDarkMode
                                      ? Colors.white60
                                      : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          widget.formatTimestamp(widget.call.startTimestamp),
                          style: TextStyle(
                            fontSize: 11, // Reduced from 12
                            color:
                                widget.isDarkMode
                                    ? Colors.white54
                                    : Colors.black54,
                          ),
                        ),
                        SizedBox(height: 3), // Reduced from 4
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ), // Reduced padding
                          decoration: BoxDecoration(
                            color: sentimentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              10,
                            ), // Reduced from 12
                          ),
                          child: Text(
                            widget.call.sentiment,
                            style: TextStyle(
                              color: sentimentColor,
                              fontSize: 10, // Reduced from 11
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                if (!_isExpanded) ...[
                  SizedBox(height: 12), // Increased from 10
                  Text(
                    widget.call.callSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13, // Increased from 12
                      color:
                          widget.isDarkMode ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ],

                // Expanded Content
                if (_isExpanded) ...[
                  SizedBox(height: 12), // Reduced from 16
                  Divider(
                    color:
                        widget.isDarkMode ? Colors.grey[800] : Colors.grey[200],
                  ),

                  // Summary Section
                  _buildExpandedSection(
                    title: 'Summary',
                    icon: Icons.summarize_rounded,
                    content: widget.call.callSummary,
                  ),

                  // Recording Section
                  _buildRecordingSection(),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.only(top: 12), // Reduced from 16
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildActionButton(
                          icon: Icons.text_snippet_outlined,
                          label: 'Transcript',
                          onTap: () {
                            _showTranscriptBottomSheet(context);
                          },
                        ),
                        SizedBox(width: 10), // Reduced from 12
                        _buildActionButton(
                          icon: Icons.share_outlined,
                          label: 'Share',
                          onTap: () {
                            // Implement share functionality
                          },
                        ),
                        SizedBox(width: 10), // Reduced from 12
                        _buildActionButton(
                          icon: Icons.bookmark_border_outlined,
                          label: 'Save',
                          onTap: () {
                            // Implement save functionality
                          },
                        ),
                      ],
                    ),
                  ),
                ],

                // See More / Less
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 6.0,
                    ), // Reduced from 8.0
                    child: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: widget.isDarkMode ? Colors.white54 : Colors.grey,
                      size: 18, // Reduced from 20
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

  Widget _buildCallTypeIndicator(Color color) {
    final sentimentIcon =
        widget.call.sentiment == 'Positive'
            ? Icons.sentiment_satisfied_alt_rounded
            : widget.call.sentiment == 'Negative'
            ? Icons.sentiment_dissatisfied_rounded
            : Icons.sentiment_neutral_rounded;

    return Stack(
      children: [
        Container(
          width: 44, // Increased from 40
          height: 44, // Increased from 40
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            sentimentIcon,
            color: color,
            size: 22, // Increased from 20
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Icon(
              Icons.call_received_rounded,
              color: Colors.blue,
              size: 12, // Increased from 10
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedSection({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8), // Reduced from 12
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 14, // Reduced from 16
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(width: 6), // Reduced from 8
              Text(
                title,
                style: TextStyle(
                  fontSize: 13, // Reduced from 14
                  fontWeight: FontWeight.w600,
                  color: widget.isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 6), // Reduced from 8
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(10), // Reduced from 12
            decoration: BoxDecoration(
              color: widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
              borderRadius: BorderRadius.circular(10), // Reduced from 12
            ),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 12, // Reduced from 14
                color: widget.isDarkMode ? Colors.white70 : Colors.black87,
                height: 1.4, // Reduced from 1.5
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8), // Reduced from 12
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mic_rounded,
                size: 14, // Reduced from 16
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(width: 6), // Reduced from 8
              Text(
                'Recording',
                style: TextStyle(
                  fontSize: 13, // Reduced from 14
                  fontWeight: FontWeight.w600,
                  color: widget.isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 6), // Reduced from 8
          Container(
            decoration: BoxDecoration(
              color: widget.isDarkMode ? Color(0xFF2A2A2A) : Colors.grey[100],
              borderRadius: BorderRadius.circular(10), // Reduced from 12
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10), // Reduced from 12
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onPlayPause,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ), // Reduced padding
                    child: Row(
                      children: [
                        Container(
                          width: 32, // Reduced from 36
                          height: 32, // Reduced from 36
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).primaryColor,
                          ),
                          child: Icon(
                            widget.isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 18, // Reduced from 20
                          ),
                        ),
                        SizedBox(width: 10), // Reduced from 12
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isPlaying
                                    ? 'Playing...'
                                    : 'Voice Recording',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12, // Added reduced font size
                                  color:
                                      widget.isDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                ),
                              ),
                              SizedBox(height: 3), // Reduced from 4
                              LinearProgressIndicator(
                                value: widget.isPlaying ? null : 0,
                                backgroundColor:
                                    widget.isDarkMode
                                        ? Colors.grey[800]
                                        : Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6), // Reduced from 8
                        Text(
                          '3:45',
                          style: TextStyle(
                            color:
                                widget.isDarkMode
                                    ? Colors.white60
                                    : Colors.grey[700],
                            fontSize: 11, // Reduced from 12
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTranscriptBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.6, // Reduced from 0.7
            minChildSize: 0.4, // Reduced from 0.5
            maxChildSize: 0.9, // Reduced from 0.95
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ), // Reduced from 24
                ),
                child: Column(
                  children: [
                    // Handle
                    Container(
                      margin: EdgeInsets.symmetric(
                        vertical: 10,
                      ), // Reduced from 12
                      width: 36, // Reduced from 40
                      height: 4, // Reduced from 5
                      decoration: BoxDecoration(
                        color:
                            widget.isDarkMode
                                ? Colors.grey[700]
                                : Colors.grey[300],
                        borderRadius: BorderRadius.circular(
                          2,
                        ), // Reduced from 3
                      ),
                    ),

                    // Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        0,
                        20,
                        12,
                      ), // Reduced padding
                      child: Row(
                        children: [
                          Icon(
                            Icons.text_snippet_outlined,
                            color: Theme.of(context).primaryColor,
                            size: 18, // Reduced from default
                          ),
                          SizedBox(width: 8), // Reduced from 12
                          Text(
                            'Call Transcript',
                            style: TextStyle(
                              fontSize: 16, // Reduced from 18
                              fontWeight: FontWeight.bold,
                              color:
                                  widget.isDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                            ),
                          ),
                          Spacer(),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 20,
                            ), // Reduced icon size
                            padding: EdgeInsets.all(6), // Reduced padding
                            constraints:
                                BoxConstraints(), // Removes minimum size constraints
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),

                    Divider(),

                    // Transcript Content
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: EdgeInsets.all(20), // Reduced from 24
                        children: [
                          Text(
                            widget.call.transcript,
                            style: TextStyle(
                              height: 1.4, // Reduced from 1.5
                              fontSize: 13, // Reduced from 15
                              color:
                                  widget.isDarkMode
                                      ? Colors.white70
                                      : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Actions
                    Padding(
                      padding: const EdgeInsets.all(12.0), // Reduced from 16.0
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: Icon(
                                Icons.copy_outlined,
                                size: 16,
                              ), // Reduced icon size
                              label: Text(
                                'Copy',
                                style: TextStyle(fontSize: 12),
                              ), // Reduced font size
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical: 10,
                                ), // Reduced from 12
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    10,
                                  ), // Reduced from 12
                                ),
                              ),
                              onPressed: () {
                                // Implement copy functionality
                              },
                            ),
                          ),
                          SizedBox(width: 10), // Reduced from 12
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: Icon(
                                Icons.share_outlined,
                                size: 16,
                              ), // Reduced icon size
                              label: Text(
                                'Share',
                                style: TextStyle(fontSize: 12),
                              ), // Reduced font size
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  vertical: 10,
                                ), // Reduced from 12
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    10,
                                  ), // Reduced from 12
                                ),
                              ),
                              onPressed: () {
                                // Implement share functionality
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10), // Reduced from 12
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ), // Reduced padding
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8), // Reduced from 10
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Theme.of(context).primaryColor,
                size: 16, // Reduced from 20
              ),
            ),
            SizedBox(height: 6), // Reduced from 8
            Text(
              label,
              style: TextStyle(
                fontSize: 11, // Reduced from 12
                color: widget.isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
