class Technician {
  String? id;
  String name;
  String contact;
  String specialization;
  String email;
  String address;
  int experience;
  double hourlyRate;
  String agent_id;

  Technician({
    this.id,
    required this.name,
    required this.contact,
    required this.specialization,
    required this.email,
    required this.address,
    required this.experience,
    required this.hourlyRate,
    required this.agent_id,
  });

  factory Technician.fromJson(Map<String, dynamic> json) {
    // Handle Django backend names (first_name, last_name) vs old name field
    String name = json['name'] ?? '';
    if (name.isEmpty && (json['first_name'] != null || json['last_name'] != null)) {
      name = '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim();
    }
    if (name.isEmpty) name = 'Unknown Technician';

    return Technician(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: name,
      contact: (json['contact'] ?? json['phone'] ?? '').toString(),
      specialization: (json['specialization'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      experience:
          json['experience'] is int
              ? json['experience']
              : (int.tryParse(json['experience']?.toString() ?? '0') ?? 0),
      hourlyRate:
          json['hourly_rate'] != null
              ? (double.tryParse(json['hourly_rate'].toString()) ?? 0.0)
              : (json['hourlyRate'] != null
                  ? (double.tryParse(json['hourlyRate'].toString()) ?? 0.0)
                  : 0.0),
      agent_id: json["agent_id"]?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'contact': contact,
    'specialization': specialization,
    'email': email,
    'address': address,
    'experience': experience,
    'hourlyRate': hourlyRate,
    "agent_id": agent_id,
  };
}
