import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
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
          colors:
              widget.isDarkMode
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
              Container(
                margin: EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color:
                      widget.isDarkMode ? Colors.grey[600] : Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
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
                              color:
                                  widget.isDarkMode
                                      ? Colors.white
                                      : Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            'Refine your call insights',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  widget.isDarkMode
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color:
                            widget.isDarkMode
                                ? Colors.grey[800]
                                : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                        color:
                            widget.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[700],
                        padding: EdgeInsets.all(6),
                        constraints: BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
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
                    _buildCompactSection(
                      'Sentiment Analysis',
                      Icons.psychology_rounded,
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildCompactSentimentChip(
                              'Positive',
                              Color(0xFF10B981),
                              Icons.trending_up_rounded,
                            ),
                            SizedBox(width: 8),
                            _buildCompactSentimentChip(
                              'Neutral',
                              Color(0xFFF59E0B),
                              Icons.trending_flat_rounded,
                            ),
                            SizedBox(width: 8),
                            _buildCompactSentimentChip(
                              'Negative',
                              Color(0xFFEF4444),
                              Icons.trending_down_rounded,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildCompactSection(
                      'Date Range',
                      Icons.calendar_month_rounded,
                      Column(
                        children: [
                          _buildPresetDateChips(),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildCompactDateField(
                                  'Start Date',
                                  _startDate,
                                  (date) => setState(() => _startDate = date),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _buildCompactDateField(
                                  'End Date',
                                  _endDate,
                                  (date) => setState(() => _endDate = date),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildCompactSection(
                      'Call Duration',
                      Icons.timer_outlined,
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              _durations
                                  .map(
                                    (duration) => Padding(
                                      padding: EdgeInsets.only(right: 8),
                                      child: _buildCompactDurationChip(
                                        duration,
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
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
                            side: BorderSide(
                              color:
                                  widget.isDarkMode
                                      ? Colors.grey[600]!
                                      : Colors.grey[300]!,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Reset All',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color:
                                  widget.isDarkMode
                                      ? Colors.grey[300]
                                      : Colors.grey[700],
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
                            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            widget.onApplyFilters(
                              _selectedSentiments,
                              _startDate,
                              _endDate,
                            );
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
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
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            widget.isDarkMode
                ? Color(0xFF1E293B).withOpacity(0.3)
                : Colors.white,
        borderRadius: BorderRadius.circular(14),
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
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 14),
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
          SizedBox(height: 10),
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
            Icon(icon, size: 12, color: isSelected ? Colors.white : color),
            SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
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
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildCompactDateField(
    String label,
    DateTime? date,
    Function(DateTime) onSelect,
  ) {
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
                  primary: Color(0xFF6366F1),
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
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.isDarkMode ? Color(0xFF1E293B) : Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                date != null
                    ? Color(0xFF6366F1)
                    : (widget.isDarkMode
                        ? Colors.grey[700]!
                        : Colors.grey[300]!),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 2),
            Text(
              date != null
                  ? DateFormat('MMM d, yyyy').format(date)
                  : 'Select date',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    date != null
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
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color:
                isSelected
                    ? Colors.white
                    : (widget.isDarkMode ? Colors.grey[300] : Colors.grey[700]),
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
        backgroundColor:
            widget.isDarkMode ? Color(0xFF1E293B) : Color(0xFFF8FAFC),
        selectedColor: Color(0xFF6366F1),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildPresetDateChips() {
    final chips = ['Today', 'Last Week', 'Last Month', 'Last 3 Months'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            chips
                .map(
                  (label) => Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6366F1),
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
                      },
                      backgroundColor: Color(0xFF6366F1).withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}

class _TotalCallPageState extends State<TotalCallPage>
    with TickerProviderStateMixin {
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
            colors:
                isDarkMode
                    ? [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)]
                    : [Color(0xFFFAFAFC), Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.arrow_back_ios_rounded,
                                  color:
                                      isDarkMode
                                          ? Colors.white
                                          : Color(0xFF1E293B),
                                  size: 18,
                                ),
                                onPressed:
                                    () => Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MainScreen(),
                                      ),
                                    ),
                                padding: EdgeInsets.all(8),
                                constraints: BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                              ),
                            ),
                            Text(
                              'Call Insights',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color:
                                    isDarkMode
                                        ? Colors.white
                                        : Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color:
                                    isDarkMode
                                        ? Color(0xFF334155)
                                        : Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.refresh_rounded,
                                  color: Color(0xFF6366F1),
                                  size: 18,
                                ),
                                onPressed: _refreshCalls,
                                padding: EdgeInsets.all(8),
                                constraints: BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    isDarkMode
                                        ? Color(0xFF334155)
                                        : Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.tune_rounded,
                                  color: Color(0xFF6366F1),
                                  size: 18,
                                ),
                                onPressed:
                                    () => _showFilterBottomSheet(
                                      context,
                                      isDarkMode,
                                    ),
                                padding: EdgeInsets.all(8),
                                constraints: BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDarkMode ? Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged:
                          (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search calls...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: Color(0xFF6366F1),
                          size: 16,
                        ),
                        suffixIcon:
                            _searchQuery.isNotEmpty
                                ? IconButton(
                                  icon: Icon(
                                    Icons.clear_rounded,
                                    color: Colors.grey,
                                    size: 14,
                                  ),
                                  onPressed:
                                      () => setState(() => _searchQuery = ''),
                                )
                                : null,
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCompactFilterChip(
                            'All',
                            totalCount,
                            Icons.dashboard_rounded,
                            Color(0xFF6B7280),
                          ),
                          SizedBox(width: 6),
                          _buildCompactFilterChip(
                            'Positive',
                            positiveCount,
                            Icons.trending_up_rounded,
                            Color(0xFF10B981),
                          ),
                          SizedBox(width: 6),
                          _buildCompactFilterChip(
                            'Neutral',
                            neutralCount,
                            Icons.trending_flat_rounded,
                            Color(0xFFF59E0B),
                          ),
                          SizedBox(width: 6),
                          _buildCompactFilterChip(
                            'Negative',
                            negativeCount,
                            Icons.trending_down_rounded,
                            Color(0xFFEF4444),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overview',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color:
                                isDarkMode ? Colors.white : Color(0xFF1E293B),
                          ),
                        ),
                        SizedBox(height: 6),
                        GridView.count(
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.4,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                          children: [
                            buildUltraCompactStatCard(
                              'Calls',
                              totalCount.toString(),
                              Icons.call_rounded,
                              isDarkMode,
                            ),
                            buildUltraCompactStatCard(
                              'Avg',
                              averageDuration,
                              Icons.timer_rounded,
                              isDarkMode,
                            ),
                            buildUltraCompactStatCard(
                              'Good',
                              '$positiveCount',
                              Icons.thumb_up_alt_rounded,
                              isDarkMode,
                            ),
                            buildUltraCompactStatCard(
                              'Bad',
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
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(12, 8, 12, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Calls',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color:
                                    isDarkMode
                                        ? Colors.white
                                        : Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              '${filteredCalls.length} calls',
                              style: TextStyle(
                                fontSize: 10,
                                color:
                                    isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isDarkMode ? Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sort_rounded,
                                size: 11,
                                color: Color(0xFF6366F1),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Latest',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF6366F1),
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
                filteredCalls.isEmpty
                    ? SliverFillRemaining(
                      child: _buildCompactEmptyState(isDarkMode),
                    )
                    : SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final call = filteredCalls[index];
                        return AnimatedContainer(
                          duration: Duration(milliseconds: 300 + (index * 50)),
                          curve: Curves.easeOutBack,
                          child: CompactCallCard(
                            call: call,
                            isPlaying: currentlyPlayingIndex == index,
                            onPlayPause:
                                () =>
                                    _togglePlayPause(index, call.recordingUrl),
                            formatTimestamp: _formatTimestamp,
                            isDarkMode: isDarkMode,
                            index: index,
                          ),
                        );
                      }, childCount: filteredCalls.length),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactFilterChip(
    String label,
    int count,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedSentiment == label;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      child: ChoiceChip(
        label: Container(
          padding: EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: isSelected ? Colors.white : color),
              SizedBox(width: 3),
              Text(
                '$label ($count)',
                style: TextStyle(
                  fontSize: 11,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: isSelected ? 2 : 0,
        shadowColor: color.withOpacity(0.3),
      ),
    );
  }

  Widget buildUltraCompactStatCard(
    String title,
    String value,
    IconData icon,
    bool isDarkMode,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.grey[200]!,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Color(0xFF6366F1), size: 14),
            SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 9,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF6366F1).withOpacity(0.1),
                  Color(0xFF8B5CF6).withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.call_missed_outlined,
              size: 40,
              color: Color(0xFF6366F1),
            ),
          ),
          SizedBox(height: 20),
          Text(
            'No Calls Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Try adjusting your search filters',
            style: TextStyle(
              fontSize: 13,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton.icon(
              icon: Icon(Icons.refresh_rounded, size: 14),
              label: Text(
                'Refresh Calls',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onPressed: _refreshCalls,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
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

// ENHANCED COMPACT CALL CARD WITH DYNAMIC NAME EXTRACTION, DROPDOWN TRANSCRIPT, AUDIO REFRESH & PLAYBACK INDICATOR
class CompactCallCard extends StatefulWidget {
  final Call call;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final String Function(String) formatTimestamp;
  final bool isDarkMode;
  final int index;

  const CompactCallCard({
    super.key,
    required this.call,
    required this.isPlaying,
    required this.onPlayPause,
    required this.formatTimestamp,
    required this.isDarkMode,
    required this.index,
  });

  @override
  _CompactCallCardState createState() => _CompactCallCardState();
}

class _CompactCallCardState extends State<CompactCallCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _isTranscriptExpanded = false;
  bool _isAudioBuffering = false;
  bool _isAudioReady = false;
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  Color _getSentimentBackgroundColor() {
    switch (widget.call.sentiment) {
      case 'Positive':
        return Color(0xFF10B981);
      case 'Negative':
        return Color(0xFFEF4444);
      case 'Neutral':
        return Color(0xFFF59E0B);
      default:
        return Colors.grey;
    }
  }

  // ✅ DYNAMIC CUSTOMER NAME EXTRACTION FROM TRANSCRIPT - SECOND PERSON (CUSTOMER)
  String _extractCustomerName() {
    String sourceText =
        widget.call.transcript.isNotEmpty
            ? widget.call.transcript
            : widget.call.callSummary;

    if (sourceText.trim().isEmpty) return 'Unknown Caller';

    // Split transcript into speaker segments if possible
    // Common patterns: "Agent: ..." and "Customer: ..." or first person vs second person

    // Pattern 1: Look for explicit customer identification
    // "Customer says", "Caller says", "Client mentioned"
    RegExp customerPattern1 = RegExp(
      r"(?:customer|caller|client)(?:\s+says?|\s+mentioned?|\s+is|\s+name)?\s+(?:is\s+)?([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?)",
      caseSensitive: false,
    );

    // Pattern 2: Second speaker in conversation (after agent introduces themselves)
    // Look for pattern: Agent introduces, then customer responds with name
    RegExp agentPattern = RegExp(
      r"(?:thank you for calling|this is|speaking with|my name is)\s+([A-Z][a-z]+)",
      caseSensitive: false,
    );

    var agentMatch = agentPattern.firstMatch(sourceText);
    String? agentName = agentMatch?.group(1);

    // Now find names that are NOT the agent
    RegExp namePattern = RegExp(
      r"(?:my name is|i'm|i am|this is)\s+([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?)",
      caseSensitive: false,
    );

    var allNameMatches = namePattern.allMatches(sourceText);

    // Skip the first name (likely agent) and take the second
    if (allNameMatches.length > 1) {
      var secondMatch = allNameMatches.elementAt(1);
      String customerName = secondMatch.group(1)!.trim();
      return _cleanName(customerName);
    }

    // Try explicit customer pattern
    var customerMatch = customerPattern1.firstMatch(sourceText);
    if (customerMatch != null && customerMatch.group(1) != null) {
      return _cleanName(customerMatch.group(1)!);
    }

    // Pattern 3: Look for "calling about" or "need help with" followed by context
    // Then find a name near that context
    RegExp contextPattern = RegExp(
      r"(?:calling about|need help|have a problem|looking for).{0,50}(?:my name is|i'm|i am)\s+([A-Z][a-z]+)",
      caseSensitive: false,
    );

    var contextMatch = contextPattern.firstMatch(sourceText);
    if (contextMatch != null && contextMatch.group(1) != null) {
      return _cleanName(contextMatch.group(1)!);
    }

    // Pattern 4: If we found agent name, look for any other capitalized name that's different
    if (agentName != null) {
      RegExp otherNamePattern = RegExp(
        r'\b([A-Z][a-z]{2,}(?:\s+[A-Z][a-z]+)?)\b',
      );
      var allCapitalizedMatches = otherNamePattern.allMatches(sourceText);

      for (var match in allCapitalizedMatches) {
        String potentialName = match.group(1)!;
        if (potentialName != agentName &&
            !_isCommonWord(potentialName) &&
            !potentialName.toLowerCase().contains(agentName.toLowerCase())) {
          return _cleanName(potentialName);
        }
      }
    }

    // Fallback: Look for any capitalized name in second half of transcript (likely customer)
    int midPoint = sourceText.length ~/ 2;
    String secondHalf = sourceText.substring(midPoint);

    var fallbackMatch = namePattern.firstMatch(secondHalf);
    if (fallbackMatch != null && fallbackMatch.group(1) != null) {
      return _cleanName(fallbackMatch.group(1)!);
    }

    return 'Unknown Caller';
  }

  String _cleanName(String name) {
    List<String> nameParts = name.split(' ');
    return nameParts
        .map((part) {
          if (part.isEmpty) return part;
          return part[0].toUpperCase() + part.substring(1).toLowerCase();
        })
        .join(' ');
  }

  bool _isCommonWord(String word) {
    List<String> commonWords = [
      'The',
      'Hello',
      'Yes',
      'Thank',
      'Please',
      'Can',
      'Could',
      'Would',
      'Should',
      'May',
      'Might',
      'Will',
      'Today',
      'Tomorrow',
      'Service',
      'Company',
      'Business',
      'Customer',
      'Client',
      'Call',
    ];
    return commonWords.contains(word);
  }

  IconData _getSentimentIcon() {
    switch (widget.call.sentiment) {
      case 'Positive':
        return Icons.trending_up_rounded;
      case 'Negative':
        return Icons.trending_down_rounded;
      case 'Neutral':
        return Icons.sentiment_neutral_rounded;
      default:
        return Icons.help_outline;
    }
  }

  String _extractAddress() {
    String sourceText =
        widget.call.transcript.isNotEmpty
            ? widget.call.transcript
            : widget.call.callSummary;

    if (sourceText.trim().isEmpty) return 'Not specified';

    String lowerText = sourceText.toLowerCase();

    List<RegExp> addressPatterns = [
      RegExp(
        r'\b(\d+)\s+([A-Za-z]+(?:\s+[A-Za-z]+)?)\s+(street|st\.?|avenue|ave\.?|road|rd\.?|drive|dr\.?|lane|ln\.?|boulevard|blvd\.?|court|ct\.?|place|pl\.?|way|circle|parkway|pkwy\.?)\b',
        caseSensitive: false,
      ),
      RegExp(
        r'\b(\d+)\s+([A-Za-z]+(?:\s+[A-Za-z]+)?)\s+(street|st\.?|avenue|ave\.?|road|rd\.?|drive|dr\.?|lane|ln\.?),?\s*(apt\.?|apartment|unit|suite|#)?\s*(\w+)?\b',
        caseSensitive: false,
      ),
      RegExp(r'\b(\d{1,5})\s+([A-Z][a-z]+)\s+([A-Z][a-z]+)\b'),
    ];

    for (var pattern in addressPatterns) {
      var match = pattern.firstMatch(sourceText);
      if (match != null) {
        String address = match.group(0)!.trim();
        List<String> parts = address.split(' ');
        String cleaned = parts
            .map((word) {
              if (word.isEmpty) return word;
              String lower = word.toLowerCase();
              if (lower == 'st' || lower == 'st.') return 'St';
              if (lower == 'ave' || lower == 'ave.') return 'Ave';
              if (lower == 'rd' || lower == 'rd.') return 'Rd';
              if (lower == 'dr' || lower == 'dr.') return 'Dr';
              if (lower == 'ln' || lower == 'ln.') return 'Ln';
              if (lower == 'blvd' || lower == 'blvd.') return 'Blvd';
              if (lower == 'ct' || lower == 'ct.') return 'Ct';
              if (lower == 'pl' || lower == 'pl.') return 'Pl';
              return word[0].toUpperCase() + word.substring(1).toLowerCase();
            })
            .join(' ');
        return cleaned;
      }
    }

    RegExp cityStatePattern = RegExp(
      r'\b([A-Z][a-z]+(?:\s+[A-Z][a-z]+)?),?\s+([A-Z]{2})\b',
    );
    var cityMatch = cityStatePattern.firstMatch(sourceText);
    if (cityMatch != null) {
      return '${cityMatch.group(1)}, ${cityMatch.group(2)}';
    }

    List<String> locationIndicators = [
      'at ',
      'on ',
      'located at ',
      'address is ',
      'address: ',
      'live at ',
      'property at ',
      'house at ',
      'building at ',
    ];

    for (String indicator in locationIndicators) {
      int index = lowerText.indexOf(indicator);
      if (index != -1) {
        String afterIndicator = sourceText.substring(index + indicator.length);
        for (var pattern in addressPatterns) {
          var match = pattern.firstMatch(afterIndicator);
          if (match != null) {
            String address = match.group(0)!.trim();
            return address
                .split(' ')
                .map((word) {
                  if (word.isEmpty) return word;
                  return word[0].toUpperCase() +
                      word.substring(1).toLowerCase();
                })
                .join(' ');
          }
        }
      }
    }

    RegExp zipPattern = RegExp(r'\b(\d{5}(?:-\d{4})?)\b');
    var zipMatch = zipPattern.firstMatch(sourceText);
    if (zipMatch != null) {
      return zipMatch.group(0)!;
    }

    return 'Not specified';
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

  // ✅ AUDIO LOAD/PLAY HANDLER WITH BUFFERING STATE
  Future<void> _handleAudioPlayOrRefresh() async {
    if (widget.isPlaying) {
      // If already playing, just pause
      widget.onPlayPause();
      return;
    }

    // Start buffering
    setState(() {
      _isAudioBuffering = true;
      _isAudioReady = false;
    });

    _rotationController.repeat();

    // Simulate audio loading (replace with actual audio loading logic)
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isAudioBuffering = false;
      _isAudioReady = true;
    });

    _rotationController.stop();
    _rotationController.reset();

    // Auto play once ready
    if (_isAudioReady) {
      widget.onPlayPause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentimentColor = _getSentimentBackgroundColor();
    final String address = _extractAddress();
    final String customerName =
        _extractCustomerName(); // ✅ DYNAMIC CUSTOMER NAME (SECOND PERSON)
    final String timestamp = widget.formatTimestamp(widget.call.startTimestamp);
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            widget.isPlaying
                ? Border.all(color: sentimentColor, width: 2)
                : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ✅ PLAYING INDICATOR AT TOP OF BOX
          if (widget.isPlaying)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: sentimentColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'NOW PLAYING',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        // Avatar (no playback indicator here)
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: sentimentColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 10),
                        // Name and Phone
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customerName, // ✅ DYNAMIC CUSTOMER NAME
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      widget.isDarkMode
                                          ? Colors.white
                                          : Color(0xFF1F2937),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2),
                              Text(
                                widget.call.fromNumber,
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Sentiment Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: sentimentColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getSentimentIcon(),
                                size: 12,
                                color: Colors.white,
                              ),
                              SizedBox(width: 3),
                              Text(
                                widget.call.sentiment,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6),
                        // Call Button
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            onPressed: _makePhoneCall,
                            icon: Icon(
                              Icons.phone_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 8),

                    // Timestamp and Address Row
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color:
                              widget.isDarkMode
                                  ? Colors.grey[400]
                                  : Color(0xFF9CA3AF),
                        ),
                        SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            timestamp,
                            style: TextStyle(
                              fontSize: 10,
                              color:
                                  widget.isDarkMode
                                      ? Colors.grey[400]
                                      : Color(0xFF6B7280),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 6),
                        // Address Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF6366F1).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: Color(0xFF6366F1).withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 10,
                                color: Color(0xFF6366F1),
                              ),
                              SizedBox(width: 3),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: screenWidth * 0.3,
                                ),
                                child: Text(
                                  address,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Color(0xFF6366F1),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6),
                        // Duration Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                widget.isDarkMode
                                    ? Color(0xFF374151)
                                    : Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 10,
                                color:
                                    widget.isDarkMode
                                        ? Colors.grey[300]
                                        : Color(0xFF6B7280),
                              ),
                              SizedBox(width: 3),
                              Text(
                                widget.call.durationMin,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      widget.isDarkMode
                                          ? Colors.grey[300]
                                          : Color(0xFF374151),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 8),

                    // Summary Box
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:
                            widget.isDarkMode
                                ? Color(0xFF374151).withOpacity(0.3)
                                : Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.call.callSummary.isNotEmpty
                            ? widget.call.callSummary
                            : 'No summary available',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color:
                              widget.isDarkMode
                                  ? Colors.grey[300]
                                  : Color(0xFF374151),
                        ),
                        maxLines: _isExpanded ? null : 2,
                        overflow: _isExpanded ? null : TextOverflow.ellipsis,
                      ),
                    ),

                    SizedBox(height: 8),

                    // Show More Button
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isExpanded = !_isExpanded;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: sentimentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _isExpanded ? 'Show Less' : 'Show More',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: sentimentColor,
                                ),
                              ),
                              SizedBox(width: 3),
                              AnimatedRotation(
                                turns: _isExpanded ? 0.5 : 0,
                                duration: Duration(milliseconds: 300),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: sentimentColor,
                                  size: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Expanded Content
                    if (_isExpanded) ...[
                      SizedBox(height: 12),
                      Divider(color: Colors.grey[300], height: 1),
                      SizedBox(height: 12),
                      _buildExpandedContent(sentimentColor),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(Color sentimentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ DROPDOWN TRANSCRIPT SECTION
        Row(
          children: [
            Icon(Icons.text_snippet_rounded, size: 16, color: sentimentColor),
            SizedBox(width: 6),
            Text(
              'Full Transcript',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: widget.isDarkMode ? Colors.white : Color(0xFF1F2937),
              ),
            ),
            Spacer(),
            // Dropdown toggle button
            GestureDetector(
              onTap: () {
                setState(() {
                  _isTranscriptExpanded = !_isTranscriptExpanded;
                });
              },
              child: Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: sentimentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: AnimatedRotation(
                  turns: _isTranscriptExpanded ? 0.5 : 0,
                  duration: Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: sentimentColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6),

        // ✅ ANIMATED DROPDOWN TRANSCRIPT CONTAINER
        AnimatedContainer(
          duration: Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          height: _isTranscriptExpanded ? null : 0,
          child: AnimatedOpacity(
            duration: Duration(milliseconds: 300),
            opacity: _isTranscriptExpanded ? 1.0 : 0.0,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:
                    widget.isDarkMode
                        ? Color(0xFF374151).withOpacity(0.3)
                        : Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: sentimentColor.withOpacity(0.15),
                  width: 1,
                ),
              ),
              child: Text(
                widget.call.transcript.isNotEmpty
                    ? widget.call.transcript
                    : 'No transcript available',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color:
                      widget.isDarkMode ? Colors.grey[300] : Color(0xFF4B5563),
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 12),

        // ✅ RECORDING SECTION
        Row(
          children: [
            Icon(Icons.mic_rounded, size: 16, color: sentimentColor),
            SizedBox(width: 6),
            Text(
              'Voice Recording',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: widget.isDarkMode ? Colors.white : Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color:
                widget.isDarkMode
                    ? Color(0xFF374151).withOpacity(0.3)
                    : Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: sentimentColor.withOpacity(0.15),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // ✅ PLAY/REFRESH BUTTON WITH BUFFERING STATE
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [sentimentColor, sentimentColor.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    _isAudioBuffering
                        ? Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : IconButton(
                          onPressed: _handleAudioPlayOrRefresh,
                          icon: Icon(
                            widget.isPlaying
                                ? Icons.pause_rounded
                                : (_isAudioReady
                                    ? Icons.play_arrow_rounded
                                    : Icons.refresh_rounded),
                            color: Colors.white,
                            size: 16,
                          ),
                          padding: EdgeInsets.zero,
                        ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Call Recording',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color:
                                widget.isDarkMode
                                    ? Colors.white
                                    : Color(0xFF1F2937),
                          ),
                        ),
                        // ✅ PLAYBACK INDICATOR BADGE
                        if (widget.isPlaying) ...[
                          SizedBox(width: 6),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: sentimentColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'PLAYING',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                        if (_isAudioBuffering) ...[
                          SizedBox(width: 6),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'LOADING',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 3),
                    Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child:
                          widget.isPlaying
                              ? LinearProgressIndicator(
                                backgroundColor: Colors.transparent,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  sentimentColor,
                                ),
                              )
                              : null,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 6),
              Text(
                widget.call.durationMin,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color:
                      widget.isDarkMode ? Colors.grey[400] : Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
