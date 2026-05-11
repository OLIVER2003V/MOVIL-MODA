import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/profile/data/models/user_attribute_model.dart';
import '../config/api_config.dart';
import 'storage_service.dart';

class UserAttributeService {
  static String get baseUrl => '${ApiConfig.baseUrl}/user-attribute';

  // Enviar atributos del usuario
  static Future<void> saveUserAttributes(UserAttribute attributes) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(attributes.toJson()),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al guardar atributos');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener atributos del usuario
  static Future<UserAttribute?> getUserAttributes(String userId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        // Sin token, retornar null (irá al onboarding después del login)
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/by-user/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UserAttribute.fromJson(data);
      } else {
        // 404 u otro error = no hay atributos, retornar null
        return null;
      }
    } catch (e) {
      // Error de conexión o parsing, retornar null para no bloquear el flujo
      // El usuario irá al onboarding y podrá completar sus datos
      return null;
    }
  }
}
