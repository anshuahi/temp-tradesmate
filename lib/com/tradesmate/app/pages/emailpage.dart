import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart'; // Add this import
import 'dart:io'; // Add this import for File

class EmailPage extends StatefulWidget {
  @override
  _EmailPageState createState() => _EmailPageState();
}

class _EmailPageState extends State<EmailPage> {
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  String? _attachmentPath;
  bool _isComposing = false;

  // Add these variables from ProfilePage
  File? _image;
  final picker = ImagePicker();
  bool _isDarkMode = false;

  // Gradient colors matching the Billing theme
  final primaryGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)], // Purple-indigo gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Add the image picking function from ProfilePage
  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // Add the image removing function from ProfilePage
  void _removeImage() {
    setState(() {
      _image = null;
    });
  }

  void _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      setState(() {
        _attachmentPath = result.files.single.path;
      });
    }
  }

  void _sendEmail() async {
    final String recipient = _recipientController.text.trim();
    final String subject = _subjectController.text.trim();
    final String body = _bodyController.text.trim();

    if (recipient.isEmpty || subject.isEmpty || body.isEmpty) {
      _showSnackBar("Please fill all fields before sending.");
      return;
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: recipient,
      queryParameters: {'subject': subject, 'body': body},
    );

    if (!await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
      _showSnackBar("Could not open email app.");
    } else {
      _showSnackBar("Email sent successfully!");
      // Clear fields after sending
      _recipientController.clear();
      _subjectController.clear();
      _bodyController.clear();
      setState(() {
        _attachmentPath = null;
        _image = null; // Also clear the image
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: primaryGradient.colors.first,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth > 600;

    // Responsive sizes
    final headerHeight = screenHeight * 0.15; // 15% of screen height
    final iconSize =
        screenWidth * 0.11 > 50 ? 50.0 : screenWidth * 0.11; // Cap at 50
    final horizontalPadding = screenWidth * 0.05; // 5% of screen width
    final fontSize =
        isSmallScreen
            ? 22.0
            : isTablet
            ? 28.0
            : 25.0;

    return Scaffold(
      backgroundColor: isDark ? Color(0xFF121212) : Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // App Bar with gradient
            Container(
              height: headerHeight,
              decoration: BoxDecoration(gradient: primaryGradient),
              child: Stack(
                children: [
                  // Abstract background pattern
                  Positioned(
                    right: -50,
                    top: -20,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -30,
                    bottom: -50,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: headerHeight * 0.2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    height: 44,
                                    width: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.arrow_back,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Text(
                                  'Compose Email',
                                  style: GoogleFonts.poppins(
                                    fontSize: fontSize,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              height: iconSize,
                              width: iconSize,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(
                                  iconSize * 0.3,
                                ),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.more_vert,
                                  color: Colors.white,
                                ),
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Create and send professional emails',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main content with rounded corners
            Expanded(
              child: Transform.translate(
                offset: Offset(0, -20),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF1E1E2E) : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        screenHeight * 0.035,
                        horizontalPadding,
                        screenHeight * 0.025,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // To Field with Avatar
                          Container(
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Color(0xFF2A2D3E)
                                      : Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 5,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(4),
                            child: Row(
                              children: [
                                Container(
                                  width: iconSize * 1.1,
                                  height: iconSize * 1.1,
                                  decoration: BoxDecoration(
                                    gradient: primaryGradient,
                                    borderRadius: BorderRadius.circular(
                                      iconSize * 0.3,
                                    ),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.email_outlined,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _recipientController,
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color:
                                          isDark
                                              ? Colors.white
                                              : Color(0xFF1E293B),
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "To",
                                      hintStyle: GoogleFonts.poppins(
                                        color:
                                            isDark
                                                ? Colors.white60
                                                : Color(0xFF94A3B8),
                                      ),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.person_add_alt_1,
                                    color: primaryGradient.colors.first,
                                  ),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.02),

                          // Subject field
                          Container(
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Color(0xFF2A2D3E)
                                      : Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 5,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: TextField(
                              controller: _subjectController,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                color:
                                    isDark ? Colors.white : Color(0xFF1E293B),
                              ),
                              decoration: InputDecoration(
                                hintText: "Subject",
                                hintStyle: GoogleFonts.poppins(
                                  color:
                                      isDark
                                          ? Colors.white60
                                          : Color(0xFF94A3B8),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 16),

                          // Message body
                          Container(
                            height: screenHeight * 0.25,
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Color(0xFF2A2D3E)
                                      : Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 5,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: TextField(
                              controller: _bodyController,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                color:
                                    isDark ? Colors.white : Color(0xFF1E293B),
                              ),
                              decoration: InputDecoration(
                                hintText: "Write your message here...",
                                hintStyle: GoogleFonts.poppins(
                                  color:
                                      isDark
                                          ? Colors.white60
                                          : Color(0xFF94A3B8),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              onChanged: (text) {
                                setState(() {
                                  _isComposing = text.isNotEmpty;
                                });
                              },
                            ),
                          ),

                          SizedBox(height: 20),

                          // Selected Image Display (Add this section)
                          if (_image != null)
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    isDark
                                        ? Color(0xFF2A2D3E)
                                        : Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primaryGradient.colors.first
                                      .withOpacity(0.3),
                                ),
                              ),
                              padding: EdgeInsets.all(16),
                              margin: EdgeInsets.only(bottom: 20),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      _image!,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Selected Image",
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color:
                                                isDark
                                                    ? Colors.white
                                                    : Color(0xFF1E293B),
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Attached image",
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color:
                                                isDark
                                                    ? Colors.white60
                                                    : Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      color:
                                          isDark
                                              ? Colors.white60
                                              : Color(0xFF64748B),
                                      size: 20,
                                    ),
                                    onPressed: _removeImage,
                                  ),
                                ],
                              ),
                            ),

                          // Attachment section
                          if (_attachmentPath != null)
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    isDark
                                        ? Color(0xFF2A2D3E)
                                        : Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primaryGradient.colors.first
                                      .withOpacity(0.3),
                                ),
                              ),
                              padding: EdgeInsets.all(16),
                              margin: EdgeInsets.only(bottom: 20),
                              child: Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: primaryGradient.colors.first
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.insert_drive_file,
                                      color: primaryGradient.colors.first,
                                      size: 24,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _attachmentPath!.split('/').last,
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color:
                                                isDark
                                                    ? Colors.white
                                                    : Color(0xFF1E293B),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Attached file",
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color:
                                                isDark
                                                    ? Colors.white60
                                                    : Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      color:
                                          isDark
                                              ? Colors.white60
                                              : Color(0xFF64748B),
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _attachmentPath = null;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),

                          // Action buttons - row of 3 options
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildActionButton(
                                onTap: _pickFile,
                                icon: Icons.attach_file,
                                label: "Attach",
                                isDark: isDark,
                              ),
                              _buildActionButton(
                                onTap: _pickImage, // Use the new function
                                icon: Icons.photo,
                                label: "Photos",
                                isDark: isDark,
                              ),
                              _buildActionButton(
                                onTap: () {},
                                label: "Save Draft",
                                icon: Icons.save_outlined,
                                isDark: isDark,
                              ),
                            ],
                          ),

                          // Send button below the 3 options
                          SizedBox(height: 24),
                          Center(
                            child: Container(
                              width: screenWidth * 0.5, // 50% of screen width
                              height: 55,
                              decoration: BoxDecoration(
                                gradient: primaryGradient,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryGradient.colors.first
                                        .withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: MaterialButton(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: _sendEmail,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.send,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "Send Email",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final buttonPadding =
        isSmallScreen
            ? EdgeInsets.symmetric(horizontal: 8, vertical: 6)
            : EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: buttonPadding,
        decoration: BoxDecoration(
          color: isDark ? Color(0xFF2A2D3E) : Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isDark ? Colors.white70 : Color(0xFF64748B),
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: isSmallScreen ? 11 : 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
