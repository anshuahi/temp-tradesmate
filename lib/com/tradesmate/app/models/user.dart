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
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'] ?? '',
      phoneVerifiedAt: json['phone_verified_at'] != null
          ? DateTime.parse(json['phone_verified_at'])
          : null,
      avatarUrl: json['avatar_url'] ?? '',
      timezone: json['timezone'] ?? 'America/New_York',
      pushNotificationsEnabled: json['push_notifications_enabled'] ?? false,
      smsNotificationsEnabled: json['sms_notifications_enabled'] ?? false,
      emailNotificationsEnabled: json['email_notifications_enabled'] ?? false,
      isActive: json['is_active'] ?? true,
      dateJoined: DateTime.parse(json['date_joined']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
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