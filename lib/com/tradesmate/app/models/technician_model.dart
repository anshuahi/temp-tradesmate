class Technician {
  final String id;
  final String name;
  final String contact;
  final String specialization;
  final String email;
  final String address;
  final int experience;
  final double hourlyRate;

  Technician({
    required this.id,
    required this.name,
    required this.contact,
    required this.specialization,
    required this.email,
    required this.address,
    required this.experience,
    required this.hourlyRate,
  });

  /// ✅ Convert JSON to Technician object
  factory Technician.fromJson(Map<String, dynamic> json) {
    return Technician(
      id: json['id'],
      name: json['name'],
      contact: json['contact'],
      specialization: json['specialization'],
      email: json['email'],
      address: json['address'],
      experience: json['experience'],
      hourlyRate: json['hourlyRate'].toDouble(),
    );
  }

  /// ✅ Convert Technician object to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'contact': contact,
    'specialization': specialization,
    'email': email,
    'address': address,
    'experience': experience,
    'hourlyRate': hourlyRate,
  };
}
