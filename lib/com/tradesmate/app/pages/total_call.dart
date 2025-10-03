import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/HomePage.dart';
import '../models/call.dart';
import '../service/user_service.dart';

class TotalCallPage extends StatefulWidget {
  const TotalCallPage({super.key});

  @override
  _TotalCallPageState createState() => _TotalCallPageState();
}

class ModernFilterBottomSheet extends StatefulWidget {
  final bool isDarkMode;
  final Function(List<String>, DateTime?, DateTime?) onApplyFilters;
  final List<String> initialSentiments;

  const ModernFilterBottomSheet({
    super.key,
    required this.isDarkMode,
    required this.onApplyFilters,
    this.initialSentiments = const [],
  });

  @override
  _ModernFilterBottomSheetState createState() => _ModernFilterBottomSheetState();
}

class _ModernFilterBottomSheetState extends State<ModernFilterBottomSheet> {
  List<String> _selectedSentiments = [];
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedDuration = 'Any';

  final List<String> _durations = ['Any', 'Short (<2m)', 'Medium (2-5m)', 'Long (>5m)'];

  @override
  void initState() {
    super.initState();
    if (widget.initialSentiments.isNotEmpty) {
      _selectedSentiments = List.from(widget.initialSentiments);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: widget.isDarkMode
              ? [Color(0xFF1A1A2E), Color(0xFF16213E)]
              : [Colors.white, Color(0xFFF8FAFC)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.85,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Compact Handle
              Container(
                margin: EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.grey[600] : Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Compact Header
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Filter Calls',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            'Refine your call insights',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: widget.isDarkMode ? Colors.grey[800] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                        color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[700],
                        padding: EdgeInsets.all(6),
                        constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    SizedBox(height: 16),

                    // Compact Sentiment Filter
                    _buildCompactSection(
                      'Sentiment Analysis',
                      Icons.psychology_rounded,
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildCompactSentimentChip('Positive', Color(0xFF10B981), Icons.trending_up_rounded),
                            SizedBox(width: 8),
                            _buildCompactSentimentChip('Neutral', Color(0xFFF59E0B), Icons.trending_flat_rounded),
                            SizedBox(width: 8),
                            _buildCompactSentimentChip('Negative', Color(0xFFEF4444), Icons.trending_down_rounded),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // Compact Date Range
                    _buildCompactSection(
                      'Date Range',
                      Icons.calendar_month_rounded,
                      Column(
                        children: [
                          _buildPresetDateChips(),
                          SizedBox(width: 12),
                          Row(
                            children: [
                              Expanded(child: _buildCompactDateField('Start Date', _startDate, (date) => setState(() => _startDate = date))),
                              SizedBox(width: 12),
                              Expanded(child: _buildCompactDateField('End Date', _endDate, (date) => setState(() => _endDate = date))),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Compact Duration Section
                    _buildCompactSection(
                      'Call Duration',
                      Icons.timer_outlined,
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _durations.map((duration) =>
                              Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: _buildCompactDurationChip(duration),
                              )
                          ).toList(),
                        ),
                      ),
                    ),

                    SizedBox(height: 24),
                  ],
                ),
              ),

              // Compact Action Buttons
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedSentiments.clear();
                              _startDate = null;
                              _endDate = null;
                              _selectedDuration = 'Any';
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: widget.isDarkMode ? Colors.grey[600]! : Colors.grey[300]!, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'Reset All',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            widget.onApplyFilters(_selectedSentiments, _startDate, _endDate);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'Apply Filters',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCompactSection(String title, IconData icon, Widget child) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Color(0xFF1E293B).withOpacity(0.3) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isDarkMode ? Colors.grey[800]! : Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),
              SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildCompactSentimentChip(String label, Color color, IconData icon) {
    final isSelected = _selectedSentiments.contains(label);

    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? Colors.white : color),
            SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ],
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            if (selected) {
              _selectedSentiments.clear();
              _selectedSentiments.add(label);
            } else {
              _selectedSentiments.remove(label);
            }
          });
        },
        backgroundColor: color.withOpacity(0.1),
        selectedColor: color,
        checkmarkColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildCompactDateField(String label, DateTime? date, Function(DateTime) onSelect) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(Duration(days: 1)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: Color(0xFF667EEA),
                  onPrimary: Colors.white,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) onSelect(picked);
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: widget.isDarkMode ? Color(0xFF1E293B) : Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: date != null ? Color(0xFF667EEA) : (widget.isDarkMode ? Colors.grey[700]! : Colors.grey[300]!),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2),
            Text(
              date != null ? DateFormat('MMM d, yyyy').format(date) : 'Select date',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: date != null
                    ? (widget.isDarkMode ? Colors.white : Color(0xFF1E293B))
                    : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactDurationChip(String duration) {
    final isSelected = _selectedDuration == duration;

    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      child: ChoiceChip(
        label: Text(
          duration,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : (widget.isDarkMode ? Colors.grey[300] : Colors.grey[700]),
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
        backgroundColor: widget.isDarkMode ? Color(0xFF1E293B) : Color(0xFFF8FAFC),
        selectedColor: Color(0xFF667EEA),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildPresetDateChips() {
    final chips = ['Today', 'Last Week', 'Last Month', 'Last 3 Months'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips.map((label) =>
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF667EEA),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    final now = DateTime.now();
                    _endDate = now;

                    if (label == 'Today') {
                      _startDate = DateTime(now.year, now.month, now.day);
                    } else if (label == 'Last Week') {
                      _startDate = now.subtract(Duration(days: 7));
                    } else if (label == 'Last Month') {
                      _startDate = DateTime(now.year, now.month - 1, now.day);
                    } else if (label == 'Last 3 Months') {
                      _startDate = DateTime(now.year, now.month - 3, now.day);
                    }
                  });
                },
                backgroundColor: Color(0xFF667EEA).withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              ),
            )
        ).toList(),
      ),
    );
  }
}

