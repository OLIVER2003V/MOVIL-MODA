import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/post_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/community_provider.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommunityProvider>().loadPosts();
    });
  }

  void _showLoginRequired() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            Text('Inicia sesion para reaccionar'),
          ],
        ),
        backgroundColor: AppPalette.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppPalette.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _toggleReaction(Post post) async {
    final provider = context.read<CommunityProvider>();

    if (!provider.hasUser) {
      _showLoginRequired();
      return;
    }

    final success = await provider.toggleReaction(post.id);
    if (!success && mounted) {
      _showError('Error al procesar la reacción');
    }
  }

  void _showReactionsSheet(Post post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ReactionsBottomSheet(postId: post.id),
    );
  }

  void _showPostDetail(Post post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PostDetailSheet(
        post: post,
        onToggleReaction: () => _toggleReaction(post),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CommunityProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Comunidad'),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => provider.loadPosts(force: true),
                tooltip: 'Actualizar',
              ),
            ],
          ),
          body: _buildBody(provider),
        );
      },
    );
  }

  Widget _buildBody(CommunityProvider provider) {
    if (provider.isLoading && !provider.hasData) {
      return _buildLoadingView();
    }

    if (provider.errorMessage != null && !provider.hasData) {
      return _buildErrorView(provider);
    }

    if (!provider.hasData) {
      return _buildEmptyView();
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadPosts(force: true),
      color: AppPalette.softCoral,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: provider.posts.length,
        itemBuilder: (context, index) {
          return FadeInUp(
            duration: Duration(milliseconds: 300 + (index * 100)),
            child: _buildPostCard(provider, provider.posts[index]),
          );
        },
      ),
    );
  }

  Widget _buildLoadingView() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Cargando publicaciones...',
            style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(CommunityProvider provider) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppPalette.error.withOpacity(0.7),
            ),
            const SizedBox(height: 16),
            Text(
              'Error al cargar',
              style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage!,
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.loadPosts(force: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline,
                size: 60,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sin publicaciones',
              style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Se el primero en compartir tu outfit con la comunidad',
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(CommunityProvider provider, Post post) {
    final outfit = post.outfit;
    final garments = outfit?.garmentOutfits ?? [];
    final hasReacted = provider.hasReacted(post.id);
    final isLoadingReaction = provider.isLoadingReaction(post.id);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header del post
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar placeholder
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppPalette.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.checkroom,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        outfit?.name ?? 'Outfit',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _formatDate(post.createdAt),
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (outfit?.score != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppPalette.gold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 16, color: AppPalette.gold),
                        const SizedBox(width: 4),
                        Text(
                          '${outfit!.score}',
                          style: TextStyle(
                            color: AppPalette.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Descripcion si existe
          if (outfit?.description != null && outfit!.description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                outfit.description!,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          const SizedBox(height: 12),

          // Grid de prendas
          if (garments.isNotEmpty)
            GestureDetector(
              onTap: () => _showPostDetail(post),
              child: _buildGarmentsPreview(garments),
            ),

          // Barra de reacciones
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Boton de reaccion
                GestureDetector(
                  onTap: isLoadingReaction ? null : () => _toggleReaction(post),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: hasReacted
                          ? theme.colorScheme.primary.withOpacity(0.15)
                          : (isDark ? AppPalette.gray700 : AppPalette.lightGray),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: hasReacted
                            ? theme.colorScheme.primary.withOpacity(0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLoadingReaction)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.primary,
                            ),
                          )
                        else
                          Icon(
                            hasReacted ? Icons.favorite : Icons.favorite_border,
                            color: hasReacted ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                            size: 22,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          '${post.reactionCount}',
                          style: TextStyle(
                            color: hasReacted ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Ver quienes reaccionaron
                if (post.reactionCount > 0)
                  GestureDetector(
                    onTap: () => _showReactionsSheet(post),
                    child: Text(
                      'Ver reacciones',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),

                const Spacer(),

                // Boton ver detalle
                IconButton(
                  onPressed: () => _showPostDetail(post),
                  icon: Icon(
                    Icons.fullscreen,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  tooltip: 'Ver completo',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGarmentsPreview(List<PostGarmentOutfit> garments) {
    // Ordenar por orden
    final sorted = List<PostGarmentOutfit>.from(garments)
      ..sort((a, b) => a.order.compareTo(b.order));

    // Mostrar maximo 4 prendas en el preview
    final previewGarments = sorted.take(4).toList();
    final remaining = garments.length - 4;

    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Primera prenda (mas grande)
          if (previewGarments.isNotEmpty)
            Expanded(
              flex: 2,
              child: _buildGarmentImage(
                previewGarments[0].garment,
                previewGarments[0].order,
                BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

          const SizedBox(width: 4),

          // Resto de prendas
          if (previewGarments.length > 1)
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Expanded(
                    child: _buildGarmentImage(
                      previewGarments[1].garment,
                      previewGarments[1].order,
                      BorderRadius.only(topRight: Radius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: previewGarments.length > 2
                        ? _buildGarmentImage(
                            previewGarments[2].garment,
                            previewGarments[2].order,
                            BorderRadius.only(bottomRight: Radius.circular(16)),
                            overlay: remaining > 0 ? '+$remaining' : null,
                          )
                        : Builder(
                            builder: (context) {
                              final isDark = Theme.of(context).brightness == Brightness.dark;
                              return Container(
                                decoration: BoxDecoration(
                                  color: isDark ? AppPalette.gray700 : AppPalette.lightGray,
                                  borderRadius:
                                      BorderRadius.only(bottomRight: Radius.circular(16)),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.checkroom,
                                    color: isDark ? AppPalette.gray500 : AppPalette.gray400,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGarmentImage(
    PostGarment? garment,
    int order,
    BorderRadius borderRadius, {
    String? overlay,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppPalette.gray700 : AppPalette.lightGray,
            borderRadius: borderRadius,
          ),
          clipBehavior: Clip.antiAlias,
          child: garment?.path != null
              ? Image.network(
                  garment!.path!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(Icons.checkroom, color: isDark ? AppPalette.gray500 : AppPalette.gray400, size: 32),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    );
                  },
                )
              : Center(
                  child: Icon(Icons.checkroom, color: isDark ? AppPalette.gray500 : AppPalette.gray400, size: 32),
                ),
        ),

        // Badge de orden
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$order',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),

        // Overlay para mas prendas
        if (overlay != null)
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: borderRadius,
            ),
            child: Center(
              child: Text(
                overlay,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} dias';

    return '${date.day}/${date.month}/${date.year}';
  }
}

/// Bottom sheet para ver reacciones
class _ReactionsBottomSheet extends StatefulWidget {
  final String postId;

  const _ReactionsBottomSheet({required this.postId});

  @override
  State<_ReactionsBottomSheet> createState() => _ReactionsBottomSheetState();
}

class _ReactionsBottomSheetState extends State<_ReactionsBottomSheet> {
  List<Interaction> _reactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReactions();
  }

  Future<void> _loadReactions() async {
    try {
      final reactions = await PostService.getPostReactions(widget.postId);
      if (!mounted) return;
      setState(() {
        _reactions = reactions;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Titulo
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.favorite, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Text(
                      'Reacciones',
                      style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_reactions.length}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 1),

              // Lista de reacciones
              Expanded(
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(color: theme.colorScheme.primary),
                      )
                    : _reactions.isEmpty
                        ? Center(
                            child: Text(
                              'Sin reacciones',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withOpacity(0.5),
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _reactions.length,
                            itemBuilder: (context, index) {
                              final reaction = _reactions[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: AppPalette.primaryGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      reaction.user?.name.substring(0, 1).toUpperCase() ??
                                          '?',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  reaction.user?.name ?? 'Usuario',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  reaction.user?.email ?? '',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                                    fontSize: 13,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.favorite,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bottom sheet para ver detalle del post
class _PostDetailSheet extends StatelessWidget {
  final Post post;
  final VoidCallback onToggleReaction;

  const _PostDetailSheet({
    required this.post,
    required this.onToggleReaction,
  });

  @override
  Widget build(BuildContext context) {
    final outfit = post.outfit;
    final garments = outfit?.garmentOutfits ?? [];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Ordenar por orden
    final sorted = List<PostGarmentOutfit>.from(garments)
      ..sort((a, b) => a.order.compareTo(b.order));

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppPalette.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(Icons.checkroom, color: Colors.white, size: 26),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            outfit?.name ?? 'Outfit',
                            style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (outfit?.description != null)
                            Text(
                              outfit!.description!,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 14,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    if (outfit?.score != null)
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppPalette.gold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.star, size: 18, color: AppPalette.gold),
                            const SizedBox(width: 4),
                            Text(
                              '${outfit!.score}',
                              style: TextStyle(
                                color: AppPalette.gold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              Divider(height: 1),

              // Grid de prendas
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final go = sorted[index];
                    return _buildDetailGarmentCard(context, go.garment, go.order);
                  },
                ),
              ),

              // Barra de reaccion inferior
              Consumer<CommunityProvider>(
                builder: (context, provider, child) {
                  final hasReacted = provider.hasReacted(post.id);
                  final isLoading = provider.isLoadingReaction(post.id);
                  final currentPost = provider.getPost(post.id) ?? post;

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Row(
                        children: [
                          // Contador de reacciones
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.favorite,
                                  color: theme.colorScheme.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${currentPost.reactionCount} reacciones',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Boton de reaccion
                          GestureDetector(
                            onTap: isLoading ? null : onToggleReaction,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: hasReacted
                                    ? theme.colorScheme.primary
                                    : (isDark ? AppPalette.gray700 : AppPalette.lightGray),
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Row(
                                children: [
                                  if (isLoading)
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color:
                                            hasReacted ? Colors.white : theme.colorScheme.primary,
                                      ),
                                    )
                                  else
                                    Icon(
                                      hasReacted ? Icons.favorite : Icons.favorite_border,
                                      color:
                                          hasReacted ? Colors.white : theme.colorScheme.onSurface,
                                      size: 22,
                                    ),
                                  const SizedBox(width: 8),
                                  Text(
                                    hasReacted ? 'Te gusta' : 'Me gusta',
                                    style: TextStyle(
                                      color:
                                          hasReacted ? Colors.white : theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailGarmentCard(
      BuildContext context, PostGarment? garment, int order) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (garment?.path != null)
                  Image.network(
                    garment!.path!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: isDark ? AppPalette.gray700 : AppPalette.lightGray,
                        child: Center(
                          child: Icon(
                            Icons.checkroom,
                            size: 40,
                            color: isDark ? AppPalette.gray500 : AppPalette.gray400,
                          ),
                        ),
                      );
                    },
                  )
                else
                  Container(
                    color: isDark ? AppPalette.gray700 : AppPalette.lightGray,
                    child: Center(
                      child: Icon(
                        Icons.checkroom,
                        size: 40,
                        color: isDark ? AppPalette.gray500 : AppPalette.gray400,
                      ),
                    ),
                  ),

                // Badge de orden
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$order',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),

                // Badge de categoria
                if (garment?.category != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        garment!.category!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  garment?.name ?? 'Prenda',
                  style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (garment?.description != null)
                  Text(
                    garment!.description!,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
