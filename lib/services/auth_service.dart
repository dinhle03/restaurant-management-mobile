import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config_url.dart';
import 'dart:convert';

class AuthService {
  // URL gốc cho AccountApi
  String get apiUrl => "${Config_URL.baseApiUrl}/AccountApi";

  // ---------------- LOGIN ----------------
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/Login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "Email": email,
          "Password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        bool isSuccess = data['isSuccess'];
        if (!isSuccess) {
          return {"success": false, "message": data['message']};
        }

        String token = data['token'];
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

        final userId = decodedToken['userId'] ?? '';
        final role = decodedToken['role'] ?? '';
        final userName = decodedToken['userName'] ?? '';
        final email = decodedToken['email'] ?? '';

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        await prefs.setString('user_id', userId);
        await prefs.setString('role', role);
        await prefs.setString('user_name', userName);
        await prefs.setString('email', email);

        return {
          "success": true,
          "token": token,
          "decodedToken": decodedToken,
          "userId": userId,
          "role": role,
          "userName": userName,
          "email": email,
        };
      } else {
        return {
          "success": false,
          "message": "Failed to login: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {"success": false, "message": "Network error: $e"};
    }
  }

  // ---------------- REGISTER ----------------
  Future<Map<String, dynamic>> register({
    required String name,
    required String phoneNumber,
    required String dateOfBirth,
    required int gender,
    required int rankId,
    required String email,
    required String normalizedEmail,
    required String normalizedUserName,
    required String userName,
    required String password,
    required String confirmPassword,
    File? imageFile,
  }) async {
    final url = Uri.parse('$apiUrl/Register');

    try {
      var request = http.MultipartRequest('POST', url);

      request.fields['Name'] = name;
      request.fields['PhoneNumber'] = phoneNumber;
      request.fields['DateOfBirth'] = dateOfBirth;
      request.fields['Gender'] = gender.toString();
      request.fields['RankId'] = rankId.toString();
      request.fields['Email'] = email;
      request.fields['NormalizedEmail'] = normalizedEmail;
      request.fields['NormalizedUserName'] = normalizedUserName;
      request.fields['UserName'] = userName;
      request.fields['Password'] = password;
      request.fields['ConfirmPassword'] = confirmPassword;

      if (imageFile != null && await imageFile.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('ImageFile', imageFile.path),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("🔹 Status Code: ${response.statusCode}");
      print("🔹 Response Body: ${response.body}");

      dynamic parsedBody;

      // ✅ Kiểm tra phản hồi có phải JSON không
      try {
        parsedBody = jsonDecode(response.body);
      } catch (_) {
        parsedBody = {"message": response.body}; // fallback nếu không phải JSON
      }

      return {
        "statusCode": response.statusCode,
        "body": parsedBody,
        "success": response.statusCode == 200,
      };
    } catch (e) {
      return {
        "statusCode": 500,
        "success": false,
        "body": {"message": "${e.toString()}"},
      };
    }
  }

  // ---------------- GET USER ID ----------------
  Future<String?> getUserIdFromToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null) return null;

    final decoded = JwtDecoder.decode(token);
    final userId = decoded['userId'];
    print("👤 UserId lấy từ token: $userId");
    return userId;
  }
}
