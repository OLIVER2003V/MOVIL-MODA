import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'storage_service.dart';

class OutfitService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Genera un outfit recomendado por IA
  /// [userId] - ID del usuario
  /// [event] - Tipo de evento (ej: "cena formal", "reunión de trabajo")
  /// [weather] - Clima (ej: "templado", "frío", "caluroso")
  static Future<OutfitGenerationResponse> generateOutfit({
    required String userId,
    required String event,
    required String weather,
  }) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/ai/generate-outfit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'userId': userId,
          'event': event,
          'weather': weather,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return OutfitGenerationResponse.fromJson(data);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al generar outfit');
      }
    } catch (e) {
      throw Exception('Error al generar outfit: $e');
    }
  }

  /// Obtiene las prendas de un outfit específico
  /// [outfitId] - ID del outfit
  static Future<List<Garment>> getGarmentsByOutfitId(String outfitId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticación');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/garment/$outfitId/outfit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Garment.fromJson(item)).toList();
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al obtener prendas');
      }
    } catch (e) {
      throw Exception('Error al obtener prendas: $e');
    }
  }
}

/// Modelo para la respuesta de generación de outfit
class OutfitGenerationResponse {
  final bool success;
  final GeneratedOutfit outfit;
  final AiSuggestion? aiSuggestion;

  OutfitGenerationResponse({
    required this.success,
    required this.outfit,
    this.aiSuggestion,
  });

  factory OutfitGenerationResponse.fromJson(Map<String, dynamic> json) {
    return OutfitGenerationResponse(
      success: json['success'] ?? false,
      outfit: GeneratedOutfit.fromJson(json['outfit']),
      aiSuggestion: json['aiSuggestion'] != null
          ? AiSuggestion.fromJson(json['aiSuggestion'])
          : null,
    );
  }
}

/// Modelo para el outfit generado
class GeneratedOutfit {
  final String id;
  final String name;
  final String? description;
  final List<GarmentOutfit> garmentOutfits;

  GeneratedOutfit({
    required this.id,
    required this.name,
    this.description,
    required this.garmentOutfits,
  });

  factory GeneratedOutfit.fromJson(Map<String, dynamic> json) {
    return GeneratedOutfit(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'],
      garmentOutfits: (json['garmentOutfits'] as List<dynamic>?)
              ?.map((item) => GarmentOutfit.fromJson(item))
              .toList() ??
          [],
    );
  }
}

/// Modelo para la relación prenda-outfit
class GarmentOutfit {
  final int order;
  final Garment garment;

  GarmentOutfit({
    required this.order,
    required this.garment,
  });

  factory GarmentOutfit.fromJson(Map<String, dynamic> json) {
    return GarmentOutfit(
      order: json['order'] ?? 0,
      garment: Garment.fromJson(json['garment']),
    );
  }
}

/// Modelo para una prenda
class Garment {
  final String id;
  final String? name;
  final String? path;
  final String? pathLocal;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? closetId;

  Garment({
    required this.id,
    this.name,
    this.path,
    this.pathLocal,
    this.createdAt,
    this.updatedAt,
    this.closetId,
  });

  factory Garment.fromJson(Map<String, dynamic> json) {
    return Garment(
      id: json['id'],
      name: json['name'],
      path: json['path'],
      pathLocal: json['pathLocal'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      closetId: json['closetId'],
    );
  }
}

/// Modelo para la sugerencia de IA
class AiSuggestion {
  final String? reasoning;
  final String? tips;
  final Map<String, dynamic>? raw;

  AiSuggestion({
    this.reasoning,
    this.tips,
    this.raw,
  });

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    return AiSuggestion(
      reasoning: json['reasoning'],
      tips: json['tips'],
      raw: json,
    );
  }
}
