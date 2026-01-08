import 'package:json_annotation/json_annotation.dart';

part 'business_settings.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class BusinessSettings {
  @JsonKey(name: 'id', defaultValue: '')
  final String id;
  
  @JsonKey(name: 'business_id', defaultValue: '')
  final String businessId;
  
  // Tax Configuration
  @JsonKey(name: 'default_tax_rate', defaultValue: 0.0)
  final double taxRate;
  
  @JsonKey(name: 'default_tax_name', defaultValue: 'Tax')
  final String taxLabel;
  
  // Numbering Configuration
  @JsonKey(name: 'job_number_prefix', defaultValue: 'JOB-')
  final String jobNumberPrefix;
  
  @JsonKey(name: 'next_job_number', defaultValue: 1000)
  final int nextJobNumber;
  
  @JsonKey(name: 'invoice_prefix', defaultValue: 'INV-')
  final String invoiceNumberPrefix;
  
  @JsonKey(name: 'next_invoice_number', defaultValue: 1000)
  final int nextInvoiceNumber;
  
  @JsonKey(name: 'estimate_prefix')
  final String? estimateNumberPrefix;
  
  @JsonKey(name: 'next_estimate_number')
  final int? nextEstimateNumber;
  
  // Payment Terms (in days: 0, 15, 30, 45, 60)
  @JsonKey(name: 'payment_terms_days', defaultValue: 30)
  final int defaultPaymentTerms;
  
  // Business Hours
  @JsonKey(name: 'operating_hours')
  final dynamic businessHours;
  
  // Other Settings
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  BusinessSettings({
    required this.id,
    required this.businessId,
    required this.taxRate,
    required this.taxLabel,
    required this.jobNumberPrefix,
    required this.nextJobNumber,
    required this.invoiceNumberPrefix,
    required this.nextInvoiceNumber,
    this.estimateNumberPrefix,
    this.nextEstimateNumber,
    required this.defaultPaymentTerms,
    this.businessHours,
    this.createdAt,
    this.updatedAt,
  });

  // Helper Getters
  
  /// Returns payment terms as a formatted label
  String get paymentTermsLabel {
    if (defaultPaymentTerms == 0) {
      return 'Due on Receipt';
    }
    return 'Net $defaultPaymentTerms days';
  }
  
  /// Returns next job number with prefix
  String get nextJobNumberDisplay => '$jobNumberPrefix$nextJobNumber';
  
  /// Returns next invoice number with prefix
  String get nextInvoiceNumberDisplay => '$invoiceNumberPrefix$nextInvoiceNumber';
  
  /// Returns next estimate number with prefix (if configured)
  String? get nextEstimateNumberDisplay {
    if (estimateNumberPrefix == null || nextEstimateNumber == null) {
      return null;
    }
    return '$estimateNumberPrefix$nextEstimateNumber';
  }
  
  /// Returns tax rate as a percentage string (e.g., "8.5%")
  String get taxRatePercentage => '${taxRate.toStringAsFixed(2)}%';
  
  /// Returns formatted tax label with rate
  String get taxDisplayLabel => '$taxLabel ($taxRatePercentage)';

  // JSON serialization
  factory BusinessSettings.fromJson(Map<String, dynamic> json) {
    print('🧩 DEBUG: BusinessSettings.fromJson input: $json');
    // Check if the data is nested under 'data' or 'settings' key
    Map<String, dynamic> targetJson = json;
    if (json.containsKey('data') && json['data'] is Map<String, dynamic>) {
      targetJson = json['data'] as Map<String, dynamic>;
      print('📦 Found nested data under "data" key');
    } else if (json.containsKey('settings') && json['settings'] is Map<String, dynamic>) {
      targetJson = json['settings'] as Map<String, dynamic>;
      print('📦 Found nested data under "settings" key');
    }

    // Helper to safely get string from potentially nested or null data
    String? getString(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      return value.toString();
    }

    // Helper to safely get num from potentially string or null data
    num? getNum(dynamic value) {
      if (value == null) return null;
      if (value is num) return value;
      if (value is String) return num.tryParse(value);
      return null;
    }

    final normalizedJson = Map<String, dynamic>.from(targetJson);
    normalizedJson['id'] = targetJson['id']?.toString() ?? '';
    normalizedJson['business_id'] = targetJson['business_id']?.toString() ?? '';
    
    // Normalize string fields
    normalizedJson['default_tax_name'] = getString(targetJson['default_tax_name'] ?? targetJson['tax_label']) ?? 'Tax';
    normalizedJson['job_number_prefix'] = getString(targetJson['job_number_prefix'] ?? targetJson['job_prefix']) ?? 'JOB-';
    normalizedJson['invoice_prefix'] = getString(targetJson['invoice_prefix'] ?? targetJson['invoice_number_prefix']) ?? 'INV-';
    normalizedJson['estimate_prefix'] = getString(targetJson['estimate_prefix'] ?? targetJson['estimate_number_prefix']);
    
    // Normalize numeric fields (Django Decimal fields often come as Strings)
    normalizedJson['default_tax_rate'] = getNum(targetJson['default_tax_rate'] ?? targetJson['tax_rate']) ?? 0.0;
    normalizedJson['next_job_number'] = getNum(targetJson['next_job_number']) ?? 1000;
    normalizedJson['next_invoice_number'] = getNum(targetJson['next_invoice_number']) ?? 1000;
    normalizedJson['next_estimate_number'] = getNum(targetJson['next_estimate_number']);
    normalizedJson['payment_terms_days'] = getNum(targetJson['payment_terms_days'] ?? targetJson['default_payment_terms']) ?? 30;

    normalizedJson['operating_hours'] = targetJson['operating_hours'] ?? targetJson['business_hours'];

    print('🧩 DEBUG: BusinessSettings normalized json: $normalizedJson');
    return _$BusinessSettingsFromJson(normalizedJson);
  }
  
  Map<String, dynamic> toJson() => _$BusinessSettingsToJson(this);

  // CopyWith method for immutability
  BusinessSettings copyWith({
    String? id,
    String? businessId,
    double? taxRate,
    String? taxLabel,
    String? jobNumberPrefix,
    int? nextJobNumber,
    String? invoiceNumberPrefix,
    int? nextInvoiceNumber,
    String? estimateNumberPrefix,
    int? nextEstimateNumber,
    int? defaultPaymentTerms,
    String? businessHours,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BusinessSettings(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      taxRate: taxRate ?? this.taxRate,
      taxLabel: taxLabel ?? this.taxLabel,
      jobNumberPrefix: jobNumberPrefix ?? this.jobNumberPrefix,
      nextJobNumber: nextJobNumber ?? this.nextJobNumber,
      invoiceNumberPrefix: invoiceNumberPrefix ?? this.invoiceNumberPrefix,
      nextInvoiceNumber: nextInvoiceNumber ?? this.nextInvoiceNumber,
      estimateNumberPrefix: estimateNumberPrefix ?? this.estimateNumberPrefix,
      nextEstimateNumber: nextEstimateNumber ?? this.nextEstimateNumber,
      defaultPaymentTerms: defaultPaymentTerms ?? this.defaultPaymentTerms,
      businessHours: businessHours ?? this.businessHours,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
  
  @override
  String toString() {
    return 'BusinessSettings(id: $id, businessId: $businessId, taxRate: $taxRate, '
        'paymentTerms: $paymentTermsLabel, nextJob: $nextJobNumberDisplay, '
        'nextInvoice: $nextInvoiceNumberDisplay)';
  }
}
