import 'package:flutter/material.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';
import 'package:tradesmate_flutter/models/call.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

class TotalCallPage extends StatelessWidget {
  final List<Map<String, dynamic>> callLogs = [
    {
      'name': 'John Doe',
      'number': '9876543210',
      'type': 'Incoming',
      'time': '10:30 AM',
    },
    {
      'name': 'Alice Smith',
      'number': '8765432109',
      'type': 'Outgoing',
      'time': '9:15 AM',
    },
    {
      'name': 'Bob Johnson',
      'number': '7654321098',
      'type': 'Missed',
      'time': '8:00 AM',
    },
    {
      'name': 'Emma Brown',
      'number': '6543210987',
      'type': 'Incoming',
      'time': 'Yesterday',
    },
  ];

  // print("calls ${calls}")
  @override
  Widget build(BuildContext context) {
    AllCall? allCalls = UserService().getAllCall;
    List<Call> calls = UserService().getAllCall!.calls;
    print("${calls.length} 4567890 $calls");
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text(
          'Total Calls',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? Colors.black : Colors.white,
        elevation: 2,
        iconTheme: IconThemeData(color: Colors.deepPurpleAccent),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: calls.length,
        itemBuilder: (context, index) {
          final call = calls[index];
          return Card(
            color: isDarkMode ? Colors.grey[900] : Colors.grey[200],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: Icon(
                call.callId == 'Missed'
                    ? Icons.call_missed
                    : call.callId == 'Outgoing'
                    ? Icons.call_made
                    : Icons.call_received,
                color:
                    call.callId == 'Missed'
                        ? Colors.red
                        : Colors.deepPurpleAccent,
              ),
              title: Text(
                call.fromNumber,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                // "${call.fromNumber} • ${call.startTimestamp}",
                call.sentiment,
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.call, color: Colors.deepPurpleAccent),
                onPressed: () {
                  // Implement call functionality
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
