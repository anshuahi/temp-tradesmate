class User {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String phone;
  final DateTime? phoneVerifiedAt;
  final String avatarUrl;
  final String timezone;
  final bool pushNotificationsEnabled;
  final bool smsNotificationsEnabled;
  final bool emailNotificationsEnabled;
  final bool isActive;
  final DateTime dateJoined;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.phone,
    this.phoneVerifiedAt,
    required this.avatarUrl,
    required this.timezone,
    required this.pushNotificationsEnabled,
    required this.smsNotificationsEnabled,
    required this.emailNotificationsEnabled,
    required this.isActive,
    required this.dateJoined,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String firstName = json['first_name'] ?? '';
    String lastName = json['last_name'] ?? '';
    String fullName = json['full_name'] ?? '';
    if (fullName.isEmpty && (firstName.isNotEmpty || lastName.isNotEmpty)) {
      fullName = '$firstName $lastName'.trim();
    }

    String avatarUrl = json['avatar_url'] ?? '';
    if (avatarUrl.isNotEmpty && !avatarUrl.startsWith('http')) {
      avatarUrl = 'https://django-backend-wocs.onrender.com$avatarUrl';
    }

    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      phone: json['phone'] ?? '',
      phoneVerifiedAt: json['phone_verified_at'] != null
          ? DateTime.parse(json['phone_verified_at'])
          : null,
      avatarUrl: avatarUrl,
      timezone: json['timezone'] ?? 'Asia/Kolkata',
      pushNotificationsEnabled: json['push_notifications_enabled'] ?? false,
      smsNotificationsEnabled: json['sms_notifications_enabled'] ?? false,
      emailNotificationsEnabled: json['email_notifications_enabled'] ?? false,
      isActive: json['is_active'] ?? true,
      dateJoined: json['date_joined'] != null 
          ? DateTime.parse(json['date_joined']) 
          : DateTime.now(),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : DateTime.now(),
    );
  }

  String get name => fullName;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'phone': phone,
      'phone_verified_at': phoneVerifiedAt?.toIso8601String(),
      'avatar_url': avatarUrl,
      'timezone': timezone,
      'push_notifications_enabled': pushNotificationsEnabled,
      'sms_notifications_enabled': smsNotificationsEnabled,
      'email_notifications_enabled': emailNotificationsEnabled,
      'is_active': isActive,
      'date_joined': dateJoined.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}