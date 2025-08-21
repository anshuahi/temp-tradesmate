class PasswordChangeRequest {
  final String currentPassword;
  final String newPassword;

  PasswordChangeRequest({
    required this.currentPassword,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'new_password': newPassword,
    };
  }
}

class PasswordChangeResponse {
  final bool login;
  final String message;

  PasswordChangeResponse({
    required this.login,
    required this.message,
  });

  factory PasswordChangeResponse.fromJson(Map<String, dynamic> json) {
    return PasswordChangeResponse(
      login: json['login'] ?? false,
      message: json['message'] ?? '',
    );
  }
}