import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = "https://mudassar.ahmeii.online/api";

  // Sync Firebase User with MySQL
  Future<bool> syncUser(UserModel user) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/sync_user.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firebase_uid': user.id,
          'name': user.name,
          'email': user.email,
          'role': user.role,
          'status': user.status,
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      debugPrint("API Error syncUser: $e");
      return false;
    }
  }

  // Delete User from MySQL
  Future<bool> deleteUser(String uid) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_user.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firebase_uid': uid,
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['status'] == 'success';
      }
      return false;
    } catch (e) {
      debugPrint("API Error deleteUser: $e");
      return false;
    }
  }

  // Upload Profile Picture to Server
  Future<String?> uploadProfilePic(String uid, Uint8List fileBytes, String fileName) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload_profile_pic.php'));
      request.fields['firebase_uid'] = uid;
      request.files.add(http.MultipartFile.fromBytes('image', fileBytes, filename: fileName));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['status'] == 'success') return result['url'];
      }
      return null;
    } catch (e) {
      debugPrint("API Error uploadPic: $e");
      return null;
    }
  }

  // Upload Task/Assignment File to Server
  Future<String?> uploadTaskFile(String taskId, Uint8List fileBytes, String fileName) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload_task.php'));
      request.fields['task_id'] = taskId;
      request.files.add(http.MultipartFile.fromBytes('file', fileBytes, filename: fileName));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['status'] == 'success') return result['url'];
      }
      return null;
    } catch (e) {
      debugPrint("API Error uploadTask: $e");
      return null;
    }
  }
}
