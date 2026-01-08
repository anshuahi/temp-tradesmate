import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../provider/business_provider.dart';
import '../../models/business_settings.dart';

class BusinessSettingsScreen extends StatefulWidget {
  const BusinessSettingsScreen({Key? key}) : super(key: key);

  @override
  State<BusinessSettingsScreen> createState() => _BusinessSettingsScreenState();
}

class _BusinessSettingsScreenState extends State<BusinessSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditMode = false;
  bool _isLoading = false;

  late TextEditingController _taxRateController;
  late TextEditingController _taxLabelController;
  late TextEditingController _jobPrefixController;
  late TextEditingController _invoicePrefixController;
  late TextEditingController _estimatePrefixController;

  int? _selectedPaymentTerms;
  final Map<String, dynamic> _changedFields = {};

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<BusinessProvider>(context, listen: false).settings;

    _taxRateController = TextEditingController(text: settings?.taxRate.toString() ?? '0.0');
    _taxLabelController = TextEditingController(text: settings?.taxLabel ?? 'Tax');
    _jobPrefixController = TextEditingController(text: settings?.jobNumberPrefix ?? 'JOB-');
    _invoicePrefixController = TextEditingController(text: settings?.invoiceNumberPrefix ?? 'INV-');
    _estimatePrefixController = TextEditingController(text: settings?.estimateNumberPrefix ?? 'EST-');
    _selectedPaymentTerms = settings?.defaultPaymentTerms ?? 30;

    _taxRateController.addListener(_trackChanges);
    _taxLabelController.addListener(_trackChanges);
    _jobPrefixController.addListener(_trackChanges);
    _invoicePrefixController.addListener(_trackChanges);
    _estimatePrefixController.addListener(_trackChanges);
  }

  void _trackChanges() {
    final settings = Provider.of<BusinessProvider>(context, listen: false).settings;
    if (settings == null) return;

    _changedFields.clear();

    final newTaxRate = double.tryParse(_taxRateController.text) ?? 0.0;
    if (newTaxRate != settings.taxRate) {
      _changedFields['default_tax_rate'] = newTaxRate;
    }
    if (_taxLabelController.text != settings.taxLabel) {
      _changedFields['default_tax_name'] = _taxLabelController.text;
    }
    if (_jobPrefixController.text != settings.jobNumberPrefix) {
      _changedFields['job_number_prefix'] = _jobPrefixController.text;
    }
    if (_invoicePrefixController.text != settings.invoiceNumberPrefix) {
      _changedFields['invoice_prefix'] = _invoicePrefixController.text;
    }
    if (_estimatePrefixController.text != (settings.estimateNumberPrefix ?? '')) {
      _changedFields['estimate_prefix'] = _estimatePrefixController.text;
    }
    if (_selectedPaymentTerms != settings.defaultPaymentTerms) {
      _changedFields['payment_terms_days'] = _selectedPaymentTerms;
    }
  }

  @override
  void dispose() {
    _taxRateController.dispose();
    _taxLabelController.dispose();
    _jobPrefixController.dispose();
    _invoicePrefixController.dispose();
    _estimatePrefixController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    _trackChanges();

    if (_changedFields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No changes to save'),
          backgroundColor: Color(0xFF6B7280),
        ),
      );
      setState(() => _isEditMode = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Provider.of<BusinessProvider>(context, listen: false).updateSettings(_changedFields);
      if (mounted) {
        // Exit edit mode first so Consumer can sync controllers properly
        setState(() {
          _isEditMode = false;
          _changedFields.clear();
        });
        
        // Then refresh to get the latest data from server
        await Provider.of<BusinessProvider>(context, listen: false).reloadSettings();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings updated successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        setState(() {
          _isEditMode = false;
          _changedFields.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _cancelEdit() {
    final settings = Provider.of<BusinessProvider>(context, listen: false).settings;
    if (settings != null) {
      setState(() {
        _taxRateController.text = settings.taxRate.toString();
        _taxLabelController.text = settings.taxLabel;
        _jobPrefixController.text = settings.jobNumberPrefix;
        _invoicePrefixController.text = settings.invoiceNumberPrefix;
        _estimatePrefixController.text = settings.estimateNumberPrefix ?? 'EST-';
        _selectedPaymentTerms = settings.defaultPaymentTerms;
        _isEditMode = false;
        _changedFields.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Business Settings',
              style: TextStyle(
                color: const Color(0xFF1F2937),
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Configure your business',
              style: TextStyle(
                color: const Color(0xFF6B7280),
                fontSize: isSmallScreen ? 12 : 13,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 70,
        actions: [
          // Refresh Button
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF6366F1)),
            tooltip: 'Refresh Settings',
            onPressed: () => Provider.of<BusinessProvider>(context, listen: false).reloadSettings(),
          ),
          
          // Edit Toggle Button
          Consumer<BusinessProvider>(
            builder: (context, provider, _) {
              if (provider.settings == null || !provider.canEditSettings) {
                return const SizedBox.shrink();
              }
              
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton(
                  icon: Icon(
                    _isEditMode ? Icons.close : Icons.edit_outlined,
                    color: _isEditMode ? const Color(0xFFEF4444) : const Color(0xFF6366F1),
                  ),
                  tooltip: _isEditMode ? 'Cancel' : 'Edit Settings',
                  onPressed: () {
                    if (_isEditMode) {
                      _cancelEdit();
                    } else {
                      setState(() => _isEditMode = true);
                    }
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<BusinessProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingSettings) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
              ),
            );
          }

          if (provider.settings == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.settings_outlined,
                    size: isSmallScreen ? 56 : 64,
                    color: const Color(0xFF9CA3AF),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No settings available',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 15 : 16,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => provider.reloadSettings(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            );
          }

          // Sync controllers if settings just loaded and we're not editing
          if (provider.settings != null && !_isEditMode) {
            final s = provider.settings!;
            // Only update if current controller values are different (meaning they need sync)
            if (_taxRateController.text != s.taxRate.toString() && !_taxRateController.selection.isValid) {
              _taxRateController.text = s.taxRate.toString();
              _taxLabelController.text = s.taxLabel;
              _jobPrefixController.text = s.jobNumberPrefix;
              _invoicePrefixController.text = s.invoiceNumberPrefix;
              _estimatePrefixController.text = s.estimateNumberPrefix ?? '';
              _selectedPaymentTerms = s.defaultPaymentTerms;
            }
          }

          final canEdit = provider.canEditSettings; // This checks for owner/admin permissions

          return Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.all(screenWidth * 0.05),
              children: [
                // Tax Configuration Section
                _buildSectionHeader('Tax Configuration', const Color(0xFFF59E0B), isSmallScreen),
                const SizedBox(height: 12),
                _buildTaxCard(provider, canEdit, screenWidth, isSmallScreen),

                const SizedBox(height: 24),

                // Numbering Section
                _buildSectionHeader('Numbering', const Color(0xFF8B5CF6), isSmallScreen),
                const SizedBox(height: 12),
                _buildJobNumberCard(provider, canEdit, screenWidth, isSmallScreen),
                const SizedBox(height: 12),
                _buildInvoiceNumberCard(provider, canEdit, screenWidth, isSmallScreen),
                const SizedBox(height: 12),
                _buildEstimateNumberCard(provider, canEdit, screenWidth, isSmallScreen),

                const SizedBox(height: 24),

                // Payment Terms Section
                _buildSectionHeader('Payment Terms', const Color(0xFF10B981), isSmallScreen),
                const SizedBox(height: 12),
                _buildPaymentTermsCard(provider, canEdit, screenWidth, isSmallScreen),

                const SizedBox(height: 24),

                // Action Buttons
                if (canEdit) _buildActionButtons(screenWidth, isSmallScreen),

                // Permission Notice
                if (!canEdit) _buildPermissionNotice(isSmallScreen),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color, bool isSmallScreen) {
    return Row(
      children: [
        Container(
          width: 4,
          height: isSmallScreen ? 16 : 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildTaxCard(BusinessProvider provider, bool canEdit, double screenWidth, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _isEditMode ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB), width: _isEditMode ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isSmallScreen ? 44 : 48,
                height: isSmallScreen ? 44 : 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.attach_money,
                  color: const Color(0xFFF59E0B),
                  size: isSmallScreen ? 22 : 24,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Text(
                  'Tax',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isEditMode) ...[
            TextFormField(
              controller: _taxRateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Tax Rate (%)',
                labelStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: isSmallScreen ? 13 : 14),
                floatingLabelStyle: const TextStyle(color: Color(0xFF6366F1)),
                prefixIcon: const Icon(Icons.percent, color: Color(0xFF6366F1), size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _taxLabelController,
              decoration: InputDecoration(
                labelText: 'Tax Label',
                labelStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: isSmallScreen ? 13 : 14),
                floatingLabelStyle: const TextStyle(color: Color(0xFF6366F1)),
                prefixIcon: const Icon(Icons.label_outline, color: Color(0xFF6366F1), size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
          ] else ...[
            _buildInfoRow('Tax Rate', '${provider.settings!.taxRate}%', isSmallScreen),
            const SizedBox(height: 8),
            _buildInfoRow('Tax Label', provider.settings!.taxLabel, isSmallScreen),
          ],
        ],
      ),
    );
  }

  Widget _buildJobNumberCard(BusinessProvider provider, bool canEdit, double screenWidth, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _isEditMode ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB), width: _isEditMode ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isSmallScreen ? 44 : 48,
                height: isSmallScreen ? 44 : 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.tag,
                  color: const Color(0xFF8B5CF6),
                  size: isSmallScreen ? 22 : 24,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Text(
                  'Job Numbers',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isEditMode) ...[
            TextFormField(
              controller: _jobPrefixController,
              decoration: InputDecoration(
                labelText: 'Prefix',
                labelStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: isSmallScreen ? 13 : 14),
                floatingLabelStyle: const TextStyle(color: Color(0xFF6366F1)),
                prefixIcon: const Icon(Icons.numbers, color: Color(0xFF6366F1), size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
          ] else ...[
            _buildInfoRow('Prefix', provider.settings!.jobNumberPrefix, isSmallScreen),
            const SizedBox(height: 8),
            _buildInfoRow('Next Number', '${provider.settings!.jobNumberPrefix}${provider.settings!.nextJobNumber}', isSmallScreen),
          ],
        ],
      ),
    );
  }

  Widget _buildInvoiceNumberCard(BusinessProvider provider, bool canEdit, double screenWidth, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _isEditMode ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB), width: _isEditMode ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isSmallScreen ? 44 : 48,
                height: isSmallScreen ? 44 : 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.receipt_outlined,
                  color: const Color(0xFF8B5CF6),
                  size: isSmallScreen ? 22 : 24,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Text(
                  'Invoice Numbers',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isEditMode) ...[
            TextFormField(
              controller: _invoicePrefixController,
              decoration: InputDecoration(
                labelText: 'Prefix',
                labelStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: isSmallScreen ? 13 : 14),
                floatingLabelStyle: const TextStyle(color: Color(0xFF6366F1)),
                prefixIcon: const Icon(Icons.numbers, color: Color(0xFF6366F1), size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
          ] else ...[
            _buildInfoRow('Prefix', provider.settings!.invoiceNumberPrefix, isSmallScreen),
            const SizedBox(height: 8),
            _buildInfoRow('Next Number', '${provider.settings!.invoiceNumberPrefix}${provider.settings!.nextInvoiceNumber}', isSmallScreen),
          ],
        ],
      ),
    );
  }

  Widget _buildEstimateNumberCard(BusinessProvider provider, bool canEdit, double screenWidth, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _isEditMode ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB), width: _isEditMode ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isSmallScreen ? 44 : 48,
                height: isSmallScreen ? 44 : 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: const Color(0xFF8B5CF6),
                  size: isSmallScreen ? 22 : 24,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Text(
                  'Estimate Numbers',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isEditMode) ...[
            TextFormField(
              controller: _estimatePrefixController,
              decoration: InputDecoration(
                labelText: 'Prefix',
                labelStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: isSmallScreen ? 13 : 14),
                floatingLabelStyle: const TextStyle(color: Color(0xFF6366F1)),
                prefixIcon: const Icon(Icons.numbers, color: Color(0xFF6366F1), size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
          ] else ...[
            _buildInfoRow('Prefix', provider.settings!.estimateNumberPrefix ?? 'EST-', isSmallScreen),
            const SizedBox(height: 8),
            _buildInfoRow('Next Number', '${provider.settings!.estimateNumberPrefix ?? 'EST-'}${provider.settings!.nextEstimateNumber}', isSmallScreen),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentTermsCard(BusinessProvider provider, bool canEdit, double screenWidth, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _isEditMode ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB), width: _isEditMode ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isSmallScreen ? 44 : 48,
                height: isSmallScreen ? 44 : 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.credit_card,
                  color: const Color(0xFF10B981),
                  size: isSmallScreen ? 22 : 24,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Text(
                  'Default Payment Terms',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isEditMode) ...[
            DropdownButtonFormField<int>(
              value: _selectedPaymentTerms,
              decoration: InputDecoration(
                labelText: 'Payment Terms (Days)',
                labelStyle: TextStyle(color: const Color(0xFF6B7280), fontSize: isSmallScreen ? 13 : 14),
                floatingLabelStyle: const TextStyle(color: Color(0xFF6366F1)),
                prefixIcon: const Icon(Icons.calendar_today_outlined, color: Color(0xFF6366F1), size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              items: [7, 15, 30, 45, 60, 90].map((days) {
                return DropdownMenuItem<int>(
                  value: days,
                  child: Text('Net $days Days', style: TextStyle(fontSize: isSmallScreen ? 14 : 15)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedPaymentTerms = value;
                  _trackChanges();
                });
              },
            ),
          ] else ...[
            _buildInfoRow('Payment Terms', 'Net ${provider.settings!.defaultPaymentTerms} Days', isSmallScreen),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 12 : 13,
            color: const Color(0xFF6B7280),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 13 : 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(double screenWidth, bool isSmallScreen) {
    if (!_isEditMode) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => setState(() => _isEditMode = true),
          icon: Icon(Icons.edit_outlined, size: isSmallScreen ? 18 : 20),
          label: Text(
            'EDIT SETTINGS',
            style: TextStyle(
              fontSize: isSmallScreen ? 13 : 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: screenWidth * 0.04),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _cancelEdit,
            icon: Icon(Icons.close, size: isSmallScreen ? 18 : 20),
            label: Text(
              'CANCEL',
              style: TextStyle(
                fontSize: isSmallScreen ? 13 : 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF6B7280),
              padding: EdgeInsets.symmetric(vertical: screenWidth * 0.04),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _saveSettings,
            icon: _isLoading
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Icon(Icons.check, size: isSmallScreen ? 18 : 20),
            label: Text(
              'SAVE',
              style: TextStyle(
                fontSize: isSmallScreen ? 13 : 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: screenWidth * 0.04),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionNotice(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        border: Border.all(color: const Color(0xFFF59E0B)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: const Color(0xFFF59E0B),
            size: isSmallScreen ? 20 : 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'You need Owner or Admin permissions to edit business settings',
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 13,
                color: const Color(0xFF92400E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}