import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/business.dart';
import '../provider/business_provider.dart';
import 'business/business.dart';
import 'business_test_screen.dart';

class BusinessManagementScreen extends StatefulWidget {
  const BusinessManagementScreen({Key? key}) : super(key: key);

  @override
  State<BusinessManagementScreen> createState() => _BusinessManagementScreenState();
}

class _BusinessManagementScreenState extends State<BusinessManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BusinessProvider>(context, listen: false);
      if (provider.businesses.isEmpty) {
        provider.loadBusinesses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;

    return Consumer<BusinessProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          body: provider.isLoading
              ? const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
            ),
          )
              : provider.error != null
              ? Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: screenWidth * 0.16, color: const Color(0xFFEF4444)),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    provider.error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  ElevatedButton(
                    onPressed: () => provider.reloadBusinesses(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.08,
                        vertical: screenHeight * 0.015,
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
              : Stack(
            children: [
              // Blue gradient header background
              Container(
                height: screenHeight * 0.35,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                ),
              ),
              // Content
              SafeArea(
                child: Column(
                  children: [
                    // AppBar
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.01,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back, color: Colors.white, size: screenWidth * 0.06),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(Icons.refresh, color: Colors.white, size: screenWidth * 0.06),
                            onPressed: () => provider.reloadBusinesses(),
                          ),
                        ],
                      ),
                    ),
                    // Title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                      child: Column(
                        children: [
                          Text(
                            'Business',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.95),
                              fontSize: screenWidth * 0.045,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Text(
                            'Management Hub',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenWidth * 0.065,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.025),
                          // Business Card
                          if (provider.activeBusiness != null)
                            _buildActiveBusinessCard(provider.activeBusiness!, provider, screenWidth, screenHeight, isSmallScreen),
                        ],
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.025),
                    // Scrollable content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(screenWidth * 0.05),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildQuickStats(provider, screenWidth, screenHeight, isSmallScreen),
                            SizedBox(height: screenHeight * 0.025),
                            Text(
                              'Management',
                              style: TextStyle(
                                fontSize: screenWidth * 0.038,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            _buildManagementOptions(provider, screenWidth, screenHeight, isSmallScreen),
                            SizedBox(height: screenHeight * 0.03),
                          ],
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

  Widget _buildActiveBusinessCard(Business business, BusinessProvider provider, double screenWidth, double screenHeight, bool isSmallScreen) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: screenWidth * 0.12,
                height: screenWidth * 0.12,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1),
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                ),
                child: Icon(
                  Icons.business,
                  color: Colors.white,
                  size: screenWidth * 0.06,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.businessName,
                      style: TextStyle(
                        fontSize: screenWidth * 0.042,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.025,
                  vertical: screenHeight * 0.006,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(screenWidth * 0.015),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.settings, size: screenWidth * 0.03, color: const Color(0xFF6366F1)),
                    SizedBox(width: screenWidth * 0.01),
                    Text(
                      business.tradeTypeLabel.toLowerCase(),
                      style: TextStyle(
                        fontSize: screenWidth * 0.028,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6366F1),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.025,
                  vertical: screenHeight * 0.006,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(screenWidth * 0.015),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_outline, size: screenWidth * 0.03, color: const Color(0xFF6B7280)),
                    SizedBox(width: screenWidth * 0.01),
                    Text(
                      provider.currentUserRole?.toUpperCase() ?? 'MEMBER',
                      style: TextStyle(
                        fontSize: screenWidth * 0.028,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showBusinessSelector(provider, screenWidth, screenHeight, isSmallScreen),
              icon: Icon(
                Icons.sync_alt,
                size: screenWidth * 0.045,
                color: const Color(0xFF6366F1),
              ),
              label: Text(
                'SWITCH BUSINESS',
                style: TextStyle(
                  fontSize: screenWidth * 0.032,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: const Color(0xFF6366F1),
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
                side: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BusinessProvider provider, double screenWidth, double screenHeight, bool isSmallScreen) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            '${provider.members.length}',
            'Team',
            'Members',
            Icons.people_outline,
            const Color(0xFF6366F1),
            screenWidth,
            screenHeight,
            isSmallScreen,
          ),
        ),
        SizedBox(width: screenWidth * 0.04),
        Expanded(
          child: _buildStatCard(
            'Active',
            'Settings',
            '',
            Icons.settings_outlined,
            const Color(0xFF6366F1),
            screenWidth,
            screenHeight,
            isSmallScreen,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String value,
      String label1,
      String label2,
      IconData icon,
      Color color,
      double screenWidth,
      double screenHeight,
      bool isSmallScreen,
      ) {
    return Container(
      constraints: BoxConstraints(
        minHeight: screenHeight * 0.14,
        maxHeight: screenHeight * 0.14,
      ),
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: screenWidth * 0.075),
            SizedBox(height: screenHeight * 0.008),
            Text(
              value,
              style: TextStyle(
                fontSize: screenWidth * 0.06,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
            SizedBox(height: screenHeight * 0.002),
            Text(
              label1,
              style: TextStyle(
                fontSize: screenWidth * 0.03,
                color: const Color(0xFF6B7280),
              ),
              textAlign: TextAlign.center,
            ),
            if (label2.isNotEmpty)
              Text(
                label2,
                style: TextStyle(
                  fontSize: screenWidth * 0.03,
                  color: const Color(0xFF6B7280),
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementOptions(BusinessProvider provider, double screenWidth, double screenHeight, bool isSmallScreen) {
    final options = [
      _ManagementOptionData(
        title: 'Business Profile',
        subtitle: 'View information',
        icon: Icons.info_outline,
        color: const Color(0xFF6366F1),
        badge: null,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BusinessProfileScreen()),
        ),
      ),
      _ManagementOptionData(
        title: 'Business Settings',
        subtitle: 'Tax & numbering',
        icon: Icons.settings_outlined,
        color: const Color(0xFF6366F1),
        badge: null,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BusinessSettingsScreen()),
        ),
      ),
      _ManagementOptionData(
        title: 'Team Members',
        subtitle: 'Manage access',
        icon: Icons.people_outline,
        color: const Color(0xFF6366F1),
        badge: '${provider.members.length}',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TeamManagementScreen()),
        ),
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildManagementOption(options[i], screenWidth, screenHeight, isSmallScreen),
          ),
          if (i < options.length - 1)
            SizedBox(height: screenHeight * 0.015),
        ],
      ],
    );
  }

  Widget _buildManagementOption(_ManagementOptionData data, double screenWidth, double screenHeight, bool isSmallScreen) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(screenWidth * 0.04),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.035),
        child: Row(
          children: [
            Container(
              width: screenWidth * 0.11,
              height: screenWidth * 0.11,
              decoration: BoxDecoration(
                color: data.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(screenWidth * 0.025),
              ),
              child: Icon(
                data.icon,
                color: data.color,
                size: screenWidth * 0.055,
              ),
            ),
            SizedBox(width: screenWidth * 0.035),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: TextStyle(
                      fontSize: screenWidth * 0.038,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.003),
                  Text(
                    data.subtitle,
                    style: TextStyle(
                      fontSize: screenWidth * 0.032,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (data.badge != null) ...[
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.025,
                      vertical: screenHeight * 0.006,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(screenWidth * 0.035),
                    ),
                    child: Text(
                      data.badge!,
                      style: TextStyle(
                        fontSize: screenWidth * 0.032,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                ],
                Icon(
                  Icons.chevron_right,
                  color: const Color(0xFF9CA3AF),
                  size: screenWidth * 0.055,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBusinessSelector(BusinessProvider provider, double screenWidth, double screenHeight, bool isSmallScreen) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(screenWidth * 0.05)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: screenHeight * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.05),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Business',
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: const Color(0xFF6B7280), size: screenWidth * 0.06),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  itemCount: provider.businesses.length,
                  itemBuilder: (context, index) {
                    final business = provider.businesses[index];
                    final isActive = business.id == provider.activeBusiness?.id;

                    return Container(
                      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: isActive ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB),
                          width: isActive ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(screenWidth * 0.03),
                        leading: Container(
                          width: screenWidth * 0.12,
                          height: screenWidth * 0.12,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF3F4F6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.business,
                            color: const Color(0xFF6B7280),
                            size: screenWidth * 0.06,
                          ),
                        ),
                        title: Text(
                          business.businessName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: screenWidth * 0.038,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: screenHeight * 0.005),
                            Text(
                              business.tradeTypeLabel,
                              style: TextStyle(
                                fontSize: screenWidth * 0.032,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                            if (business.city != null) ...[
                              SizedBox(height: screenHeight * 0.003),
                              Text(
                                business.city!,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.03,
                                  color: const Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ],
                        ),
                        trailing: isActive
                            ? Icon(
                          Icons.check_circle,
                          color: const Color(0xFF10B981),
                          size: screenWidth * 0.06,
                        )
                            : null,
                        onTap: () {
                          provider.setActiveBusiness(business);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ManagementOptionData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String? badge;
  final VoidCallback? onTap;

  const _ManagementOptionData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.badge,
    this.onTap,
  });
}