class _TotalCallPageState extends State<TotalCallPage> with TickerProviderStateMixin {
  String _searchQuery = '';
  final AudioPlayer _audioPlayer = AudioPlayer();
  int currentlyPlayingIndex = -1;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _refreshCalls();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // Keep all existing backend methods unchanged
  String _formatTimestamp(String timestamp) {
    try {
      int timeInt = int.parse(timestamp);
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timeInt);
      return DateFormat('h:mm a, MMM d').format(dateTime);
    } catch (e) {
      return timestamp;
    }
  }

  int _parseDurationToSeconds(String duration) {
    try {
      final parts = duration.split(':');
      if (parts.length == 2) {
        final minutes = int.parse(parts[0]);
        final seconds = int.parse(parts[1]);
        return minutes * 60 + seconds;
      }
    } catch (e) {
      //if parsing fails return 0
    }
    return 0;
  }

  String _formatSecondsToDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0:00';

    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String _calculateAverageDuration() {
    if (calls.isEmpty) return '0:00';

    int totalSeconds = 0;
    int validCallsCount = 0;

    for (final call in calls) {
      final seconds = _parseDurationToSeconds(call.durationMin);
      if (seconds > 0) {
        totalSeconds += seconds;
        validCallsCount++;
      }
    }

    if (validCallsCount == 0) return '0:00';

    final averageSeconds = totalSeconds ~/ validCallsCount;
    return _formatSecondsToDuration(averageSeconds);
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

  void _handleAddToJob(Call call) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Theme.of(context).brightness == Brightness.dark ? Color(0xFF1E293B) : Colors.white,
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.work_outline, color: Colors.white, size: 16),
              ),
              SizedBox(width: 10),
              Text('Add to Job', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add this call to a job?', style: TextStyle(fontSize: 14)),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? Color(0xFF334155) : Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Caller: ${call.fromNumber}', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    SizedBox(height: 4),
                    Text('Sentiment: ${call.sentiment}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: TextStyle(fontSize: 14)),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 16),
                          SizedBox(width: 6),
                          Text('Call added to job successfully', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                      backgroundColor: Color(0xFF10B981),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('Add to Job', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        );
      },
    );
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
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Filter calls based on search query and selected sentiment
    var filteredCalls = calls.where((call) {
      final matchesSearch = _searchQuery.isEmpty ||
          call.fromNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          call.callSummary.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesSentiment = _selectedSentiment == 'All' ||
          call.sentiment == _selectedSentiment;

      return matchesSearch && matchesSentiment;
    }).toList();

    // Calculate stats
    final positiveCount = calls.where((c) => c.sentiment == 'Positive').length;
    final neutralCount = calls.where((c) => c.sentiment == 'Neutral').length;
    final negativeCount = calls.where((c) => c.sentiment == 'Negative').length;
    final totalCount = calls.length;
    final averageDuration = _calculateAverageDuration();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDarkMode
                ? [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)]
                : [Color(0xFFF8FAFC), Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // Compact App Bar
                SliverAppBar(
                  pinned: true,
                  floating: true,
                  expandedHeight: 100,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  flexibleSpace: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                      ),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                    ),
                    child: FlexibleSpaceBar(
                      title: Text(
                        'Call Insights',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      centerTitle: true,
                    ),
                  ),
                  leading: Container(
                    margin: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 18),
                      onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => MainScreen())
                      ),
                    ),
                  ),
                  actions: [
                    Container(
                      margin: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                        onPressed: _refreshCalls,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                        onPressed: () => _showFilterBottomSheet(context, isDarkMode),
                      ),
                    ),
                  ],
                ),

                // Compact Search Bar
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.all(16),
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDarkMode ? Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search calls by number or summary...',
                        prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF667EEA), size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                          icon: Icon(Icons.clear_rounded, color: Colors.grey, size: 18),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                            : null,
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                      ),
                    ),
                  ),
                ),

                // Compact Filter Chips
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCompactFilterChip('All', totalCount, Icons.dashboard_rounded, Color(0xFF6B7280)),
                          SizedBox(width: 8),
                          _buildCompactFilterChip('Positive', positiveCount, Icons.trending_up_rounded, Color(0xFF10B981)),
                          SizedBox(width: 8),
                          _buildCompactFilterChip('Neutral', neutralCount, Icons.trending_flat_rounded, Color(0xFFF59E0B)),
                          SizedBox(width: 8),
                          _buildCompactFilterChip('Negative', negativeCount, Icons.trending_down_rounded, Color(0xFFEF4444)),
                        ],
                      ),
                    ),
                  ),
                ),

                // Compact Stats Section
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Call Overview',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          'Your communication insights at a glance',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 12), // Reduced from 16
                        GridView.count(
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.2, // Increased to make cards shorter
                          mainAxisSpacing: 6, // Reduced spacing
                          crossAxisSpacing: 6, // Reduced spacing
                          children: [
                            buildUltraCompactStatCard(
                              'Calls',
                              totalCount.toString(),
                              Icons.call_rounded,
                              isDarkMode,
                            ),
                            buildUltraCompactStatCard(
                              'Duration',
                              averageDuration,
                              Icons.timer_rounded,
                              isDarkMode,
                            ),
                            buildUltraCompactStatCard(
                              'Positive',
                              '$positiveCount',
                              Icons.thumb_up_alt_rounded,
                              isDarkMode,
                            ),
                            buildUltraCompactStatCard(
                              'Negative',
                              '$negativeCount',
                              Icons.priority_high_rounded,
                              isDarkMode,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),



                // Compact Section Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Calls',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              '${filteredCalls.length} calls found',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDarkMode ? Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.sort_rounded, size: 14, color: Color(0xFF667EEA)),
                              SizedBox(width: 4),
                              Text(
                                'Latest',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF667EEA),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Call List or Empty State
                filteredCalls.isEmpty
                    ? SliverFillRemaining(child: _buildCompactEmptyState(isDarkMode))
                    : SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final call = filteredCalls[index];
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 300 + (index * 50)),
                        curve: Curves.easeOutBack,
                        child: CompactCallCard(
                          call: call,
                          isPlaying: currentlyPlayingIndex == index,
                          onPlayPause: () => _togglePlayPause(index, call.recordingUrl),
                          formatTimestamp: _formatTimestamp,
                          isDarkMode: isDarkMode,
                          onAddToJob: (call) => _handleAddToJob(call),
                          index: index,
                        ),
                      );
                    },
                    childCount: filteredCalls.length,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactFilterChip(String label, int count, IconData icon, Color color) {
    final isSelected = _selectedSentiment == label;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      child: ChoiceChip(
        label: Container(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : color,
              ),
              SizedBox(width: 4),
              Text(
                '$label ($count)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ],
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedSentiment = label;
              _refreshCalls();
            });
          }
        },
        backgroundColor: color.withOpacity(0.1),
        selectedColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: isSelected ? 2 : 0,
        shadowColor: color.withOpacity(0.3),
      ),
    );
  }
  Widget buildUltraCompactStatCard(String title, String value, IconData icon, bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(8), // Reduced border radius
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.grey[200]!,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4, // Reduced shadow
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(8), // Reduced from 12
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Color(0xFF667EEA),
              size: 18, // Slightly larger icon
            ),
            SizedBox(height: 4), // Reduced spacing
            Text(
              value,
              style: TextStyle(
                fontSize: 14, // Reduced font size
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 9, // Reduced font size
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA).withOpacity(0.1), Color(0xFF764BA2).withOpacity(0.1)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.call_missed_outlined,
              size: 48,
              color: Color(0xFF667EEA),
            ),
          ),
          SizedBox(height: 24),
          Text(
            'No Calls Found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search filters or check back later',
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton.icon(
              icon: Icon(Icons.refresh_rounded, size: 16),
              label: Text('Refresh Calls', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              onPressed: _refreshCalls,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      builder: (context) => ModernFilterBottomSheet(
        isDarkMode: isDarkMode,
        onApplyFilters: (sentiments, startDate, endDate) {
          setState(() {
            if (sentiments.isNotEmpty) {
              _selectedSentiment = sentiments.first;
            } else {
              _selectedSentiment = 'All';
            }
          });
        },
        initialSentiments: [_selectedSentiment],
      ),
    );
  }
}

