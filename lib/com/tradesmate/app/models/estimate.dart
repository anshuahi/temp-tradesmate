import 'package:intl/intl.dart';

class EstimateItem {
  final String id;
  final String description;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double taxRate;
  final bool isActive;

  EstimateItem({
    required this.id,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    this.taxRate = 0.0,
    this.isActive = true,
  });

  // Calculate subtotal (quantity * unitPrice)
  double get subtotal => quantity * unitPrice;

  // Calculate tax amount
  double get taxAmount => subtotal * taxRate;

  // Calculate total (subtotal + tax)
  double get total => subtotal + taxAmount;

  // Create a copy of the item with updated fields
  EstimateItem copyWith({
    String? id,
    String? description,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? taxRate,
    bool? isActive,
  }) {
    return EstimateItem(
      id: id ?? this.id,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
      isActive: isActive ?? this.isActive,
    );
  }

  // Convert EstimateItem to Map (useful for JSON serialization)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
      'taxRate': taxRate,
      'isActive': isActive,
    };
  }

  // Create EstimateItem from Map (useful for JSON deserialization)
  factory EstimateItem.fromJson(Map<String, dynamic> map) {
    return EstimateItem(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      description: map['description'] ?? '',
      quantity: map['quantity']?.toDouble() ?? 0.0,
      unit: map['unit'] ?? 'pcs',
      unitPrice: map['unitPrice']?.toDouble() ?? 0.0,
      taxRate: map['taxRate']?.toDouble() ?? 0.0,
      isActive: map['isActive'] ?? true,
    );
  }

  @override
  String toString() {
    return 'EstimateItem(id: $id, description: $description, quantity: $quantity, unit: $unit, unitPrice: $unitPrice, taxRate: $taxRate, isActive: $isActive)';
  }
}

class Estimate {
  final String? id; // MongoDB _id
  final String? estimateId;
  final DateTime estimateDate;
  final DateTime validUntilDate;

  // Customer information - simplified
  final String customerName;
  final String? customerId;

  // Job information - simplified
  final String jobType;
  final String jobDescription;

  // Items and financial
  final List<EstimateItem> items;
  final String notes;

  // Company information for PDF generation
  final String companyName;
  final String companyAddress;
  final String companyPhone;
  final String companyEmail;
  final String companyLogo;

  // Extra information
  final DateTime createdAt;
  final String status;
  final String agentId;

  Estimate({
    this.id,
    this.estimateId,
    required this.estimateDate,
    required this.validUntilDate,
    required this.customerName,
    this.customerId,
    required this.jobType,
    required this.jobDescription,
    required this.items,
    this.notes = '',
    this.companyName = 'TradesMate',
    this.companyAddress = '123 Business St, Business City, 12345',
    this.companyPhone = '(123) 456-7890',
    this.companyEmail = 'info@tradesmate.com',
    this.companyLogo = 'assets/images/logo.jpg',
    DateTime? createdAt,
    this.status = 'pending',
    required this.agentId,
  }) : createdAt = createdAt ?? DateTime.now();

  // Calculate subtotal (sum of all items)
  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);

  // Calculate tax amount (10% of subtotal)
  double get tax => subtotal * 0.1; // Fix at 10% to match UI

  // Calculate total (subtotal + tax)
  double get total => subtotal + tax;

  // Format currency values
  String formattedSubtotal() =>
      NumberFormat.currency(symbol: '\$').format(subtotal);
  String formattedTax() => NumberFormat.currency(symbol: '\$').format(tax);
  String formattedTotal() => NumberFormat.currency(symbol: '\$').format(total);

  // Create a copy of the estimate with updated fields
  Estimate copyWith({
    String? id,
    String? estimateId,
    DateTime? estimateDate,
    DateTime? validUntilDate,
    String? customerName,
    String? customerId,
    String? jobType,
    String? jobDescription,
    List<EstimateItem>? items,
    String? notes,
    String? companyName,
    String? companyAddress,
    String? companyPhone,
    String? companyEmail,
    String? companyLogo,
    DateTime? createdAt,
    String? status,
    String? agentId,
  }) {
    return Estimate(
      id: id ?? this.id,
      estimateId: estimateId ?? this.estimateId,
      estimateDate: estimateDate ?? this.estimateDate,
      validUntilDate: validUntilDate ?? this.validUntilDate,
      customerName: customerName ?? this.customerName,
      customerId: customerId ?? this.customerId,
      jobType: jobType ?? this.jobType,
      jobDescription: jobDescription ?? this.jobDescription,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      companyName: companyName ?? this.companyName,
      companyAddress: companyAddress ?? this.companyAddress,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
      companyLogo: companyLogo ?? this.companyLogo,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      agentId: agentId ?? this.agentId,
    );
  }

  // Convert Estimate to Map (for JSON serialization)
  Map<String, dynamic> toJson() {
    return {
      'estimateId': estimateId,
      'estimateDate': estimateDate.toIso8601String(),
      'validUntilDate': validUntilDate.toIso8601String(),
      'customerName': customerName,
      'customerId': customerId,
      'jobType': jobType,
      'jobDescription': jobDescription,
      'items': items.map((item) => item.toJson()).toList(),
      'notes': notes,
      'companyName': companyName,
      'companyAddress': companyAddress,
      'companyPhone': companyPhone,
      'companyEmail': companyEmail,
      'companyLogo': companyLogo,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
      'agent_id': agentId,
    };
  }

  // Create Estimate from Map (for JSON deserialization)
  factory Estimate.fromJson(Map<String, dynamic> json) {
    return Estimate(
      id: json['_id'],
      estimateId: json['estimateId'],
      estimateDate: DateTime.parse(json['estimateDate']),
      validUntilDate: DateTime.parse(json['validUntilDate']),
      customerName: json['customerName'],
      customerId: json['customerId'] ?? json['customer_id'],
      jobType: json['jobType'],
      jobDescription: json['jobDescription'],
      items:
          json['items'] != null
              ? (json['items'] as List)
                  .map((item) => EstimateItem.fromJson(item))
                  .toList()
              : [],
      notes: json['notes'] ?? '',
      companyName: json['companyName'] ?? 'TradesMate',
      companyAddress:
          json['companyAddress'] ?? '123 Business St, Business City, 12345',
      companyPhone: json['companyPhone'] ?? '(123) 456-7890',
      companyEmail: json['companyEmail'] ?? 'info@tradesmate.com',
      companyLogo: json['companyLogo'] ?? 'assets/images/logo.jpg',
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      status: json['status'] ?? 'pending',
      agentId: json['agent_id'] ?? '',
    );
  }
}
