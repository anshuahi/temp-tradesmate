import 'package:flutter/material.dart';

/// TradesMate Privacy Policy Page
/// - Brand colors used:
///   Teal:      #11BBC7
///   LightGray: #F6FAFA
///   DarkBlue:  #102539
/// - Self-contained single file. No external packages required.
/// - Includes a Table of Contents with tap-to-scroll, section cards, bullets,
///   and a collapsible Play Store Data Safety Summary.
/// - Copy-friendly (SelectableText) for all long-form content.

class PrivacyPolicyPage extends StatelessWidget {
  PrivacyPolicyPage({super.key});

  // Brand Colors
  static const kTeal = Color(0xFF11BBC7);
  static const kLightGray = Color(0xFFF6FAFA);
  static const kDarkBlue = Color(0xFF102539);

  // Section Keys for TOC navigation
  final _keys = {
    'intro': GlobalKey(),
    'info': GlobalKey(),
    'use': GlobalKey(),
    'storage': GlobalKey(),
    'sharing': GlobalKey(),
    'rights': GlobalKey(),
    'retention': GlobalKey(),
    'children': GlobalKey(),
    'intl': GlobalKey(),
    'updates': GlobalKey(),
    'contact': GlobalKey(),
    'datasafety': GlobalKey(),
  };

  final _scrollController = ScrollController();

  Future<void> _scrollTo(GlobalKey key) async {
    final ctx = key.currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
        alignment: 0.05,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final titleStyle = theme.textTheme.headlineSmall?.copyWith(
      color: kDarkBlue,
      fontWeight: FontWeight.w700,
    );

    final h2Style = theme.textTheme.titleLarge?.copyWith(
      color: kDarkBlue,
      fontWeight: FontWeight.w700,
    );

    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      height: 1.5,
      color: Colors.black87,
    );

