import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/models/call.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

import '../components/HomePage.dart';

class TotalCallPage extends StatefulWidget {
  @override
  _TotalCallPageState createState() => _TotalCallPageState();
}

class _TotalCallPageState extends State<TotalCallPage> {
  String _searchQuery = '';
  final AudioPlayer _audioPlayer = AudioPlayer();
  int currentlyPlayingIndex = -1;
  // Filter-related variables
  Set<String> _selectedSentiments = {};
  DateTime? _startDate;
  DateTime? _endDate;

  // Add these to the top of your _TotalCallPageState class with other variables
  final TextEditingController _startDateController = TextEditingController(text: 'From');
  final TextEditingController _endDateController = TextEditingController(text: 'To');

  String _formatTimestamp(String timestamp) {
    // Convert timestamp to readable time format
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
      // If the same recording is playing, pause it
      await _audioPlayer.pause();
      setState(() {
        currentlyPlayingIndex = -1;
      });
    } else {
      // Stop any currently playing audio first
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
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  AllCall? allCalls = UserService().getAllCall;
  List<Call> calls = UserService().getAllCall?.calls ?? [];

  Future<void> _refreshCalls() async {
    UserService().fetchAllCalls();
    setState(() {
      // Get the base call list
      calls = UserService().getAllCall?.calls ?? [];
    });
  }

  // Method to apply all active filters
  void _applyFilters() {
    setState(() {
      // Start with all calls
      calls = UserService().getAllCall?.calls ?? [];

      // Filter by sentiment if any are selected
      if (_selectedSentiments.isNotEmpty) {
        calls = calls.where((call) => _selectedSentiments.contains(call.sentiment)).toList();
      }

      // Filter by date range
      if (_startDate != null) {
        calls = calls.where((call) {
          try {
            int timeInt = int.parse(call.startTimestamp);
            DateTime callDate = DateTime.fromMillisecondsSinceEpoch(timeInt);
            return callDate.isAfter(_startDate!) || callDate.isAtSameMomentAs(_startDate!);
          } catch (e) {
            return false;
          }
        }).toList();
      }

      if (_endDate != null) {
        calls = calls.where((call) {
          try {
            int timeInt = int.parse(call.startTimestamp);
            DateTime callDate = DateTime.fromMillisecondsSinceEpoch(timeInt);
            // Add one day to end date to include the entire day
            DateTime endDatePlusOne = _endDate!.add(Duration(days: 1));
            return callDate.isBefore(endDatePlusOne);
          } catch (e) {
            return false;
          }
        }).toList();
      }

      // Apply the search query filter if it exists
      if (_searchQuery.isNotEmpty) {
        calls = calls.where(
              (call) =>
          call.fromNumber.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
              call.callSummary.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ),
        ).toList();
      }
    });

    // Close the bottom sheet after applying filters
    Navigator.pop(context);
  }

  // Reset all filters
  void _resetFilters() {
    setState(() {
      _selectedSentiments = {};
      _startDate = null;
      _endDate = null;
      _searchQuery = '';
      calls = UserService().getAllCall?.calls ?? [];

      // Reset the date controllers
      _startDateController.text = 'From';
      _endDateController.text = 'To';
    });

    // Close the bottom sheet after resetting filters
    Navigator.pop(context);
  }



