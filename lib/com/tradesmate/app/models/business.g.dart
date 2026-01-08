// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Business _$BusinessFromJson(Map<String, dynamic> json) => Business(
  id: json['id'] as String? ?? '',
  name: json['name'] as String?,
  displayName: json['display_name'] as String?,
  legalName: json['legal_name'] as String?,
  dbaName: json['dba_name'] as String?,
  description: json['description'] as String?,
  ownerId: json['owner_id'] as String?,
  createdAt:
      json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
  updatedAt:
      json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
  tradeType: json['trade_type'] as String?,
  businessEmail: json['business_email'] as String?,
  businessPhone: json['business_phone'] as String?,
  addressLine1: json['address_line1'] as String?,
  addressLine2: json['address_line2'] as String?,
  city: json['city'] as String?,
  stateCode: json['state_code'] as String?,
  zipCode: json['zip_code'] as String?,
  countryCode: json['country_code'] as String?,
);

Map<String, dynamic> _$BusinessToJson(Business instance) => <String, dynamic>{
  'id': instance.id,
  if (instance.name case final value?) 'name': value,
  if (instance.displayName case final value?) 'display_name': value,
  if (instance.legalName case final value?) 'legal_name': value,
  if (instance.dbaName case final value?) 'dba_name': value,
  if (instance.description case final value?) 'description': value,
  if (instance.ownerId case final value?) 'owner_id': value,
  if (instance.createdAt?.toIso8601String() case final value?)
    'created_at': value,
  if (instance.updatedAt?.toIso8601String() case final value?)
    'updated_at': value,
  if (instance.tradeType case final value?) 'trade_type': value,
  if (instance.businessEmail case final value?) 'business_email': value,
  if (instance.businessPhone case final value?) 'business_phone': value,
  if (instance.addressLine1 case final value?) 'address_line1': value,
  if (instance.addressLine2 case final value?) 'address_line2': value,
  if (instance.city case final value?) 'city': value,
  if (instance.stateCode case final value?) 'state_code': value,
  if (instance.zipCode case final value?) 'zip_code': value,
  if (instance.countryCode case final value?) 'country_code': value,
};
