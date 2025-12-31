class Job {
  String? id; //to ensure differentiation of job objects
  String title;
  String description;
  String assignTo;
  String customer;
  String date;
  String agentId;
  String email;
  String status;
  String createdAt;
  String updatedAt;

  Job({
    this.id,
    required this.title,
    required this.description,
    required this.assignTo,
    required this.customer,
    required this.date,
    required this.agentId,
    required this.email,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    // Determine customer name from nested object or direct field
    String customerName = '';
    if (json['customer_details'] != null) {
      final details = json['customer_details'];
      customerName = '${details['first_name'] ?? ''} ${details['last_name'] ?? ''}'.trim();
    } else if (json['customer'] is Map) {
      customerName = '${json['customer']['first_name'] ?? ''} ${json['customer']['last_name'] ?? ''}'.trim();
    } else {
      customerName = json['customer']?.toString() ?? json['customer_name'] ?? '';
    }

    // Determine technician name from nested object or direct field
    String techName = '';
    if (json['technician_details'] != null) {
      final details = json['technician_details'];
      techName = '${details['first_name'] ?? ''} ${details['last_name'] ?? ''}'.trim();
    } else if (json['technician'] is Map) {
      techName = '${json['technician']['first_name'] ?? ''} ${json['technician']['last_name'] ?? ''}'.trim();
    } else {
      techName = json['technician']?.toString() ?? json['assignTo'] ?? '';
    }

    return Job(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json["title"] ?? '',
      description: json["description"] ?? '',
      assignTo: techName,
      customer: customerName,
      date: json["scheduled_at"] ?? json["date"] ?? '',
      agentId: json["agent_id"]?.toString() ?? '',
      email: json["email"] ?? '',
      status: json["status"] ?? "",
      createdAt: json["created_at"] ?? json["createdAt"] ?? '',
      updatedAt: json["updated_at"] ?? json["updatedAt"] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "assignTo": assignTo,
      "customer": customer,
      "date": date,
      "agent_id": agentId,
      "email": email,
      "status": status,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
    };
  }
}
