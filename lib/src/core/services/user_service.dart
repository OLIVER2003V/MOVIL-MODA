import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'storage_service.dart';

class UserService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Registra el token FCM del usuario
  static Future<void> registerFcmToken(String fcmToken) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticacion');
      }

      final user = await StorageService.getUser();
      if (user == null) {
        throw Exception('No hay usuario autenticado');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/users/register-fcm/${user.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'fcmToken': fcmToken}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al registrar FCM token');
      }
    } catch (e) {
      throw Exception('Error al registrar FCM token: $e');
    }
  }
}
