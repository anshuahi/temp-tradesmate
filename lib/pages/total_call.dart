import 'package:flutter/material.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/models/call.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

class TotalCallPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AllCall? allCalls = UserService().getAllCall;
    List<Call> calls = allCalls?.calls ?? [];
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text(
          'Recents',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.deepPurpleAccent),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: calls.length,
              itemBuilder: (context, index) {
                final call = calls[index];
                return CallEntry(
                  name: call.fromNumber,
                  number: call.fromNumber,
                  time: call.startTimestamp,
                  sentiment: call.sentiment,
                  summary: call.callSummary,
                  recordingUrl: call.recordingUrl,
                  transcript: call.transcript,
                  isDarkMode: isDarkMode,
                );
              },
            ),
          ),
        ],
      ),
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
  });

  @override
  _CallEntryState createState() => _CallEntryState();
}

class _CallEntryState extends State<CallEntry> {
  bool _isExpanded = false;
  bool _showTranscript = false;
  bool _isPlaying = false;
  double _currentPosition = 0.0;
  final double _totalDuration = 72.0;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: widget.isDarkMode ? Colors.grey[900] : Colors.grey[200],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name == widget.number ? 'Unknown' : widget.number,
                    style: TextStyle(
                      color:
                          widget.isDarkMode ? Colors.white70 : Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.number,
                    style: TextStyle(
                      color:
                          widget.isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              widget.time,
              style: TextStyle(
                color: widget.isDarkMode ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
        subtitle: Text(
          widget.sentiment,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color:
                widget.sentiment == 'Positive'
                    ? Colors.green
                    : widget.sentiment == 'Negative'
                    ? Colors.red
                    : widget.sentiment == 'Neutral'
                    ? Colors.orange
                    : Colors.grey,
          ),
        ),
        trailing: Icon(
          _isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          color: Colors.deepPurpleAccent,
        ),
        onExpansionChanged: (expanded) {
          setState(() => _isExpanded = expanded);
        },
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Section
                const Text(
                  'Summary:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.summary,
                  style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 0.0),

                // Recording & Transcript Section
                const Text(
                  '',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _buildAudioPlayer(),

                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showTranscript = !_showTranscript;
                    });
                  },
                  child: const Text(
                    'Transcript',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                if (_showTranscript)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          widget.isDarkMode
                              ? Colors.grey[800]
                              : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    height: 100,
                    width: 700, // Adjust height as needed
                    child: SingleChildScrollView(
                      child: Text(
                        widget.transcript,
                        style: TextStyle(
                          color:
                              widget.isDarkMode ? Colors.white : Colors.black,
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
  }

  Widget _buildAudioPlayer() {
    return Column(
      children: [
        Slider(
          value: _currentPosition,
          min: 0,
          max: _totalDuration,
          onChanged: (value) {
            setState(() {
              _currentPosition = value;
            });
          },
          activeColor: Colors.deepPurpleAccent,
          inactiveColor: Colors.grey,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatTime(_currentPosition),
              style: TextStyle(
                color: widget.isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  onPressed: () {},
                  color: Colors.deepPurpleAccent,
                ),
                IconButton(
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: () {
                    setState(() {
                      _isPlaying = !_isPlaying;
                    });
                  },
                  color: Colors.deepPurpleAccent,
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  onPressed: () {},
                  color: Colors.deepPurpleAccent,
                ),
              ],
            ),
            Text(
              _formatTime(_totalDuration),
              style: TextStyle(
                color: widget.isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTime(double seconds) {
    int minutes = (seconds / 60).floor();
    int secs = (seconds % 60).floor();
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}