  @override
  Widget build(BuildContext context) {
    // Filter calls based on search query
    List<Call> filteredCalls = calls;

    if (_searchQuery.isNotEmpty) {
      filteredCalls = calls
          .where(
            (call) =>
        call.fromNumber.toLowerCase().contains(
          _searchQuery.toLowerCase(),
        ) ||
            call.callSummary.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ),
      )
          .toList();
    }

    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'All Calls',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.3,
          ),
        ),
        backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          color: Colors.deepPurpleAccent,
          onPressed: () {
            // Navigate to MainScreen instead of just popping
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainScreen()),
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            margin: EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  calls
                      .where((c) => c.sentiment == 'Positive')
                      .length
                      .toString(),
                  'Positive',
                  Colors.green,
                  Icons.thumb_up_outlined,
                  isDarkMode,
                ),
                _buildStatItem(
                  context,
                  calls
                      .where((c) => c.sentiment == 'Neutral')
                      .length
                      .toString(),
                  'Neutral',
                  Colors.orange,
                  Icons.thumbs_up_down_outlined,
                  isDarkMode,
                ),
                _buildStatItem(
                  context,
                  calls
                      .where((c) => c.sentiment == 'Negative')
                      .length
                      .toString(),
                  'Negative',
                  Colors.red,
                  Icons.thumb_down_outlined,
                  isDarkMode,
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search by number or summary',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
                prefixIcon: Icon(Icons.search, color: Colors.deepPurpleAccent),
                suffixIcon:
                _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.grey[200],
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Call List Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'RECENT CALLS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(width: 8),
                    InkWell(
                      onTap: _refreshCalls,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.refresh,
                          size: 16,
                          color: Colors.deepPurpleAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${filteredCalls.length} calls',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Call List
          Expanded(
            child:
            filteredCalls.isEmpty
                ? _buildEmptyState(isDarkMode)
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredCalls.length,
              itemBuilder: (context, index) {
                bool isPlaying = (currentlyPlayingIndex == index);
                final call = filteredCalls[index];
                return CallEntry(
                  name: call.fromNumber,
                  number: call.fromNumber,
                  time: _formatTimestamp(call.startTimestamp),
                  sentiment: call.sentiment,
                  summary: call.callSummary,
                  recordingUrl: call.recordingUrl,
                  transcript: call.transcript,
                  isDarkMode: isDarkMode,
                  isPlaying: isPlaying,
                  onPlayPause:
                      () => _togglePlayPause(index, call.recordingUrl),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurpleAccent,
        child: Icon(Icons.filter_list),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) {
              return StatefulBuilder(
                builder: (BuildContext context, StateSetter setModalState) {
                  return _buildFilterSheet(context, isDarkMode, setModalState);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatItem(
      BuildContext context,
      String count,
      String label,
      Color color,
      IconData icon,
      bool isDarkMode,
      ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8), // Reduce from 10 to 8
          decoration: BoxDecoration(
            // ignore: deprecated_member_use
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 16,
          ), // Reduce icon size from default to 16
        ),
        SizedBox(height: 4), // Reduce spacing from 8 to 4
        Text(
          count,
          style: TextStyle(
            fontSize: 16, // Reduce from 18 to 16
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11, // Reduce from 12 to 11
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.call_end,
            size: 70,
            color: isDarkMode ? Colors.grey[700] : Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'No calls found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSheet(BuildContext context, bool isDarkMode, StateSetter setModalState) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Calls',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'By Sentiment',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildFilterChip('Positive', Colors.green, isDarkMode, setModalState),
              _buildFilterChip('Neutral', Colors.orange, isDarkMode, setModalState),
              _buildFilterChip('Negative', Colors.red, isDarkMode, setModalState),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'By Date Range',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          _buildDateRangeSelector(isDarkMode, setModalState),
          Spacer(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _resetFilters,
                  child: Text('Reset Filters'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: isDarkMode ? Colors.white : Colors.black87,
                    backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[300],
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _applyFilters,
                  child: Text('Apply Filters'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.deepPurpleAccent,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, Color color, bool isDarkMode, StateSetter setModalState) {
    bool isSelected = _selectedSentiments.contains(label);

    return FilterChip(
      label: Text(label),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDarkMode ? Colors.white : Colors.black87),
      ),
      selected: isSelected,
      onSelected: (selected) {
        // Update main state
        setState(() {
          if (selected) {
            _selectedSentiments.add(label);
          } else {
            _selectedSentiments.remove(label);
          }
        });

        // Also update modal state to refresh UI
        setModalState(() {
          // This triggers a rebuild of just the bottom sheet
        });
      },
      backgroundColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.grey[200],
      selectedColor: color,
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: color.withOpacity(0.5), width: 1),
      ),
    );
  }

  Widget _buildDateRangeSelector(bool isDarkMode, StateSetter setModalState) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _startDate ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(
                        primary: Colors.deepPurpleAccent,
                        onPrimary: Colors.white,
                        surface: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                        onSurface: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  _startDate = picked;
                  _startDateController.text = DateFormat('MMM d, yyyy').format(_startDate!);

                  if (_endDate != null && _endDate!.isBefore(_startDate!)) {
                    _endDate = _startDate;
                    _endDateController.text = DateFormat('MMM d, yyyy').format(_endDate!);
                  }
                });

                // Update modal state to refresh UI
                setModalState(() {});
              }
            },
            child: TextField(
              enabled: false,
              readOnly: true,
              controller: _startDateController,
              decoration: InputDecoration(
                hintText: 'From',
                prefixIcon: Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: Colors.deepPurpleAccent,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.grey[200],
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _endDate ?? DateTime.now(),
                firstDate: _startDate ?? DateTime(2000),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(
                        primary: Colors.deepPurpleAccent,
                        onPrimary: Colors.white,
                        surface: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                        onSurface: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  _endDate = picked;
                  _endDateController.text = DateFormat('MMM d, yyyy').format(_endDate!);
                });

                // Update modal state to refresh UI
                setModalState(() {});
              }
            },
            child: TextField(
              enabled: false,
              readOnly: true,
              controller: _endDateController,
              decoration: InputDecoration(
                hintText: 'To',
                prefixIcon: Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: Colors.deepPurpleAccent,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.grey[200],
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CallEntry extends StatefulWidget {
  final String name;
  final String number;
  final String time;
  final String sentiment;
  final String summary;
  final String recordingUrl;
  final String transcript;
  final bool isDarkMode;
  final bool isPlaying;
  final VoidCallback onPlayPause;

  const CallEntry({
    super.key,
    required this.name,
    required this.number,
    required this.time,
    required this.sentiment,
    required this.summary,
    required this.recordingUrl,
    required this.transcript,
    required this.isDarkMode,
    required this.isPlaying,
    required this.onPlayPause,
  });

  @override
  _CallEntryState createState() => _CallEntryState();
}

class _CallEntryState extends State<CallEntry>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _showTranscript = false;
  bool _isPlaying = false;
  double _currentPosition = 0.0;
  final double _totalDuration = 72.0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color sentimentColor =
    widget.sentiment == 'Positive'
        ? Colors.green
        : widget.sentiment == 'Negative'
        ? Colors.red
        : widget.sentiment == 'Neutral'
        ? Colors.orange
        : Colors.grey;

    IconData sentimentIcon =
    widget.sentiment == 'Positive'
        ? Icons.sentiment_satisfied_alt
        : widget.sentiment == 'Negative'
        ? Icons.sentiment_dissatisfied
        : Icons.sentiment_neutral;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
            children: [
            // Main call info
            InkWell(
            onTap: () {
      setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
      _animationController.forward();
      } else {
      _animationController.reverse();
      _showTranscript = false;
      }
      });
      },
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar or Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: sentimentColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    sentimentIcon,
                    color: sentimentColor,
                    size: 24,
                  ),
                ),
              ),
              SizedBox(width: 16),
              // Call details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name == widget.number
                          ? 'New Customer'
                          : widget.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color:
                        widget.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      widget.number,
                      style: TextStyle(
                        color:
                        widget.isDarkMode
                            ? Colors.white70
                            : Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color:
                          widget.isDarkMode
                              ? Colors.white60
                              : Colors.grey,
                        ),
                        SizedBox(width: 4),
                        Text(
                          widget.time,
                          style: TextStyle(
                            fontSize: 12,
                            color:
                            widget.isDarkMode
                                ? Colors.white60
                                : Colors.grey[600],
                          ),
                        ),
                        SizedBox(width: 12),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: sentimentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.sentiment,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: sentimentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Expand icon
              RotationTransition(
                turns: Tween(
                  begin: 0.0,
                  end: 0.5,
                ).animate(_animationController),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.deepPurpleAccent,
                ),
              ),
            ],
          ),
        ),
      ),

      // Expanded content
      AnimatedCrossFade(
          firstChild: Container(height: 0),
          secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Divider(
              color:
              widget.isDarkMode
              ? Colors.grey[700]
                  : Colors.grey[300],
              ),
              SizedBox(height: 8),

              // Actions section
              Container(
                margin: EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildActionButton(
                      icon: Icons.share,
                      label: 'Share',
                      onTap: () {},
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(width: 16),
                    _buildActionButton(
                      icon: Icons.download,
                      label: 'Download',
                      onTap: () {},
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(width: 16),
                    _buildActionButton(
                      icon: Icons.star_border,
                      label: 'Save',
                      onTap: () {},
                      isDarkMode: widget.isDarkMode,
                    ),
                  ],
                ),
              ),
              // Summary Section
              Row(
                children: [
                  Icon(
                    Icons.summarize,
                    size: 16,
                    color: Colors.deepPurpleAccent,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Summary',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color:
                      widget.isDarkMode
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                  widget.isDarkMode
                      ? Color(0xFF252525)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.summary,
                  style: TextStyle(
                    fontSize: 14,
                    color:
                    widget.isDarkMode ? Colors.white : Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Recording Section
              Row(
                children: [
                  Icon(
                    Icons.mic,
                    size: 16,
                    color: Colors.deepPurpleAccent,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Recording',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color:
                      widget.isDarkMode
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.deepPurpleAccent,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        widget.isPlaying ? Icons.pause : Icons.play_arrow,
                      ),
                      onPressed: widget.onPlayPause,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              // Transcript Section
              InkWell(
                onTap: () {
                  setState(() {
                    _showTranscript = !_showTranscript;
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color:
                    widget.isDarkMode
                        ? Color(0xFF252525)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.text_snippet,
                            size: 16,
                            color: Colors.deepPurpleAccent,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Transcript',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color:
                              widget.isDarkMode
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        _showTranscript
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.deepPurpleAccent,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showTranscript)
          AnimatedContainer(
          duration: Duration(milliseconds: 300),
      margin: EdgeInsets.only(top: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
        widget.isDarkMode
            ? Color(0xFF252525)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      height: 150,
      child: SingleChildScrollView(
        child: Text(
          widget.transcript,
          style: TextStyle(
            fontSize: 14,
            color:
            widget.isDarkMode
                ? Colors.white
                : Colors.black87,
            height: 1.5,
          ),
        ),
      ),
    ),
    SizedBox(height: 8),

                  // Actions section
                  Container(
                    margin: EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildActionButton(
                          icon: Icons.share,
                          label: 'Share',
                          onTap: () {},
                          isDarkMode: widget.isDarkMode,
                        ),
                        SizedBox(width: 16),
                        _buildActionButton(
                          icon: Icons.download,
                          label: 'Download',
                          onTap: () {},
                          isDarkMode: widget.isDarkMode,
                        ),
                        SizedBox(width: 16),
                        _buildActionButton(
                          icon: Icons.star_border,
                          label: 'Save',
                          onTap: () {},
                          isDarkMode: widget.isDarkMode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ),
        crossFadeState:
        _isExpanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        duration: Duration(milliseconds: 300),
      ),
            ],
        ),
      ),
    );
  }

  Widget _buildAudioPlayer() {
    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
            thumbColor: Colors.deepPurpleAccent,
            activeTrackColor: Colors.deepPurpleAccent,
            inactiveTrackColor:
            widget.isDarkMode ? Colors.grey[700] : Colors.grey[300],
          ),
          child: Slider(
            value: _currentPosition,
            min: 0,
            max: _totalDuration,
            onChanged: (value) {
              setState(() {
                _currentPosition = value;
              });
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatTime(_currentPosition),
              style: TextStyle(
                fontSize: 12,
                color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
              ),
            ),
            Row(
              children: [
                IconButton(
                  iconSize: 20,
                  padding: EdgeInsets.all(8),
                  icon: Icon(Icons.replay_10),
                  onPressed: () {
                    setState(() {
                      _currentPosition = (_currentPosition - 10).clamp(
                        0,
                        _totalDuration,
                      );
                    });
                  },
                  color: Colors.deepPurpleAccent,
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.deepPurpleAccent,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      widget.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                    onPressed: widget.onPlayPause,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  iconSize: 20,
                  padding: EdgeInsets.all(8),
                  icon: Icon(Icons.forward_10),
                  onPressed: () {
                    setState(() {
                      _currentPosition = (_currentPosition + 10).clamp(
                        0,
                        _totalDuration,
                      );
                    });
                  },
                  color: Colors.deepPurpleAccent,
                ),
              ],
            ),
            Text(
              _formatTime(_totalDuration),
              style: TextStyle(
                fontSize: 12,
                color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ],
        ),
        // Playback speed control
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     Text(
        //       'Speed: ',
        //       style: TextStyle(
        //         fontSize: 12,
        //         color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
        //       ),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildSpeedChip(String text, bool isSelected) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:
        isSelected
            ? Colors.deepPurpleAccent
            : widget.isDarkMode
            ? Colors.grey[800]
            : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color:
          isSelected
              ? Colors.white
              : widget.isDarkMode
              ? Colors.white70
              : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Function() onTap,
    required bool isDarkMode,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDarkMode ? Color(0xFF252525) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.deepPurpleAccent),
            SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(double seconds) {
    int minutes = (seconds / 60).floor();
    int secs = (seconds % 60).floor();
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}