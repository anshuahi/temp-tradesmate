class PasswordChangeRequest {
<<<<<<< HEAD
  final String currentPassword;
  final String newPassword;

  PasswordChangeRequest({
    required this.currentPassword,
    required this.newPassword,
=======
  final String oldPassword;
  final String newPassword;
  final String newPasswordConfirm;

  PasswordChangeRequest({
    required this.oldPassword,
    required this.newPassword,
    required this.newPasswordConfirm,
>>>>>>> phase1task
  });

  Map<String, dynamic> toJson() {
    return {
<<<<<<< HEAD
      'current_password': currentPassword,
      'new_password': newPassword,
=======
      'old_password': oldPassword,
      'new_password': newPassword,
      'new_password_confirm': newPasswordConfirm,
>>>>>>> phase1task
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
<<<<<<< HEAD
    return PasswordChangeResponse(
      login: json['login'] ?? false,
      message: json['message'] ?? '',
=======
    // Some APIs use 'login', others might use 'success', or just return a 'message'
    return PasswordChangeResponse(
      login: json['login'] ?? json['success'] ?? (json.containsKey('message') && !json['message'].toString().toLowerCase().contains('failed')),
      message: json['message'] ?? json['detail'] ?? 'Password updated successfully',
>>>>>>> phase1task
    );
  }
}