    return Scaffold(
      backgroundColor: kLightGray,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kDarkBlue,
        elevation: 0.6,
        centerTitle: true,
        title: const Text('Privacy Policy'),
      ),
      body: SafeArea(
        child: Scrollbar(
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Card
                _HeaderCard(
                  key: _keys['intro'],
                  titleStyle: titleStyle,
                  bodyStyle: bodyStyle,
                ),

                const SizedBox(height: 12),

                // Table of Contents
                _SectionCard(
                  icon: Icons.menu_book_rounded,
                  title: 'Contents',
                  titleStyle: h2Style,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _TocChip('Introduction', () => _scrollTo(_keys['intro']!)),
                      _TocChip('1. Information We Collect', () => _scrollTo(_keys['info']!)),
                      _TocChip('2. How We Use Your Information', () => _scrollTo(_keys['use']!)),
                      _TocChip('3. Data Storage & Security', () => _scrollTo(_keys['storage']!)),
                      _TocChip('4. Data Sharing & Third-Party Services', () => _scrollTo(_keys['sharing']!)),
                      _TocChip('5. User Rights', () => _scrollTo(_keys['rights']!)),
                      _TocChip('6. Data Retention', () => _scrollTo(_keys['retention']!)),
                      _TocChip('7. Children’s Privacy', () => _scrollTo(_keys['children']!)),
                      _TocChip('8. International Data Transfers', () => _scrollTo(_keys['intl']!)),
                      _TocChip('9. Updates to This Policy', () => _scrollTo(_keys['updates']!)),
                      _TocChip('10. Contact Us', () => _scrollTo(_keys['contact']!)),
                      _TocChip('Play Store Data Safety Summary', () => _scrollTo(_keys['datasafety']!)),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 1. Information We Collect
                _SectionCard(
                  key: _keys['info'],
                  icon: Icons.info_outline_rounded,
                  title: '1. Information We Collect',
                  titleStyle: h2Style,
                  child: _buildInfoWeCollect(bodyStyle),
                ),

                const SizedBox(height: 12),

                // 2. How We Use Your Information
                _SectionCard(
                  key: _keys['use'],
                  icon: Icons.settings_suggest_rounded,
                  title: '2. How We Use Your Information',
                  titleStyle: h2Style,
                  child: _Bullets(bodyStyle: bodyStyle, bullets: const [
                    'Enable the AI voice agent to answer calls, schedule jobs, manage customer interactions, and provide call summaries for your trades business.',
                    'Generate accurate call transcripts and improve AI performance (using anonymized data where possible).',
                    'Provide customer support and resolve technical issues.',
                    'Analyze usage patterns to enhance app performance (optional analytics can be disabled).',
                    'Detect and prevent fraud or unauthorized access.',
                    'Comply with legal obligations, such as responding to lawful requests.',
                    'We do not sell, rent, or share your personal information or customer data with third parties for marketing or advertising purposes.',
                  ]),
                ),

                const SizedBox(height: 12),

                // 3. Data Storage & Security
                _SectionCard(
                  key: _keys['storage'],
                  icon: Icons.lock_outline_rounded,
                  title: '3. Data Storage & Security',
                  titleStyle: h2Style,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bullet(bodyStyle: bodyStyle, text: 'Storage: Data is stored on encrypted servers hosted by trusted third-party providers.'),
                      _Bullet(bodyStyle: bodyStyle, text: 'Voice & Customer Data: Voice recordings, transcripts, and customer data are securely processed and accessible only to authorized personnel for service delivery and AI improvement.'),
                      _Bullet(bodyStyle: bodyStyle, text: 'Security Measures: We use industry-standard protections, including encryption in transit and at rest, access controls, and regular security audits.'),
                      _Bullet(bodyStyle: bodyStyle, text: 'Limitations: No system is 100% secure, and we cannot guarantee absolute security, but we take reasonable steps to protect your data.'),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 4. Data Sharing & Third-Party Services
                _SectionCard(
                  key: _keys['sharing'],
                  icon: Icons.share_rounded,
                  title: '4. Data Sharing & Third-Party Services',
                  titleStyle: h2Style,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bullet(bodyStyle: bodyStyle, text: 'Service Providers: Trusted third parties (e.g., cloud hosting, analytics, payment processors) that support app functionality. These providers are bound by contracts to protect your data and may have their own privacy policies (linked where applicable).'),
                      _Bullet(bodyStyle: bodyStyle, text: 'Legal Compliance: If required by law, regulation, or court order (e.g., subpoenas or government requests).'),
                      _Bullet(bodyStyle: bodyStyle, text: 'Business Transfers: In the event of a merger, acquisition, or sale of assets, your data may be transferred with prior notice.'),
                      _Bullet(bodyStyle: bodyStyle, text: 'Google Play Services: Data required for Play Store functionality, such as crash reports or in-app purchase details, is shared with Google as per their policies.'),
                      const SizedBox(height: 8),
                      SelectableText(
                        'We do not share voice recordings, call data, or customer information with advertisers or unrelated third parties.',
                        style: bodyStyle,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 5. User Rights
                _SectionCard(
                  key: _keys['rights'],
                  icon: Icons.verified_user_rounded,
                  title: '5. User Rights',
                  titleStyle: h2Style,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        'Under laws like GDPR (EU), CCPA (California), or other regional regulations, you may have rights to:',
                        style: bodyStyle,
                      ),
                      const SizedBox(height: 8),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'Access: View the personal data we hold about you or your customers.',
                        'Correction: Update inaccurate or incomplete data.',
                        'Deletion: Request deletion of your data (e.g., account, voice recordings, customer data).',
                        'Data Portability: Obtain a copy of your data in a structured format.',
                        'Restriction/Objection: Limit or object to certain data processing.',
                        'Withdraw Consent: Opt out of voice recording or optional analytics via app settings.',
                      ]),
                      const SizedBox(height: 8),
                      SelectableText(
                        'To exercise these rights, contact us at support@tradesmate.ai. We will respond within 30 days (or as required by law).',
                        style: bodyStyle,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 6. Data Retention
                _SectionCard(
                  key: _keys['retention'],
                  icon: Icons.schedule_rounded,
                  title: '6. Data Retention',
                  titleStyle: h2Style,
                  child: _Bullets(bodyStyle: bodyStyle, bullets: const [
                    'Account Information: Retained as long as your account is active or as needed to provide services.',
                    'Voice Recordings & Transcripts: Stored for up to 90 days to deliver services (e.g., call summaries) unless you request earlier deletion.',
                    'Customer/Leads Data: Retained until you delete it or your account is terminated.',
                    'Deleted Data: Permanently removed from active systems within 30 days of a deletion request, except where required by law.',
                  ]),
                ),

                const SizedBox(height: 12),

                // 7. Children’s Privacy
                _SectionCard(
                  key: _keys['children'],
                  icon: Icons.child_care_rounded,
                  title: '7. Children’s Privacy',
                  titleStyle: h2Style,
                  child: SelectableText(
                    'TradesMate is not intended for children under 13 (or the applicable age in your region, e.g., 16 under GDPR). '
                        'We do not knowingly collect personal data from children. If we discover such data, we will promptly delete it. '
                        'Contact us at support@tradesmate.ai if you believe we have collected a child’s data.',
                    style: bodyStyle,
                  ),
                ),

                const SizedBox(height: 12),

                // 8. International Data Transfers
                _SectionCard(
                  key: _keys['intl'],
                  icon: Icons.public_rounded,
                  title: '8. International Data Transfers',
                  titleStyle: h2Style,
                  child: SelectableText(
                    'If you use TradesMate from outside our primary hosting region (e.g., United States), your data may be transferred across borders. '
                        'We use safeguards like Standard Contractual Clauses (SCCs) to ensure compliance with international privacy laws.',
                    style: bodyStyle,
                  ),
                ),

                const SizedBox(height: 12),

                // 9. Updates to This Policy
                _SectionCard(
                  key: _keys['updates'],
                  icon: Icons.update_rounded,
                  title: '9. Updates to This Policy',
                  titleStyle: h2Style,
                  child: SelectableText(
                    'We may update this Privacy Policy to reflect changes in our practices or legal requirements. '
                        'We will notify you of significant changes via in-app notifications, email, or by updating the “Effective Date” at the top. '
                        'Please review this policy periodically.',
                    style: bodyStyle,
                  ),
                ),

                const SizedBox(height: 12),

                // 10. Contact Us
                _SectionCard(
                  key: _keys['contact'],
                  icon: Icons.mail_outline_rounded,
                  title: '10. Contact Us',
                  titleStyle: h2Style,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LabeledLine(label: 'TradesMate Privacy Team', value: '—', bodyStyle: bodyStyle),
                      _LabeledLine(label: 'Email', value: 'support@tradesmate.ai', bodyStyle: bodyStyle),
                      _LabeledLine(label: 'Website', value: 'www.tradesmate.ai', bodyStyle: bodyStyle),
                      _LabeledLine(label: 'Mailing Address', value: 'admin@tradesmate.ai', bodyStyle: bodyStyle),
                      const SizedBox(height: 8),
                      SelectableText(
                        'This Privacy Policy is accessible via our app and website at www.tradesmate.ai/privacy-policy.',
                        style: bodyStyle,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Play Store Data Safety Summary (Collapsible)
                _ExpandableCard(
                  key: _keys['datasafety'],
                  icon: Icons.shield_outlined,
                  title: 'Play Store Data Safety Summary',
                  titleStyle: h2Style,
                  headerBadge: 'Google Play Console',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Subheader('TradesMate Data Safety Summary', bodyStyle),
                      const SizedBox(height: 8),
                      _SubsectionTitle('Data Collected', bodyStyle),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'Personal Info: Name, email, phone number, business details (for account creation).',
                        'Audio: Voice recordings and transcripts (for AI handling of business calls).',
                        'App Activity: Call metadata (e.g., duration, timestamps), app usage data (optional analytics).',
                        'Customer Data: Names, phone numbers, service requests (user-provided or collected during AI-handled calls with consent).',
                        'Device Info: Device type, OS, crash reports, performance logs.',
                      ]),
                      const SizedBox(height: 8),
                      _SubsectionTitle('Data Usage', bodyStyle),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'To enable AI voice agent to handle calls, schedule jobs, and manage customers.',
                        'To improve AI models and app performance (anonymized where possible).',
                        'For customer support, analytics (optional), and legal compliance.',
                      ]),
                      const SizedBox(height: 8),
                      _SubsectionTitle('Data Sharing', bodyStyle),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'Shared with trusted service providers (e.g., cloud hosting, analytics) under strict contracts.',
                        'Shared with Google for Play Store services (e.g., in-app purchases, crash reporting).',
                        'Shared if required by law or during business transfers.',
                        'Not shared with advertisers or unrelated third parties.',
                      ]),
                      const SizedBox(height: 8),
                      _SubsectionTitle('Data Security', bodyStyle),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'Encrypted in transit and at rest; industry-standard protections applied.',
                      ]),
                      const SizedBox(height: 8),
                      _SubsectionTitle('User Choices', bodyStyle),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'Opt out of voice recordings or optional analytics in app settings.',
                        'Request access, correction, or deletion of data at Admin@tradesmate.ai.',
                      ]),
                      const SizedBox(height: 8),
                      _SubsectionTitle('Retention', bodyStyle),
                      _Bullets(bodyStyle: bodyStyle, bullets: const [
                        'Voice data retained for up to 90 days; account/customer data retained until account deletion or user request.',
                      ]),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Footer / Back to top
                Center(
                  child: TextButton.icon(
                    onPressed: () => _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeInOut,
                    ),
                    icon: const Icon(Icons.keyboard_arrow_up_rounded),
                    label: const Text('Back to top'),
                    style: TextButton.styleFrom(foregroundColor: kDarkBlue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Section Builders ----------

  static Widget _buildInfoWeCollect(TextStyle? bodyStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          'We collect the following information to enable TradesMate’s AI to handle business calls and related tasks. '
              'Some data is required for core functionality, while other data collection is optional.',
          style: bodyStyle,
        ),
        const SizedBox(height: 12),
        _SubsectionTitle('a. User-Provided Information (Required for Account Creation)', bodyStyle),
        _Bullets(bodyStyle: bodyStyle, bullets: const [
          'Name, email address, phone number, and business details (e.g., company name, address).',
          'Account credentials (username, password) for login and authentication.',
        ]),
        const SizedBox(height: 12),
        _SubsectionTitle('b. Voice & Call Data (Required for AI Call Handling)', bodyStyle),
        _Bullets(bodyStyle: bodyStyle, bullets: const [
          'Voice recordings and transcripts of calls handled by our AI voice agent, which answers incoming/outgoing calls, schedules appointments, and manages customer interactions on your behalf.',
          'Call metadata, such as call duration, timestamps, and caller ID (if you grant permission via device settings).',
          'Note: Microphone and phone permissions are required for the AI to handle calls. You can disable voice recording in app settings, but this will limit call-handling features.',
        ]),
        const SizedBox(height: 12),
        _SubsectionTitle('c. Device & Usage Information (Required and Optional)', bodyStyle),
        _Bullets(bodyStyle: bodyStyle, bullets: const [
          'Required: Device type, operating system, app version, and unique device identifiers to ensure app functionality and security.',
          'Optional: Log data (e.g., IP address, browser type, crash reports, performance metrics) for analytics and app improvement. You can opt out of optional data collection in app settings.',
        ]),
        const SizedBox(height: 12),
        _SubsectionTitle('d. Customer/Leads Data (User-Provided or Collected via Calls)', bodyStyle),
        _Bullets(bodyStyle: bodyStyle, bullets: const [
          'Information about your customers or leads (e.g., names, phone numbers, service requests, notes) provided by you or collected during AI-handled calls with your consent.',
          'Note: By using TradesMate, you confirm you have permission to collect and process customer data shared during calls.',
        ]),
        const SizedBox(height: 12),
        _SubsectionTitle('e. Google Play Services Data (Required for Play Store)', bodyStyle),
        _Bullets(bodyStyle: bodyStyle, bullets: const [
          'Data related to in-app purchases, crash reporting, or app performance via Google Play services (e.g., Play Console analytics).',
        ]),
      ],
    );
  }
}

