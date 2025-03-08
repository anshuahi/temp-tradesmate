import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:tradesmate_flutter/components/ProfilePage.dart';
import 'package:tradesmate_flutter/models/all-calls.dart';

import 'package:tradesmate_flutter/service/user_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isDarkMode = false;

  final List<Widget> _pages = [const DashboardPage(), const ProfilePage()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDarkMode ? ThemeData.dark() : ThemeData.light();
    final backgroundColor = _isDarkMode ? Colors.grey[900] : Colors.white;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        backgroundColor: backgroundColor,
        body: _pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blueAccent,
          backgroundColor: _isDarkMode ? Colors.grey[800] : Colors.white,
          elevation: 10,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  String _searchQuery = "";
  String _selectedDateFilter = "All";
  bool _isDarkMode = false;
  AllCall? allCalls = UserService().getAllCall;

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProfilePage()),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDarkMode ? ThemeData.dark() : ThemeData.light();
    final backgroundColor = _isDarkMode ? Colors.grey[900] : Colors.grey[100];
    final cardColor = _isDarkMode ? Colors.grey[800] : Colors.white;
    final textColor = _isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: cardColor,
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: _toggleDarkMode,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildSearchAndFilter(cardColor!, textColor),
            ),
            _buildStatsSection(cardColor, textColor),
            const SizedBox(height: 10),
            _buildHistorySection(cardColor, textColor),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(Color cardColor, Color textColor) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search...",
                hintStyle: GoogleFonts.poppins(
                  color: textColor.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: textColor.withOpacity(0.5),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                filled: true,
                fillColor: cardColor,
              ),
              style: GoogleFonts.poppins(color: textColor),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        DropdownButton<String>(
          value: _selectedDateFilter,
          dropdownColor: cardColor,
          style: GoogleFonts.poppins(color: textColor),
          onChanged: (String? newValue) {
            setState(() {
              _selectedDateFilter = newValue!;
            });
          },
          items:
              <String>['All', '02/2025', '01/2025', '12/2024']
                  .map(
                    (String value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
        ),
      ],
    );
  }

  Widget _buildStatsSection(Color cardColor, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatBox(
            Icons.call,
            'Total Calls',
            allCalls!.totalCalls.toString(),
            Colors.blue,
            cardColor,
            textColor,
          ),
          _buildStatBox(
            Icons.today,
            "Today's Calls",
            allCalls!.todaysCalls.toString(),
            Colors.red,
            cardColor,
            textColor,
          ),
          _buildStatBox(
            Icons.credit_card,
            'Credits Used',
            allCalls!.creditsUsed.toString(),
            Colors.green,
            cardColor,
            textColor,
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(
    IconData icon,
    String label,
    String value,
    Color color,
    Color cardColor,
    Color textColor,
  ) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 5),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: textColor.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Calls',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder:
                (context, index) => Divider(color: textColor.withOpacity(0.1)),
            itemBuilder: (context, index) {
              return _buildCallDetails(cardColor, textColor, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCallDetails(Color cardColor, Color textColor, int index) {
    return ListTile(
      leading: Icon(Icons.phone, color: Colors.blueAccent),
      title: Text(
        '+91871306339$index',
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '02/19/2025, ${index + 1}:22 PM',
            style: GoogleFonts.poppins(
              color: textColor.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          Text(
            'Duration: ${index + 2}:30 mins',
            style: GoogleFonts.poppins(
              color: textColor.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Summary: Discussed project updates and next steps.',
            style: GoogleFonts.poppins(
              color: textColor.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(Icons.play_circle_filled, color: Colors.blueAccent),
        onPressed: () {
          // Add functionality to play recording
        },
      ),
    );
  }
}
