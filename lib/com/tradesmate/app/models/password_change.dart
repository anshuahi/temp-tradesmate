class PasswordChangeRequest {
  final String oldPassword;
  final String newPassword;
  final String newPasswordConfirm;

  PasswordChangeRequest({
    required this.oldPassword,
    required this.newPassword,
    required this.newPasswordConfirm,
  });

  Map<String, dynamic> toJson() {
    return {
      'old_password': oldPassword,
      'new_password': newPassword,
      'new_password_confirm': newPasswordConfirm,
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
    // Some APIs use 'login', others might use 'success', or just return a 'message'
    return PasswordChangeResponse(
      login: json['login'] ?? json['success'] ?? (json.containsKey('message') && !json['message'].toString().toLowerCase().contains('failed')),
      message: json['message'] ?? json['detail'] ?? 'Password updated successfully',
    );
  }
}