// ---------- Reusable UI Components ----------

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    super.key,
    required this.titleStyle,
    required this.bodyStyle,
  });

  final TextStyle? titleStyle;
  final TextStyle? bodyStyle;

  static const kTeal = Color(0xFF11BBC7);
  static const kDarkBlue = Color(0xFF102539);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _deco,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _Badge(text: 'Effective Date: August 19, 2025'),
          const SizedBox(height: 8),
          Text('Privacy Policy for TradesMate', style: titleStyle),
          const SizedBox(height: 8),
          SelectableText(
            'TradesMate (“we”, “our”, “us”) is committed to protecting your privacy. This Privacy Policy explains how we '
                'collect, use, store, share, and safeguard your information when you use our mobile application and services '
                '(“TradesMate”), an AI-powered app designed for trades businesses to manage calls, appointments, and customer '
                'interactions through an AI voice agent. By using TradesMate, you agree to this Privacy Policy.',
            style: bodyStyle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: kTeal.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kTeal.withOpacity(0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.privacy_tip_outlined, color: kDarkBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: SelectableText(
                    'We do not sell, rent, or share your personal information or customer data with third parties for marketing or advertising purposes.',
                    style: bodyStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static BoxDecoration get _deco => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.black12),
    boxShadow: const [
      BoxShadow(blurRadius: 18, spreadRadius: -8, offset: Offset(0, 10), color: Color(0x1A000000)),
    ],
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.titleStyle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final TextStyle? titleStyle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _HeaderCard._deco,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF102539)),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: titleStyle)),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ExpandableCard extends StatefulWidget {
  const _ExpandableCard({
    super.key,
    required this.icon,
    required this.title,
    required this.titleStyle,
    required this.child,
    this.headerBadge,
  });

  final IconData icon;
  final String title;
  final TextStyle? titleStyle;
  final Widget child;
  final String? headerBadge;

  @override
  State<_ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<_ExpandableCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _HeaderCard._deco,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Icon(widget.icon, color: const Color(0xFF102539)),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.title, style: widget.titleStyle)),
                if (widget.headerBadge != null) _Badge(text: widget.headerBadge!),
                const SizedBox(width: 6),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 8),
            widget.child,
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});
  final String text;

  static const kTeal = Color(0xFF11BBC7);
  static const kDarkBlue = Color(0xFF102539);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: kTeal.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: kTeal.withOpacity(0.45)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: kDarkBlue,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _TocChip extends StatelessWidget {
  const _TocChip(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  static const kDarkBlue = Color(0xFF102539);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Text(label),
      avatar: const Icon(Icons.arrow_right, size: 18),
      labelStyle: const TextStyle(color: kDarkBlue, fontWeight: FontWeight.w600),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0x22000000)),
      elevation: 0.8,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}

