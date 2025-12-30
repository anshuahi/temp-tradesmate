class Customer {
  String? id; //to ensure differentiation of customer objects
  String name;
  String phone;
  String email;
  String address;
  String? notes;
  String agentId;

  Customer({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.notes,
    required this.agentId,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
<<<<<<< HEAD
    return Customer(
      id: json['_id'] ?? '',
      name: json["name"],
      phone: json["phone"],
      email: json["email"],
      address: json["address"],
      notes: json["notes"] ?? "",
      agentId: json["agent_id"],
=======
    // Handle Django backend names (first_name, last_name) vs old name field
    String name = json['name'] ?? '';
    if (name.isEmpty && (json['first_name'] != null || json['last_name'] != null)) {
      name = '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim();
    }
    if (name.isEmpty) name = 'Unknown Customer';

    return Customer(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: name,
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      notes: json['notes'] ?? '',
      agentId: json['agent_id']?.toString() ?? '',
>>>>>>> phase1task
    );
  }

  Map<String, dynamic> toJson() {
    return {
<<<<<<< HEAD
=======
      "id": id,
>>>>>>> phase1task
      "name": name,
      "phone": phone,
      "email": email,
      "address": address,
      "notes": notes,
      "agent_id": agentId,
    };
  }
}
