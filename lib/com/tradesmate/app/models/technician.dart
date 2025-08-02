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
    return Technician(
      id: json['_id'] ?? '',
      name: json['name'],
      contact: json['contact'],
      specialization: json['specialization'],
      email: json['email'],
      address: json['address'],
      experience:
          json['experience'] is String
              ? int.parse(json['experience'])
              : json['experience'],
      hourlyRate:
          json['hourlyRate'] is int
              ? json['hourlyRate'].toDouble()
              : (json['hourlyRate'] is String
                  ? double.parse(json['hourlyRate'])
                  : json['hourlyRate']),
      agent_id: json["agent_id"],
    );
  }

  Map<String, dynamic> toJson() => {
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
