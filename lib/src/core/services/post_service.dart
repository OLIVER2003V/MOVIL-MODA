import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'storage_service.dart';

class PostService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Crear un post (compartir outfit)
  static Future<Post> createPost(String outfitId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticacion');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/post'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'outfitId': outfitId}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Post.fromJson(json.decode(response.body));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al crear post');
      }
    } catch (e) {
      throw Exception('Error al crear post: $e');
    }
  }

  /// Listar todos los posts
  static Future<List<Post>> getAllPosts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/post'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Post.fromJson(item)).toList();
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al obtener posts');
      }
    } catch (e) {
      throw Exception('Error al obtener posts: $e');
    }
  }

  /// Obtener un post por ID
  static Future<Post> getPostById(String postId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/post/$postId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return Post.fromJson(json.decode(response.body));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Post no encontrado');
      }
    } catch (e) {
      throw Exception('Error al obtener post: $e');
    }
  }

  /// Reaccionar a un post
  static Future<Interaction> reactToPost(String postId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticacion');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/post/$postId/react'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Interaction.fromJson(json.decode(response.body));
      } else if (response.statusCode == 409) {
        throw Exception('Ya reaccionaste a este post');
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al reaccionar');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }

  /// Quitar reaccion de un post
  static Future<void> removeReaction(String postId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticacion');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/post/$postId/react'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        if (response.statusCode == 404) {
          throw Exception('No has reaccionado a este post');
        }
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al quitar reaccion');
      }
    } catch (e) {
      throw Exception('$e');
    }
  }

  /// Listar usuarios que han reaccionado a un post
  static Future<List<Interaction>> getPostReactions(String postId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/post/$postId/reactions'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Interaction.fromJson(item)).toList();
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al obtener reacciones');
      }
    } catch (e) {
      throw Exception('Error al obtener reacciones: $e');
    }
  }

  /// Eliminar un post
  static Future<void> deletePost(String postId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        throw Exception('No hay token de autenticacion');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/post/$postId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Error al eliminar post');
      }
    } catch (e) {
      throw Exception('Error al eliminar post: $e');
    }
  }

  /// Verificar si el usuario actual ha reaccionado a un post
  static Future<bool> hasUserReacted(String postId) async {
    try {
      final user = await StorageService.getUser();
      if (user == null) return false;

      final reactions = await getPostReactions(postId);
      return reactions.any((reaction) => reaction.userId == user.id);
    } catch (e) {
      return false;
    }
  }
}

/// Modelo para Post
class Post {
  final String id;
  final int reactionCount;
  final String outfitId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PostOutfit? outfit;

  Post({
    required this.id,
    required this.reactionCount,
    required this.outfitId,
    required this.createdAt,
    required this.updatedAt,
    this.outfit,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      reactionCount: json['reactionCount'] ?? 0,
      outfitId: json['outfitId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      outfit: json['outfit'] != null ? PostOutfit.fromJson(json['outfit']) : null,
    );
  }
}

/// Modelo para Outfit en Post
class PostOutfit {
  final String id;
  final String name;
  final int? score;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<PostGarmentOutfit> garmentOutfits;

  PostOutfit({
    required this.id,
    required this.name,
    this.score,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.garmentOutfits,
  });

  factory PostOutfit.fromJson(Map<String, dynamic> json) {
    return PostOutfit(
      id: json['id'],
      name: json['name'] ?? '',
      score: json['score'],
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      garmentOutfits: (json['garmentOutfits'] as List<dynamic>?)
              ?.map((item) => PostGarmentOutfit.fromJson(item))
              .toList() ??
          [],
    );
  }
}

/// Modelo para GarmentOutfit en Post
class PostGarmentOutfit {
  final String id;
  final String garmentId;
  final String outfitId;
  final int order;
  final DateTime createdAt;
  final PostGarment? garment;

  PostGarmentOutfit({
    required this.id,
    required this.garmentId,
    required this.outfitId,
    required this.order,
    required this.createdAt,
    this.garment,
  });

  factory PostGarmentOutfit.fromJson(Map<String, dynamic> json) {
    return PostGarmentOutfit(
      id: json['id'],
      garmentId: json['garmentId'],
      outfitId: json['outfitId'],
      order: json['order'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      garment: json['garment'] != null ? PostGarment.fromJson(json['garment']) : null,
    );
  }
}

/// Modelo para Garment en Post
class PostGarment {
  final String id;
  final String? name;
  final String? description;
  final String? category;
  final String? path;
  final String? pathLocal;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? closetId;

  PostGarment({
    required this.id,
    this.name,
    this.description,
    this.category,
    this.path,
    this.pathLocal,
    required this.createdAt,
    required this.updatedAt,
    this.closetId,
  });

  factory PostGarment.fromJson(Map<String, dynamic> json) {
    return PostGarment(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      path: json['path'],
      pathLocal: json['pathLocal'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      closetId: json['closetId'],
    );
  }
}

/// Modelo para Interaction (reaccion)
class Interaction {
  final String id;
  final String userId;
  final String postId;
  final DateTime createdAt;
  final InteractionUser? user;

  Interaction({
    required this.id,
    required this.userId,
    required this.postId,
    required this.createdAt,
    this.user,
  });

  factory Interaction.fromJson(Map<String, dynamic> json) {
    return Interaction(
      id: json['id'],
      userId: json['userId'],
      postId: json['postId'],
      createdAt: DateTime.parse(json['createdAt']),
      user: json['user'] != null ? InteractionUser.fromJson(json['user']) : null,
    );
  }
}

/// Modelo para User en Interaction
class InteractionUser {
  final String id;
  final String name;
  final String email;

  InteractionUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory InteractionUser.fromJson(Map<String, dynamic> json) {
    return InteractionUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }
}
