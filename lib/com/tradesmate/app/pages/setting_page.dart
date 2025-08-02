import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/pages/privacy%20and%20policy.dart';

import '../provider/language_provider.dart';
import '../shared/ widgets/language_dropdown_widget.dart';
import '../utils/app_localizations.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _emailUpdatesEnabled = true;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLanguage = languageProvider.currentLanguage.code;

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF121212) : const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        elevation: 0,
        title: Text(
          AppLocalizations.translate('settings', currentLanguage),
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Notifications Section
              _buildSectionTitle(
                context,
                AppLocalizations.translate('notifications', currentLanguage),
              ),
              const SizedBox(height: 12),
              _buildSettingToggle(
                context,
                AppLocalizations.translate(
                  'push_notifications',
                  currentLanguage,
                ),
                AppLocalizations.translate(
                  'push_notifications_desc',
                  currentLanguage,
                ),
                Icons.notifications_outlined,
                const Color(0xFF6366F1),
                _notificationsEnabled,
                (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });

                  // Show feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value
                            ? AppLocalizations.translate(
                              'push_notifications_enabled',
                              currentLanguage,
                            )
                            : AppLocalizations.translate(
                              'push_notifications_disabled',
                              currentLanguage,
                            ),
                      ),
                      duration: const Duration(seconds: 2),
                      backgroundColor: const Color(0xFF6366F1),
                    ),
                  );
                },
              ),
              _buildSettingToggle(
                context,
                AppLocalizations.translate('email_updates', currentLanguage),
                AppLocalizations.translate(
                  'email_updates_desc',
                  currentLanguage,
                ),
                Icons.email_outlined,
                const Color(0xFF10B981),
                _emailUpdatesEnabled,
                (value) {
                  setState(() {
                    _emailUpdatesEnabled = value;
                  });

                  // Show feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        value
                            ? AppLocalizations.translate(
                              'email_updates_enabled',
                              currentLanguage,
                            )
                            : AppLocalizations.translate(
                              'email_updates_disabled',
                              currentLanguage,
                            ),
                      ),
                      duration: const Duration(seconds: 2),
                      backgroundColor: const Color(0xFF10B981),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Language Section
              _buildSectionTitle(
                context,
                AppLocalizations.translate('language', currentLanguage),
              ),
              const SizedBox(height: 12),
              _buildLanguageSection(context, isDarkMode),

              const SizedBox(height: 24),

              // Security Section
              _buildSectionTitle(
                context,
                AppLocalizations.translate('security', currentLanguage),
              ),
              const SizedBox(height: 12),
              _buildActionCard(
                context,
                AppLocalizations.translate('change_password', currentLanguage),
                AppLocalizations.translate(
                  'change_password_desc',
                  currentLanguage,
                ),
                Icons.lock_outline,
                const Color(0xFFEF4444),
                () {
                  // Navigate to change password screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.translate(
                          'change_password_coming_soon',
                          currentLanguage,
                        ),
                      ),
                      backgroundColor: const Color(0xFFEF4444),
                    ),
                  );
                },
              ),
              _buildActionCard(
                context,
                AppLocalizations.translate('two_factor_auth', currentLanguage),
                AppLocalizations.translate(
                  'two_factor_auth_desc',
                  currentLanguage,
                ),
                Icons.security_outlined,
                const Color(0xFFF59E0B),
                () {
                  // Navigate to 2FA screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.translate(
                          'two_factor_auth_coming_soon',
                          currentLanguage,
                        ),
                      ),
                      backgroundColor: const Color(0xFFF59E0B),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Privacy Section
              _buildSectionTitle(
                context,
                AppLocalizations.translate('privacy', currentLanguage),
              ),
              const SizedBox(height: 12),
              _buildActionCard(
                context,
                AppLocalizations.translate('privacy_policy', currentLanguage),
                AppLocalizations.translate(
                  'privacy_policy_desc',
                  currentLanguage,
                ),
                Icons.policy_outlined,
                const Color(0xFF64748B),
                () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder:
                          (context, animation, secondaryAnimation) =>
                              const PrivacyPolicyPage(),
                      transitionsBuilder: (
                        context,
                        animation,
                        secondaryAnimation,
                        child,
                      ) {
                        return SlideTransition(
                          position: animation.drive(
                            Tween(
                              begin: const Offset(1.0, 0.0),
                              end: Offset.zero,
                            ),
                          ),
                          child: child,
                        );
                      },
                    ),
                  );
                },
              ),
              _buildActionCard(
                context,
                AppLocalizations.translate('data_storage', currentLanguage),
                AppLocalizations.translate(
                  'data_storage_desc',
                  currentLanguage,
                ),
                Icons.storage_outlined,
                const Color(0xFF8B5CF6),
                () {
                  // Navigate to data & storage screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.translate(
                          'data_storage_coming_soon',
                          currentLanguage,
                        ),
                      ),
                      backgroundColor: const Color(0xFF8B5CF6),
                    ),
                  );
                },
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingToggle(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    bool value,
    Function(bool) onChanged,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SwitchListTile(
          secondary: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          title: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDarkMode ? Colors.white60 : Colors.black54,
            ),
          ),
          value: value,
          activeColor: const Color(0xFF6366F1),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLanguageSection(BuildContext context, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B5CF6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.language_rounded,
                    size: 22,
                    color: Color(0xFF8B5CF6),
                  ),
                ),
                const SizedBox(width: 16),
                Consumer<LanguageProvider>(
                  builder: (context, languageProvider, child) {
                    return Text(
                      AppLocalizations.translate(
                        'app_language',
                        languageProvider.currentLanguage.code,
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Use the new LanguageDropdownWidget
            LanguageDropdownWidget(isDarkMode: isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: iconColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: isDarkMode ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDarkMode ? Colors.white38 : Colors.black26,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
