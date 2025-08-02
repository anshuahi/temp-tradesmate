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
    return Customer(
      id: json['_id'] ?? '',
      name: json["name"],
      phone: json["phone"],
      email: json["email"],
      address: json["address"],
      notes: json["notes"] ?? "",
      agentId: json["agent_id"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "phone": phone,
      "email": email,
      "address": address,
      "notes": notes,
      "agent_id": agentId,
    };
  }
}