class _SubsectionTitle extends StatelessWidget {
  const _SubsectionTitle(this.text, this.bodyStyle);
  final String text;
  final TextStyle? bodyStyle;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: (bodyStyle ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w700,
        color: const Color(0xFF102539),
      ),
    );
  }
}

class _Subheader extends StatelessWidget {
  const _Subheader(this.text, this.bodyStyle);
  final String text;
  final TextStyle? bodyStyle;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: (bodyStyle ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 16.5,
        color: const Color(0xFF102539),
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.bodyStyle, required this.bullets});
  final TextStyle? bodyStyle;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: bullets
          .map((t) => _Bullet(bodyStyle: bodyStyle, text: t))
          .toList(),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.bodyStyle, required this.text});
  final TextStyle? bodyStyle;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(Icons.circle, size: 6.5, color: Colors.black54),
          ),
          const SizedBox(width: 10),
          Expanded(child: SelectableText(text, style: bodyStyle)),
        ],
      ),
    );
  }
}

class _LabeledLine extends StatelessWidget {
  const _LabeledLine({
    required this.label,
    required this.value,
    required this.bodyStyle,
  });

  final String label;
  final String value;
  final TextStyle? bodyStyle;

  @override
  Widget build(BuildContext context) {
    final labelStyle = (bodyStyle ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w700,
      color: const Color(0xFF102539),
    );
    final valueStyle = (bodyStyle ?? const TextStyle());
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(text: '$label: ', style: labelStyle),
            TextSpan(text: value, style: valueStyle),
          ],
        ),
      ),
    );
  }
}
