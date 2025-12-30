class Business {
  final String id;
  final String name;
  final String? description;
  final String? ownerId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? tradeType;
  final String? city;
  final String? stateCode;

  Business({
    required this.id,
    required this.name,
    this.description,
    this.ownerId,
    required this.createdAt,
    this.updatedAt,
    this.tradeType,
    this.city,
    this.stateCode,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id'] ?? '',
      name: json['display_name'] ?? json['legal_name'] ?? json['dba_name'] ?? 'Unknown Business',
      description: json['description'],
      ownerId: json['owner_id'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      tradeType: json['trade_type'],
      city: json['city'],
      stateCode: json['state_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'trade_type': tradeType,
      'city': city,
      'state_code': stateCode,
    };
  }
}
