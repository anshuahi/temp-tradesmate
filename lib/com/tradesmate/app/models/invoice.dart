class InvoiceItem {
  String description;
  int quantity;
  double unitPrice;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      description: json['description'],
      quantity: json['quantity'],
      unitPrice: json['unitPrice'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }

  // Calculate the total for this item
  double get total => quantity * unitPrice;
}

class Invoice {
  String? id; // MongoDB _id
  String? invoiceId;
  String invoiceNumber;

  // customer information
  String customerName;
  String customerEmail;
  String customerAddress;

  // company information
  String companyName;
  String companyAddress;
  String companyPhone;
  String companyEmail;
  String companyInitials;

  // invoice dates
  DateTime invoiceDate;
  DateTime dueDate;

  // invoice items
  List<InvoiceItem> items;

  // financial details
  double taxRate;
  double subtotal;
  double tax;
  double total;

  // additional information
  String notes;
  String status;
  String paymentTerms;

  // extra attributes
  String agentId;
  DateTime createdAt;
  DateTime updatedAt;

  Invoice({
    this.id,
    this.invoiceId,
    required this.invoiceNumber,
    required this.customerName,
    required this.customerEmail,
    required this.customerAddress,
    this.companyName = 'Nice Heating and Air',
    required this.companyAddress,
    required this.companyPhone,
    required this.companyEmail,
    this.companyInitials = 'TM',
    DateTime? invoiceDate,
    required this.dueDate,
    required this.items,
    this.taxRate = 0.1,
    double? subtotal,
    double? tax,
    double? total,
    this.notes = '',
    this.status = 'Due',
    this.paymentTerms = 'Net 30',
    required this.agentId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : invoiceDate = invoiceDate ?? DateTime.now(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now(),
       subtotal = subtotal ?? _calculateSubtotal(items),
       tax = tax ?? _calculateTax(_calculateSubtotal(items), taxRate),
       total =
           total ??
           _calculateTotal(
             _calculateSubtotal(items),
             _calculateTax(_calculateSubtotal(items), taxRate),
           );

  static double _calculateSubtotal(List<InvoiceItem> items) {
    return items.fold(0, (sum, item) => sum + (item.unitPrice * item.quantity));
  }

  static double _calculateTax(double subtotal, double taxRate) {
    return subtotal * taxRate;
  }

  static double _calculateTotal(double subtotal, double tax) {
    return subtotal + tax;
  }

  void recalculateValues() {
    subtotal = _calculateSubtotal(items);
    tax = _calculateTax(subtotal, taxRate);
    total = _calculateTotal(subtotal, tax);
    updatedAt = DateTime.now();
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['_id'],
      invoiceId: json['invoice_id'],
      invoiceNumber: json['invoiceNumber'],
      customerName: json['customerName'],
      customerEmail: json['customerEmail'],
      customerAddress: json['customerAddress'],
      companyName: json['companyName'] ?? 'Nice Heating and Air',
      companyAddress: json['companyAddress'],
      companyPhone: json['companyPhone'],
      companyEmail: json['companyEmail'],
      companyInitials: json['companyInitials'] ?? 'TM',
      invoiceDate: DateTime.parse(json['invoiceDate']),
      dueDate: DateTime.parse(json['dueDate']),
      items:
          (json['items'] as List)
              .map((item) => InvoiceItem.fromJson(item))
              .toList(),
      taxRate: json['taxRate']?.toDouble() ?? 0.1,
      subtotal: json['subtotal']?.toDouble(),
      tax: json['tax']?.toDouble(),
      total: json['total']?.toDouble(),
      notes: json['notes'] ?? '',
      status: json['status'] ?? 'Due',
      paymentTerms: json['paymentTerms'] ?? 'Net 30',
      agentId: json['agent_id'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoice_id': invoiceId,
      'invoiceNumber': invoiceNumber,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerAddress': customerAddress,
      'companyName': companyName,
      'companyAddress': companyAddress,
      'companyPhone': companyPhone,
      'companyEmail': companyEmail,
      'companyInitials': companyInitials,
      'invoiceDate': invoiceDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'taxRate': taxRate,
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'notes': notes,
      'status': status,
      'paymentTerms': paymentTerms,
      'agent_id': agentId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // if invoice is overdue
  bool isOverdue() {
    return DateTime.now().isAfter(dueDate) && status == 'Due';
  }

  //status updation
  // Update to 'Paid'
  void markAsPaid() {
    status = 'Paid';
    updatedAt = DateTime.now();
  }

  // Update to 'Overdue'
  void markAsOverdue() {
    status = 'Overdue';
    updatedAt = DateTime.now();
  }

  // Update to 'Cancelled'
  void markAsCancelled() {
    status = 'Cancelled';
    updatedAt = DateTime.now();
  }
}
