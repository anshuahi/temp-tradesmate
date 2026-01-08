// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BusinessSettings _$BusinessSettingsFromJson(Map<String, dynamic> json) =>
    BusinessSettings(
      id: json['id'] as String? ?? '',
      businessId: json['business_id'] as String? ?? '',
      taxRate: (json['default_tax_rate'] as num?)?.toDouble() ?? 0.0,
      taxLabel: json['default_tax_name'] as String? ?? 'Tax',
      jobNumberPrefix: json['job_number_prefix'] as String? ?? 'JOB-',
      nextJobNumber: (json['next_job_number'] as num?)?.toInt() ?? 1000,
      invoiceNumberPrefix: json['invoice_prefix'] as String? ?? 'INV-',
      nextInvoiceNumber: (json['next_invoice_number'] as num?)?.toInt() ?? 1000,
      estimateNumberPrefix: json['estimate_prefix'] as String?,
      nextEstimateNumber: (json['next_estimate_number'] as num?)?.toInt(),
      defaultPaymentTerms: (json['payment_terms_days'] as num?)?.toInt() ?? 30,
      businessHours: json['operating_hours'],
      createdAt:
          json['created_at'] == null
              ? null
              : DateTime.parse(json['created_at'] as String),
      updatedAt:
          json['updated_at'] == null
              ? null
              : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$BusinessSettingsToJson(
  BusinessSettings instance,
) => <String, dynamic>{
  'id': instance.id,
  'business_id': instance.businessId,
  'default_tax_rate': instance.taxRate,
  'default_tax_name': instance.taxLabel,
  'job_number_prefix': instance.jobNumberPrefix,
  'next_job_number': instance.nextJobNumber,
  'invoice_prefix': instance.invoiceNumberPrefix,
  'next_invoice_number': instance.nextInvoiceNumber,
  if (instance.estimateNumberPrefix case final value?) 'estimate_prefix': value,
  if (instance.nextEstimateNumber case final value?)
    'next_estimate_number': value,
  'payment_terms_days': instance.defaultPaymentTerms,
  if (instance.businessHours case final value?) 'operating_hours': value,
  if (instance.createdAt?.toIso8601String() case final value?)
    'created_at': value,
  if (instance.updatedAt?.toIso8601String() case final value?)
    'updated_at': value,
};
