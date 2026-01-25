import 'package:flutter/foundation.dart';
import '../../../../core/services/post_service.dart';
import '../../../../core/services/storage_service.dart';

class CommunityProvider extends ChangeNotifier {
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;
  final Set<String> _reactedPostIds = {};
  final Map<String, bool> _loadingReactions = {};
  DateTime? _lastFetch;

  // Getters
  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get currentUserId => _currentUserId;
  bool get hasData => _posts.isNotEmpty;
  bool get hasUser => _currentUserId != null;

  /// Verifica si el usuario ha reaccionado a un post
  bool hasReacted(String postId) => _reactedPostIds.contains(postId);

  /// Verifica si se está cargando la reacción de un post
  bool isLoadingReaction(String postId) => _loadingReactions[postId] == true;

  /// Carga los posts de la comunidad
  /// Si [force] es true, ignora el caché y hace la petición
  Future<void> loadPosts({bool force = false}) async {
    // Si ya está cargando, no hacer nada
    if (_isLoading) return;

    // Si hay datos recientes (menos de 2 minutos) y no es forzado, usar caché
    if (!force && _posts.isNotEmpty && _lastFetch != null) {
      final diff = DateTime.now().difference(_lastFetch!);
      if (diff.inMinutes < 2) {
        return;
      }
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Obtener usuario actual
      final user = await StorageService.getUser();
      _currentUserId = user?.id;

      // Cargar posts
      final posts = await PostService.getAllPosts();

      // Verificar reacciones del usuario
      if (_currentUserId != null) {
        _reactedPostIds.clear();
        for (final post in posts) {
          final hasReacted = await PostService.hasUserReacted(post.id);
          if (hasReacted) {
            _reactedPostIds.add(post.id);
          }
        }
      }

      _posts = posts;
      _lastFetch = DateTime.now();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alterna la reacción de un post
  /// Retorna true si la operación fue exitosa
  Future<bool> toggleReaction(String postId) async {
    if (_currentUserId == null) return false;
    if (_loadingReactions[postId] == true) return false;

    _loadingReactions[postId] = true;
    notifyListeners();

    try {
      final hasReacted = _reactedPostIds.contains(postId);

      if (hasReacted) {
        await PostService.removeReaction(postId);
        _reactedPostIds.remove(postId);
        // Actualizar el contador localmente
        _updatePostReactionCount(postId, -1);
      } else {
        await PostService.reactToPost(postId);
        _reactedPostIds.add(postId);
        // Actualizar el contador localmente
        _updatePostReactionCount(postId, 1);
      }

      _loadingReactions[postId] = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loadingReactions[postId] = false;
      notifyListeners();
      return false;
    }
  }

  /// Actualiza el contador de reacciones de un post localmente
  void _updatePostReactionCount(String postId, int delta) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = Post(
        id: post.id,
        reactionCount: post.reactionCount + delta,
        outfitId: post.outfitId,
        createdAt: post.createdAt,
        updatedAt: post.updatedAt,
        outfit: post.outfit,
      );
    }
  }

  /// Obtiene un post por su ID
  Post? getPost(String postId) {
    try {
      return _posts.firstWhere((p) => p.id == postId);
    } catch (e) {
      return null;
    }
  }

  /// Limpia el estado (útil para logout)
  void clear() {
    _posts = [];
    _currentUserId = null;
    _reactedPostIds.clear();
    _loadingReactions.clear();
    _lastFetch = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
