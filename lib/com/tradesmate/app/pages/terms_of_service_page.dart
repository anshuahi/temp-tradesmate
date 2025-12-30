import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsOfServicePage extends StatefulWidget {
  const TermsOfServicePage({Key? key}) : super(key: key);

  @override
  State<TermsOfServicePage> createState() => _TermsOfServicePageState();
}

class _TermsOfServicePageState extends State<TermsOfServicePage> {
  bool _acceptedTerms = false;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context),
        body: _buildContent(context),
        bottomNavigationBar: _buildAcceptButton(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Terms of Service',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      centerTitle: true,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 180,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: kToolbarHeight),
                const Icon(
                  Icons.description_outlined,
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Text(
                  'Effective: ${_formatDate(DateTime(2023, 6, 15))}',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    title: '1. Acceptance of Terms',
                    content:
                        'By accessing or using our services, you agree to be bound by these Terms. If you do not agree, you may not use our services.',
                  ),
                  _buildSection(
                    title: '2. Account Responsibilities',
                    content:
                        'When creating an account, you must provide accurate information and maintain account security:',
                    bullets: const [
                      'You are responsible for all activities under your account',
                      'You must immediately notify us of any unauthorized use',
                      'We reserve the right to refuse service to anyone',
                    ],
                  ),
                  _buildSection(
                    title: '3. Acceptable Use',
                    content: 'You agree not to:',
                    bullets: const [
                      'Violate any laws or third-party rights',
                      'Use the service for fraudulent or harmful purposes',
                      'Attempt to gain unauthorized access to our systems',
                      'Interfere with other users\' enjoyment of the service',
                    ],
                  ),
                  _buildSection(
                    title: '4. Intellectual Property',
                    content:
                        'All content, trademarks, and proprietary information belong to us or our licensors:',
                    bullets: const [
                      'You may not copy, modify, or create derivative works',
                      'Unauthorized use may result in termination',
                      'User-generated content remains your property',
                    ],
                  ),
                  _buildSection(
                    title: '5. Limitation of Liability',
                    content:
                        'To the maximum extent permitted by law, we shall not be liable for:',
                    bullets: const [
                      'Any indirect, incidental, or consequential damages',
                      'Loss of data, profits, or business opportunities',
                      'Damages resulting from third-party services',
                    ],
                  ),
                  _buildSection(
                    title: '6. Termination',
                    content:
                        'We may terminate or suspend your access immediately:',
                    bullets: const [
                      'For violation of these Terms',
                      'For legal or regulatory reasons',
                      'At our sole discretion, without notice',
                    ],
                  ),
                  _buildSection(
                    title: '7. Governing Law',
                    content:
                        'These Terms shall be governed by the laws of the State of California, without regard to conflict of law principles.',
                  ),
                  const SizedBox(height: 80), // Space for the bottom button
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required String content,
    List<String>? bullets,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFFFF6B6B),
          ),
        ),
        const SizedBox(height: 8),
        Text(content, style: const TextStyle(fontSize: 15, height: 1.5)),
        if (bullets != null) ...[
          const SizedBox(height: 8),
          ...bullets.map(
            (bullet) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(
                    child: Text(
                      bullet,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAcceptButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: _acceptedTerms,
            onChanged:
                (value) => setState(() => _acceptedTerms = value ?? false),
            activeColor: const Color(0xFFFF6B6B),
          ),
          const Expanded(
            child: Text(
              'I have read and agree to the Terms of Service',
              style: TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _acceptedTerms ? () => _onAcceptTerms(context) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)} ${date.year}';
  }

  String _getMonthName(int month) {
    return const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ][month - 1];
  }

  void _onAcceptTerms(BuildContext context) {
    // In a real app, you would save this acceptance
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terms of Service accepted'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
