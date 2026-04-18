import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Use your computer's IP address if testing on a real device,
  // or 10.0.2.2 for Android Emulator
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static Future<bool> sendSOSAlert(String userId, double lat, double long) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/sos-alert/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "latitude": lat,
          "longitude": long,
          "timestamp": DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        print("Django Error: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Connection Error: $e");
      return false;
    }
  }
}