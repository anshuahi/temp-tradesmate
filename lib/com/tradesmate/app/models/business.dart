import 'package:json_annotation/json_annotation.dart';

part 'business.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class Business {
  @JsonKey(name: 'id', defaultValue: '')
  final String id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'display_name')
  final String? displayName;
  
  @JsonKey(name: 'legal_name')
  final String? legalName;
  
  @JsonKey(name: 'dba_name')
  final String? dbaName;
  
  @JsonKey(name: 'description')
  final String? description;
  
  @JsonKey(name: 'owner_id')
  final String? ownerId;
  
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  @JsonKey(name: 'trade_type')
  final String? tradeType;
  
  @JsonKey(name: 'business_email')
  final String? businessEmail;
  
  @JsonKey(name: 'business_phone')
  final String? businessPhone;
  
  @JsonKey(name: 'address_line1')
  final String? addressLine1;
  
  @JsonKey(name: 'address_line2')
  final String? addressLine2;
  
  @JsonKey(name: 'city')
  final String? city;
  
  @JsonKey(name: 'state_code')
  final String? stateCode;
  
  @JsonKey(name: 'zip_code')
  final String? zipCode;
  
  @JsonKey(name: 'country_code')
  final String? countryCode;

  Business({
    required this.id,
    this.name,
    this.displayName,
    this.legalName,
    this.dbaName,
    this.description,
    this.ownerId,
    this.createdAt,
    this.updatedAt,
    this.tradeType,
    this.businessEmail,
    this.businessPhone,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.stateCode,
    this.zipCode,
    this.countryCode,
  });

  // Getters
  
  /// Returns the business name, with fallback hierarchy
  String get businessName => name ?? displayName ?? legalName ?? dbaName ?? 'Unknown Business';
  
  /// Returns a formatted full address string
  String get fullAddress {
    final parts = <String>[];
    
    if (addressLine1 != null && addressLine1!.isNotEmpty) {
      parts.add(addressLine1!);
    }
    if (addressLine2 != null && addressLine2!.isNotEmpty) {
      parts.add(addressLine2!);
    }
    
    final cityStateZip = <String>[];
    if (city != null && city!.isNotEmpty) {
      cityStateZip.add(city!);
    }
    if (stateCode != null && stateCode!.isNotEmpty) {
      cityStateZip.add(stateCode!);
    }
    if (zipCode != null && zipCode!.isNotEmpty) {
      cityStateZip.add(zipCode!);
    }
    
    if (cityStateZip.isNotEmpty) {
      parts.add(cityStateZip.join(', '));
    }
    
    return parts.isEmpty ? 'No address provided' : parts.join('\n');
  }
  
  /// Returns a human-readable trade type label
  String get tradeTypeLabel {
    if (tradeType == null) return 'General Contractor';
    
    switch (tradeType!.toLowerCase()) {
      case 'plumber':
      case 'plumbing':
        return 'Plumber';
      case 'electrician':
      case 'electrical':
        return 'Electrician';
      case 'hvac':
        return 'HVAC';
      case 'locksmith':
        return 'Locksmith';
      case 'general_contractor':
        return 'General Contractor';
      case 'landscaping':
        return 'Landscaping';
      case 'roofing':
        return 'Roofing';
      case 'painting':
        return 'Painting';
      case 'carpentry':
        return 'Carpentry';
      case 'other':
        return 'Other';
      default:
        return tradeType!;
    }
  }

  // JSON serialization
  factory Business.fromJson(Map<String, dynamic> json) {
    // Check for nested data
    Map<String, dynamic> targetJson = json;
    if (json.containsKey('data') && json['data'] is Map<String, dynamic>) {
      targetJson = json['data'] as Map<String, dynamic>;
    } else if (json.containsKey('business') && json['business'] is Map<String, dynamic>) {
      targetJson = json['business'] as Map<String, dynamic>;
    }

    // Helper to safely get string from potentially nested or null data
    String? getString(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      if (value is Map) return value.toString();
      return value.toString();
    }

    // Robust parsing for address fields that might have changed in Phase 2
    final address1 = getString(targetJson['address_line1'] ?? targetJson['street'] ?? targetJson['address']);
    final address2 = getString(targetJson['address_line2']);
    final city = getString(targetJson['city']);
    final state = getString(targetJson['state_code']);
    final zip = getString(targetJson['zip_code'] ?? targetJson['postal_code'] ?? targetJson['zip']);
    final country = getString(targetJson['country_code']);
    
    // Create a new map with normalized keys and types
    final normalizedJson = Map<String, dynamic>.from(targetJson);
    normalizedJson['address_line1'] = address1;
    normalizedJson['address_line2'] = address2;
    normalizedJson['city'] = city;
    normalizedJson['state_code'] = state;
    normalizedJson['zip_code'] = zip;
    normalizedJson['country_code'] = country;
    
    normalizedJson['id'] = targetJson['id']?.toString() ?? '';
    normalizedJson['name'] = getString(targetJson['name']);
    normalizedJson['display_name'] = getString(targetJson['display_name']);
    normalizedJson['legal_name'] = getString(targetJson['legal_name']);
    normalizedJson['dba_name'] = getString(targetJson['dba_name']);
    normalizedJson['owner_id'] = targetJson['owner_id']?.toString();

    return _$BusinessFromJson(normalizedJson);
  }
  Map<String, dynamic> toJson() => _$BusinessToJson(this);

  // CopyWith method for immutability
  Business copyWith({
    String? id,
    String? name,
    String? displayName,
    String? legalName,
    String? dbaName,
    String? description,
    String? ownerId,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? tradeType,
    String? businessEmail,
    String? businessPhone,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateCode,
    String? zipCode,
    String? countryCode,
  }) {
    return Business(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      legalName: legalName ?? this.legalName,
      dbaName: dbaName ?? this.dbaName,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tradeType: tradeType ?? this.tradeType,
      businessEmail: businessEmail ?? this.businessEmail,
      businessPhone: businessPhone ?? this.businessPhone,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      stateCode: stateCode ?? this.stateCode,
      zipCode: zipCode ?? this.zipCode,
      countryCode: countryCode ?? this.countryCode,
    );
  }
  
  @override
  String toString() {
    return 'Business(id: $id, name: $businessName, tradeType: $tradeTypeLabel)';
  }
}
