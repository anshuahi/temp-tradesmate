import 'package:json_annotation/json_annotation.dart';

part 'business_member.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class BusinessMember {
  @JsonKey(name: 'id', defaultValue: '')
  final String id;
  
  @JsonKey(name: 'user_id', defaultValue: '')
  final String userId;
  
  @JsonKey(name: 'business_id', defaultValue: '')
  final String businessId;
  
  @JsonKey(name: 'role', defaultValue: 'member')
  final String role;
  
  @JsonKey(name: 'email')
  final String? email;
  
  @JsonKey(name: 'first_name')
  final String? firstName;
  
  @JsonKey(name: 'last_name')
  final String? lastName;
  
  @JsonKey(name: 'is_active', defaultValue: true)
  final bool isActive;
  
  @JsonKey(name: 'joined_at')
  final DateTime? joinedAt;
  
  @JsonKey(name: 'invited_by')
  final String? invitedBy;

  BusinessMember({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.role,
    this.email,
    this.firstName,
    this.lastName,
    required this.isActive,
    this.joinedAt,
    this.invitedBy,
  });

  // Getters
  
  /// Returns full name or email
  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (email != null) {
      return email!;
    }
    return 'Unknown User';
  }
  
  /// Returns human-readable role label
  String get roleLabel {
    switch (role.toLowerCase()) {
      case 'owner':
        return 'Owner';
      case 'admin':
        return 'Admin';
      case 'member':
        return 'Member';
      case 'viewer':
        return 'Viewer';
      default:
        return role;
    }
  }
  
  /// Check if user is admin or owner
  bool get isAdminOrOwner => ['admin', 'owner'].contains(role.toLowerCase());
  
  /// Check if user is owner
  bool get isOwner => role.toLowerCase() == 'owner';
  
  /// Check if user is admin
  bool get isAdmin => role.toLowerCase() == 'admin';
  
  /// Check if user is viewer only
  bool get isViewerOnly => role.toLowerCase() == 'viewer';
  
  /// Check if user can edit business
  bool get canEditBusiness => isAdminOrOwner;
  
  /// Check if user can edit settings
  bool get canEditSettings => isAdminOrOwner;
  
  /// Check if user can manage members
  bool get canManageMembers => isAdminOrOwner;

  // JSON serialization
  factory BusinessMember.fromJson(Map<String, dynamic> json) {
    // Check for nested data
    Map<String, dynamic> targetJson = json;
    if (json.containsKey('data') && json['data'] is Map<String, dynamic>) {
      targetJson = json['data'] as Map<String, dynamic>;
    } else if (json.containsKey('member') && json['member'] is Map<String, dynamic>) {
      targetJson = json['member'] as Map<String, dynamic>;
    }

    // Helper to safely get string from potentially nested or null data
    String? getString(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      if (value is Map) return value.toString();
      return value.toString();
    }

    final normalizedJson = Map<String, dynamic>.from(targetJson);
    
    // Normalize string fields that might be sent as different types
    normalizedJson['id'] = targetJson['id']?.toString() ?? '';
    normalizedJson['user_id'] = targetJson['user_id']?.toString() ?? '';
    normalizedJson['business_id'] = targetJson['business_id']?.toString() ?? '';
    normalizedJson['role'] = getString(targetJson['role']) ?? 'member';
    normalizedJson['email'] = getString(targetJson['email']);
    normalizedJson['first_name'] = getString(targetJson['first_name']);
    normalizedJson['last_name'] = getString(targetJson['last_name']);

    // Handle full_name from API if first_name/last_name are missing
    final fullName = getString(targetJson['full_name']);
    if (fullName != null && (normalizedJson['first_name'] == null || normalizedJson['first_name'].toString().isEmpty)) {
      final nameParts = fullName.split(' ');
      normalizedJson['first_name'] = nameParts.isNotEmpty ? nameParts.first : '';
      normalizedJson['last_name'] = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    }
    
    return _$BusinessMemberFromJson(normalizedJson);
  }
  
  Map<String, dynamic> toJson() => _$BusinessMemberToJson(this);

  // CopyWith method
  BusinessMember copyWith({
    String? id,
    String? userId,
    String? businessId,
    String? role,
    String? email,
    String? firstName,
    String? lastName,
    bool? isActive,
    DateTime? joinedAt,
    String? invitedBy,
  }) {
    return BusinessMember(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessId: businessId ?? this.businessId,
      role: role ?? this.role,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      isActive: isActive ?? this.isActive,
      joinedAt: joinedAt ?? this.joinedAt,
      invitedBy: invitedBy ?? this.invitedBy,
    );
  }
  
  @override
  String toString() {
    return 'BusinessMember(id: $id, name: $displayName, role: $roleLabel)';
  }
}
