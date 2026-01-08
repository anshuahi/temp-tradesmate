import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../service/user_service.dart';

Future<bool> updateProfileApi({
  required String firstName,
  required String lastName,
  required String phone,
  required String timezone,
  required bool pushNotifications,
  required bool smsNotifications,
  required bool emailNotifications,
  File? avatarFile,
}) async {
  final userService = UserService();
  
  final String url = '${userService.baseUrl}api/users/profile/';
  final String token = userService.accessToken;
  final String scheme = userService.authScheme;

  try {
    var request = http.MultipartRequest('PATCH', Uri.parse(url));
    
    // Set headers
    request.headers.addAll({
      'Authorization': '$scheme $token',
    });

    // Add text fields
    request.fields['first_name'] = firstName;
    request.fields['last_name'] = lastName;
    request.fields['phone'] = phone;
    request.fields['timezone'] = timezone;
    request.fields['push_notifications_enabled'] = pushNotifications.toString();
    request.fields['sms_notifications_enabled'] = smsNotifications.toString();
    request.fields['email_notifications_enabled'] = emailNotifications.toString();

    // Add image file if selected
    if (avatarFile != null) {
      String fileName = avatarFile.path.split('/').last;
      String extension = fileName.split('.').last.toLowerCase();
      
      // Determine content type
      MediaType contentType;
      if (extension == 'png') {
        contentType = MediaType('image', 'png');
      } else if (extension == 'jpg' || extension == 'jpeg') {
        contentType = MediaType('image', 'jpeg');
      } else {
        contentType = MediaType('image', 'jpeg'); // default
      }
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'avatar', // Field name expected by Django backend
          avatarFile.path,
          contentType: contentType,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final updatedData = jsonDecode(response.body);
      await userService.setUserData(updatedData);
      return true;
    } else {
      print('Update profile error: ${response.statusCode} - ${response.body}');
      return false;
    }
  } catch (e) {
    print('Update profile exception: $e');
    return false;
  }
}
