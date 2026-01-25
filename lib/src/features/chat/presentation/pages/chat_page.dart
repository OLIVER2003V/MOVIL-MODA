import 'package:flutter/material.dart';
import '../../../../core/services/outfit_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/post_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  final _eventController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedWeather;
  bool _isLoading = false;
  String _loadingMessage = '';
  int _loadingStep = 0;

  OutfitGenerationResponse? _generatedOutfit;
  List<Garment>? _outfitGarments;
  String? _errorMessage;
  bool _isSharing = false;
  bool _isShared = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<String> _weatherOptions = [
    'Frío',
    'Templado',
    'Caluroso',
    'Lluvioso',
    'Ventoso',
  ];

  final List<String> _loadingMessages = [
    'Analizando tu armario...',
    'Consultando tendencias de moda...',
    'Combinando colores y estilos...',
    'Seleccionando las mejores prendas...',
    'Creando tu outfit perfecto...',
    'Casi listo...',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _eventController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _generateOutfit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedWeather == null) {
      setState(() {
        _errorMessage = 'Por favor selecciona el clima';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingStep = 0;
      _loadingMessage = _loadingMessages[0];
      _errorMessage = null;
      _generatedOutfit = null;
      _outfitGarments = null;
    });

    // Simular progreso de carga
    _startLoadingAnimation();

    try {
      final user = await StorageService.getUser();
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await OutfitService.generateOutfit(
        userId: user.id,
        event: _eventController.text.trim(),
        weather: _selectedWeather!.toLowerCase(),
      );

      setState(() {
        _loadingMessage = 'Cargando prendas del outfit...';
      });

      // Obtener las prendas del outfit generado
      final garments =
          await OutfitService.getGarmentsByOutfitId(response.outfit.id);

      setState(() {
        _generatedOutfit = response;
        _outfitGarments = garments;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _startLoadingAnimation() {
    Future.doWhile(() async {
      if (!_isLoading) return false;
      await Future.delayed(const Duration(seconds: 2));
      if (!_isLoading) return false;
      setState(() {
        _loadingStep = (_loadingStep + 1) % _loadingMessages.length;
        _loadingMessage = _loadingMessages[_loadingStep];
      });
      return true;
    });
  }

  void _resetForm() {
    setState(() {
      _eventController.clear();
      _selectedWeather = null;
      _generatedOutfit = null;
      _outfitGarments = null;
      _errorMessage = null;
      _isSharing = false;
      _isShared = false;
    });
  }

  Future<void> _shareOutfit() async {
    if (_generatedOutfit == null || _isSharing) return;

    setState(() {
      _isSharing = true;
    });

    try {
      await PostService.createPost(_generatedOutfit!.outfit.id);
      setState(() {
        _isShared = true;
        _isSharing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('Outfit compartido en la comunidad'),
              ],
            ),
            backgroundColor: AppPalette.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSharing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(e.toString().replaceAll('Exception: ', ''))),
              ],
            ),
            backgroundColor: AppPalette.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Outfit IA'),
        actions: [
          if (_generatedOutfit != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _resetForm,
              tooltip: 'Nueva recomendación',
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingView()
            : _generatedOutfit != null
                ? _buildResultView()
                : _buildFormView(),
      ),
    );
  }

  Widget _buildFormView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppPalette.primaryGradient,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Recomendador de Outfit',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dime el evento y el clima, y te recomendaré el outfit perfecto de tu armario',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Campo de evento
            Text(
              'Evento',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _eventController,
              decoration: InputDecoration(
                hintText: 'Ej: Cena formal, Reunión de trabajo, Cita casual...',
                prefixIcon: const Icon(Icons.event),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor describe el evento';
                }
                return null;
              },
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 24),

            // Selector de clima
            Text(
              'Clima',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _weatherOptions.map((weather) {
                final isSelected = _selectedWeather == weather;
                return ChoiceChip(
                  label: Text(weather),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedWeather = selected ? weather : null;
                      _errorMessage = null;
                    });
                  },
                  avatar: Icon(
                    _getWeatherIcon(weather),
                    size: 18,
                    color: isSelected ? Colors.white : AppPalette.charcoalGray,
                  ),
                  selectedColor: AppPalette.softCoral,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppPalette.charcoalGray,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList(),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppPalette.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppPalette.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: AppPalette.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Botón de generar
            ElevatedButton.icon(
              onPressed: _generateOutfit,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generar Outfit'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppPalette.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppPalette.softCoral.withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.checkroom,
                  size: 50,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              _loadingMessage,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: AppPalette.softGray.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation<Color>(AppPalette.softCoral),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Esto puede tomar unos segundos...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppPalette.charcoal.withOpacity(0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView() {
    final outfit = _generatedOutfit!.outfit;
    final garments = _outfitGarments ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header del outfit
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppPalette.primaryGradient,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                Text(
                  outfit.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                if (outfit.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    outfit.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Sugerencia de IA
          if (_generatedOutfit!.aiSuggestion != null) ...[
            _buildAiSuggestionCard(),
            const SizedBox(height: 24),
          ],

          // Título de prendas
          Row(
            children: [
              Icon(Icons.checkroom, color: AppPalette.softCoral),
              const SizedBox(width: 8),
              Text(
                'Prendas del Outfit',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppPalette.softCoral.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${garments.length} prendas',
                  style: TextStyle(
                    color: AppPalette.softCoral,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Grid de prendas
          if (garments.isEmpty)
            _buildEmptyGarmentsMessage()
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: garments.length,
              itemBuilder: (context, index) {
                return _buildGarmentCard(garments[index], index + 1);
              },
            ),

          const SizedBox(height: 24),

          // Botón de compartir outfit
          if (!_isShared)
            ElevatedButton.icon(
              onPressed: _isSharing ? null : _shareOutfit,
              icon: _isSharing
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.share),
              label: Text(_isSharing ? 'Compartiendo...' : 'Compartir en Comunidad'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppPalette.darkNavy,
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                color: AppPalette.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(color: AppPalette.success.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: AppPalette.success),
                  const SizedBox(width: 12),
                  Text(
                    'Compartido en la comunidad',
                    style: TextStyle(
                      color: AppPalette.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),

          // Botón para nueva recomendación
          OutlinedButton.icon(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh),
            label: const Text('Nueva Recomendación'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSuggestionCard() {
    final suggestion = _generatedOutfit!.aiSuggestion!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppPalette.gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.lightbulb,
                    color: AppPalette.gold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Sugerencia de IA',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            if (suggestion.reasoning != null) ...[
              const SizedBox(height: 12),
              Text(
                suggestion.reasoning!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (suggestion.tips != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.sage.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.tips_and_updates,
                      color: AppPalette.sage,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        suggestion.tips!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppPalette.charcoal,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGarmentCard(Garment garment, int order) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen de la prenda
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (garment.path != null)
                  Image.network(
                    garment.path!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderImage();
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                          color: AppPalette.softCoral,
                        ),
                      );
                    },
                  )
                else
                  _buildPlaceholderImage(),

                // Badge de orden
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppPalette.softCoral,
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
              ],
            ),
          ),

          // Info de la prenda
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              garment.name ?? 'Prenda ${garment.id.substring(0, 8)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: AppPalette.lightGray,
      child: Center(
        child: Icon(
          Icons.checkroom,
          size: 40,
          color: AppPalette.softGray,
        ),
      ),
    );
  }

  Widget _buildEmptyGarmentsMessage() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppPalette.lightGray,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: AppPalette.softGray,
          ),
          const SizedBox(height: 16),
          Text(
            'No se encontraron prendas',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppPalette.charcoal,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'El outfit fue creado pero no se pudieron cargar las prendas',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppPalette.charcoal.withOpacity(0.6),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String weather) {
    switch (weather.toLowerCase()) {
      case 'frío':
        return Icons.ac_unit;
      case 'templado':
        return Icons.wb_sunny;
      case 'caluroso':
        return Icons.whatshot;
      case 'lluvioso':
        return Icons.water_drop;
      case 'ventoso':
        return Icons.air;
      default:
        return Icons.wb_cloudy;
    }
  }
}
