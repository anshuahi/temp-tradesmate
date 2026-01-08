// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BusinessMember _$BusinessMemberFromJson(Map<String, dynamic> json) =>
    BusinessMember(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      businessId: json['business_id'] as String? ?? '',
      role: json['role'] as String? ?? 'member',
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      joinedAt:
          json['joined_at'] == null
              ? null
              : DateTime.parse(json['joined_at'] as String),
      invitedBy: json['invited_by'] as String?,
    );

Map<String, dynamic> _$BusinessMemberToJson(BusinessMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'business_id': instance.businessId,
      'role': instance.role,
      if (instance.email case final value?) 'email': value,
      if (instance.firstName case final value?) 'first_name': value,
      if (instance.lastName case final value?) 'last_name': value,
      'is_active': instance.isActive,
      if (instance.joinedAt?.toIso8601String() case final value?)
        'joined_at': value,
      if (instance.invitedBy case final value?) 'invited_by': value,
    };