class CompactCallCard extends StatefulWidget {
  final Call call;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final String Function(String) formatTimestamp;
  final bool isDarkMode;
  final Function(Call)? onAddToJob;
  final int index;

  const CompactCallCard({
    super.key,
    required this.call,
    required this.isPlaying,
    required this.onPlayPause,
    required this.formatTimestamp,
    required this.isDarkMode,
    this.onAddToJob,
    required this.index,
  });

  @override
  _CompactCallCardState createState() => _CompactCallCardState();
}

class _CompactCallCardState extends State<CompactCallCard> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: Duration(milliseconds: 250),
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Color _getSentimentColor() {
    switch (widget.call.sentiment) {
      case 'Positive': return Color(0xFF10B981);
      case 'Negative': return Color(0xFFEF4444);
      case 'Neutral': return Color(0xFFF59E0B);
      default: return Colors.grey;
    }
  }

  LinearGradient _getSentimentGradient() {
    switch (widget.call.sentiment) {
      case 'Positive': return LinearGradient(colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)]);
      case 'Negative': return LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)]);
      case 'Neutral': return LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFFF8A65)]);
      default: return LinearGradient(colors: [Colors.grey, Colors.grey]);
    }
  }

  String _getCallerDisplayName() {
    if (widget.call.sentiment == 'Positive') {
      return 'New Customer';
    } else {
      return 'Unknown Caller';
    }
  }

  IconData _getSentimentIcon() {
    switch (widget.call.sentiment) {
      case 'Positive': return Icons.trending_up_rounded;
      case 'Negative': return Icons.trending_down_rounded;
      case 'Neutral': return Icons.trending_flat_rounded;
      default: return Icons.help_outline;
    }
  }

  String _getCallSummaryHeader() {
    String text = widget.call.callSummary.isNotEmpty
        ? widget.call.callSummary
        : widget.call.transcript;

    if (text.isEmpty) return 'Service inquiry';

    List<String> sentences = text.split(RegExp(r'[.!?]'))
        .map((s) => s.trim())
        .where((s) => s.length > 15)
        .toList();

    List<String> actionWords = [
      'need', 'want', 'require', 'looking', 'asking', 'request',
      'would like', 'interested', 'problem', 'issue', 'repair',
      'fix', 'install', 'service', 'quote', 'estimate', 'schedule'
    ];

    String bestSentence = '';
    int maxScore = 0;

    for (String sentence in sentences) {
      int score = 0;
      String lower = sentence.toLowerCase();

      for (String action in actionWords) {
        if (lower.contains(action)) score++;
      }

      if (score > maxScore) {
        maxScore = score;
        bestSentence = sentence;
      }
    }

    if (bestSentence.isEmpty && sentences.isNotEmpty) {
      bestSentence = sentences.first;
    }

    bestSentence = bestSentence
        .replaceFirst(RegExp(r'^(the\s+)?(caller|customer|client|user)\s+(said\s+)?(that\s+)?(they\s+)?', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^(is|was|are|were)\s+', caseSensitive: false), '')
        .trim();

    if (bestSentence.isNotEmpty) {
      bestSentence = bestSentence[0].toUpperCase() + bestSentence.substring(1);
    }

    return bestSentence.length > 50
        ? '${bestSentence.substring(0, 47)}...'
        : bestSentence.isEmpty ? 'Service inquiry' : bestSentence;
  }

  Future<void> _makePhoneCall() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: widget.call.fromNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch phone dialer'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentimentColor = _getSentimentColor();
    final sentimentGradient = _getSentimentGradient();

    return Container(
      margin: EdgeInsets.fromLTRB(16, 6, 16, 12),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: sentimentColor.withOpacity(0.08),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: sentimentColor.withOpacity(0.15),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Compact Header Section
              Container(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Info Row
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: sentimentGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getCallerDisplayName(),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                widget.call.fromNumber,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Compact Action Buttons
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextButton(
                            onPressed: () => widget.onAddToJob?.call(widget.call),
                            child: Text(
                              'Add Job',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              minimumSize: Size(60, 28),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: _makePhoneCall,
                            icon: Icon(Icons.call_rounded, color: Colors.white, size: 16),
                            padding: EdgeInsets.all(6),
                            constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12),

                    // Sentiment and Duration Row
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: sentimentGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getSentimentIcon(),
                                color: Colors.white,
                                size: 12,
                              ),
                              SizedBox(width: 4),
                              Text(
                                widget.call.sentiment,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: widget.isDarkMode ? Color(0xFF334155) : Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.timer_rounded,
                                size: 12,
                                color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              ),
                              SizedBox(width: 4),
                              Text(
                                widget.call.durationMin,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12),

                    // Compact Call Summary Preview
                    // Keep the existing service inquiry box
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isDarkMode ? Color(0xFF334155).withOpacity(0.3) : Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sentimentColor.withOpacity(0.15),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 14,
                            color: sentimentColor,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _getCallSummaryHeader(),
                              style: TextStyle(
                                fontSize: 12,
                                color: widget.isDarkMode ? Colors.white70 : Color(0xFF475569),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 12),

// Replace the simple Row with this boxed location
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isDarkMode ? Color(0xFF334155).withOpacity(0.3) : Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Color(0xFF667EEA).withOpacity(0.15),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: Color(0xFF667EEA),
                          ),
                          SizedBox(width: 6),
                          Text(
                            '123 Oak St, Maplewood',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 12),

                    // Expand/Collapse Button
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                          if (_isExpanded) {
                            _slideController.forward();
                          } else {
                            _slideController.reverse();
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: sentimentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isExpanded ? 'Show Less' : 'Show More',
                              style: TextStyle(
                                color: sentimentColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 6),
                            AnimatedRotation(
                              turns: _isExpanded ? 0.5 : 0,
                              duration: Duration(milliseconds: 250),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: sentimentColor,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Expanded Content
              AnimatedContainer(
                duration: Duration(milliseconds: 250),
                height: _isExpanded ? null : 0,
                child: _isExpanded ? _buildCompactExpandedContent(sentimentColor, sentimentGradient) : SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactExpandedContent(Color sentimentColor, LinearGradient sentimentGradient) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: sentimentColor.withOpacity(0.2)),
          SizedBox(height: 16),

          // Compact Full Summary Section
          _buildCompactExpandedSection(
            title: 'Full Summary',
            icon: Icons.summarize_rounded,
            content: widget.call.callSummary,
            color: sentimentColor,
          ),

          SizedBox(height: 16),

          // Compact Recording Section
          _buildCompactRecordingSection(sentimentColor, sentimentGradient),
        ],
      ),
    );
  }

  Widget _buildCompactExpandedSection({
    required String title,
    required IconData icon,
    required String content,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? Color(0xFF334155).withOpacity(0.3) : Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.15),
              width: 1,
            ),
          ),
          child: Text(
            content,
            style: TextStyle(
              fontSize: 12,
              color: widget.isDarkMode ? Colors.white70 : Color(0xFF475569),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

// Completing the missing part of CompactCallCard class

  Widget _buildCompactRecordingSection(Color sentimentColor, LinearGradient sentimentGradient) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: sentimentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.mic_rounded, size: 14, color: sentimentColor),
            ),
            SizedBox(width: 8),
            Text(
              'Recording',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? Color(0xFF334155).withOpacity(0.3) : Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: sentimentColor.withOpacity(0.15),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Compact Audio Player
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: sentimentGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: widget.onPlayPause,
                      icon: Icon(
                        widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      padding: EdgeInsets.all(8),
                      constraints: BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Voice Recording',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: widget.isDarkMode ? Colors.grey[700] : Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: LinearProgressIndicator(
                            value: widget.isPlaying ? null : 0,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(sentimentColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    widget.call.durationMin,
                    style: TextStyle(
                      color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              // Compact Transcript Button
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [sentimentColor.withOpacity(0.1), sentimentColor.withOpacity(0.05)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextButton.icon(
                  icon: Icon(Icons.text_snippet_outlined, color: sentimentColor, size: 14),
                  label: Text(
                    'View Transcript',
                    style: TextStyle(
                      color: sentimentColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                  onPressed: () => _showCompactTranscriptBottomSheet(context, sentimentColor),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCompactTranscriptBottomSheet(BuildContext context, Color accentColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.isDarkMode
                ? [Color(0xFF1A1A2E), Color(0xFF16213E)]
                : [Colors.white, Color(0xFFF8FAFC)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Handle
                Container(
                  margin: EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: widget.isDarkMode ? Colors.grey[600] : Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Compact Header
                Container(
                  padding: EdgeInsets.fromLTRB(20, 6, 20, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [accentColor, accentColor.withOpacity(0.8)]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.text_snippet_rounded, color: Colors.white, size: 16),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Call Transcript',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: widget.isDarkMode ? Colors.white : Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              'Full conversation details',
                              style: TextStyle(
                                fontSize: 12,
                                color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: widget.isDarkMode ? Color(0xFF334155) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.close_rounded, size: 18),
                          onPressed: () => Navigator.pop(context),
                          color: widget.isDarkMode ? Colors.grey[300] : Colors.grey[700],
                          padding: EdgeInsets.all(6),
                          constraints: BoxConstraints(minWidth: 30, minHeight: 30),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.isDarkMode ? Color(0xFF334155).withOpacity(0.3) : Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accentColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Text(
                          widget.call.transcript,
                          style: TextStyle(
                            height: 1.5,
                            fontSize: 13,
                            color: widget.isDarkMode ? Colors.white70 : Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Compact Actions
                Container(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 40,
                          child: OutlinedButton.icon(
                            icon: Icon(Icons.copy_outlined, size: 16),
                            label: Text('Copy', style: TextStyle(fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: accentColor.withOpacity(0.3), width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              // Copy functionality
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [accentColor, accentColor.withOpacity(0.8)]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.share_outlined, size: 16),
                            label: Text('Share', style: TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              // Share functionality
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}