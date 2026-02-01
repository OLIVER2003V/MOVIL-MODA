import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/user_attribute_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/user_attribute_model.dart';
import 'package:animate_do/animate_do.dart';

class UserAttributesOnboardingPage extends StatefulWidget {
  final String userId;

  const UserAttributesOnboardingPage({super.key, required this.userId});

  @override
  State<UserAttributesOnboardingPage> createState() =>
      _UserAttributesOnboardingPageState();
}

class _UserAttributesOnboardingPageState
    extends State<UserAttributesOnboardingPage> {
  int _currentStep = 0;
  bool _isLoading = false;

  // Datos del formulario
  String? _gender;
  int? _age;
  double? _stature;
  double? _weight;
  String? _profession;
  String? _testType;
  String? _faceType;

  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentStep);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Header con progreso
            _buildHeader(),
            // Contenido del paso actual
            Expanded(
              child: PageView(
                physics: const NeverScrollableScrollPhysics(),
                controller: _pageController,
                children: [
                  _buildGenderStep(),
                  _buildAgeStep(),
                  _buildPhysicalStep(),
                  _buildProfessionStep(),
                  _buildSkinToneStep(),
                  _buildFaceTypeStep(),
                ],
              ),
            ),
            // Botones de navegación
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final totalSteps = 6;
    final progress = (_currentStep + 1) / totalSteps;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppPalette.softGray.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppPalette.softCoral,
                  ),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${_currentStep + 1}/$totalSteps',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.charcoalGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _getStepTitle(_currentStep),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppPalette.charcoalGray,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _getStepSubtitle(_currentStep),
            style: TextStyle(
              fontSize: 14,
              color: AppPalette.charcoalGray.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGenderStep() {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_outline, size: 80, color: AppPalette.softCoral),
            const SizedBox(height: 40),
            ..._genders.map(
              (gender) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildSelectionCard(
                  title: gender,
                  icon: Icons.person,
                  isSelected: _gender == gender,
                  onTap: () => setState(() => _gender = gender),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeStep() {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cake_outlined, size: 80, color: AppPalette.softCoral),
            const SizedBox(height: 40),
            Text(
              '¿Cuántos años tienes?',
              style: TextStyle(
                fontSize: 18,
                color: AppPalette.charcoalGray.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppPalette.softCoral.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  if (_age != null)
                    Text(
                      '$_age años',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppPalette.softCoral,
                      ),
                    )
                  else
                    Text(
                      'Selecciona tu edad',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppPalette.softGray,
                      ),
                    ),
                  const SizedBox(height: 20),
                  Slider(
                    value: _age?.toDouble() ?? 25,
                    min: 13,
                    max: 100,
                    divisions: 87,
                    activeColor: AppPalette.softCoral,
                    inactiveColor: AppPalette.softGray.withOpacity(0.3),
                    onChanged: (value) {
                      setState(() => _age = value.round());
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('13', style: TextStyle(color: AppPalette.softGray)),
                      Text('100', style: TextStyle(color: AppPalette.softGray)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhysicalStep() {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.height_outlined, size: 80, color: AppPalette.softCoral),
            const SizedBox(height: 40),
            // Estatura
            _buildNumberInputCard(
              title: 'Estatura',
              unit: 'cm',
              value: _stature,
              min: 100,
              max: 250,
              icon: Icons.height,
              onChanged: (value) => setState(() => _stature = value),
            ),
            const SizedBox(height: 24),
            // Peso
            _buildNumberInputCard(
              title: 'Peso',
              unit: 'kg',
              value: _weight,
              min: 30,
              max: 200,
              icon: Icons.monitor_weight_outlined,
              onChanged: (value) => setState(() => _weight = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionStep() {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline, size: 80, color: AppPalette.softCoral),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppPalette.softCoral.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (value) =>
                    setState(() => _profession = value.isEmpty ? null : value),
                style: const TextStyle(
                  color: AppPalette.charcoalGray,
                ),
                cursorColor: AppPalette.softCoral,
                decoration: InputDecoration(
                  hintText: 'Ej: Diseñador, Estudiante, Médico...',
                  hintStyle: TextStyle(
                    color: AppPalette.softGray,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.work_outline,
                    color: AppPalette.softCoral,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppPalette.softGray.withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppPalette.softGray.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppPalette.softCoral,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkinToneStep() {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mostrar el tono seleccionado con un preview grande
            if (_testType != null) ...[
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: _skinToneColors[_testType],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppPalette.softCoral,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _skinToneColors[_testType]!.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _testType!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppPalette.charcoalGray,
                ),
              ),
            ] else ...[
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppPalette.softGray.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppPalette.softGray.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.touch_app_outlined,
                  color: AppPalette.softGray,
                  size: 40,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selecciona un tono',
                style: TextStyle(
                  fontSize: 16,
                  color: AppPalette.softGray,
                ),
              ),
            ],
            const SizedBox(height: 40),
            // Grid de colores
            Wrap(
              spacing: 16,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: _skinToneColors.entries.map((entry) {
                final tone = entry.key;
                final color = entry.value;
                final isSelected = _testType == tone;
                return GestureDetector(
                  onTap: () => setState(() => _testType = tone),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isSelected ? 70 : 60,
                        height: isSelected ? 70 : 60,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppPalette.softCoral
                                : Colors.white,
                            width: isSelected ? 4 : 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? AppPalette.softCoral.withOpacity(0.4)
                                  : Colors.black.withOpacity(0.15),
                              blurRadius: isSelected ? 15 : 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 28,
                              )
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tone,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? AppPalette.charcoalGray
                              : AppPalette.softGray,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaceTypeStep() {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.face_outlined, size: 80, color: AppPalette.softCoral),
            const SizedBox(height: 40),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: _faceTypes.map((type) {
                final isSelected = _faceType == type;
                return GestureDetector(
                  onTap: () => setState(() => _faceType = type),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppPalette.softCoral : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isSelected
                            ? AppPalette.softCoral
                            : AppPalette.softGray.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppPalette.softCoral.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : AppPalette.charcoalGray,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppPalette.softCoral : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppPalette.softCoral
                : AppPalette.softGray.withOpacity(0.3),
            width: isSelected ? 0 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppPalette.softCoral.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? Colors.white : AppPalette.softCoral,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppPalette.charcoalGray,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberInputCard({
    required String title,
    required String unit,
    required double? value,
    required double min,
    required double max,
    required IconData icon,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppPalette.softCoral.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppPalette.softCoral, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.charcoalGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (value != null)
            Text(
              '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)} $unit',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppPalette.softCoral,
              ),
            )
          else
            Text(
              'Selecciona tu $title',
              style: TextStyle(fontSize: 16, color: AppPalette.softGray),
            ),
          const SizedBox(height: 20),
          Slider(
            value: value ?? (min + max) / 2,
            min: min,
            max: max,
            divisions: ((max - min) * 2).toInt(),
            activeColor: AppPalette.softCoral,
            inactiveColor: AppPalette.softGray.withOpacity(0.3),
            onChanged: onChanged,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$min $unit',
                style: TextStyle(color: AppPalette.softGray, fontSize: 12),
              ),
              Text(
                '$max $unit',
                style: TextStyle(color: AppPalette.softGray, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    final isLastStep = _currentStep == 5;
    final canSkip = !isLastStep;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (canSkip)
            Expanded(
              child: TextButton(
                onPressed: _skipOnboarding,
                child: Text(
                  'Omitir',
                  style: TextStyle(
                    color: AppPalette.softGray,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (canSkip) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.softCoral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      isLastStep ? 'Finalizar' : 'Continuar',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleNext() {
    if (_currentStep < 5) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    setState(() => _isLoading = true);

    try {
      final attributes = UserAttribute(
        gender: _gender,
        age: _age,
        stature: _stature,
        weight: _weight,
        profession: _profession,
        testType: _testType,
        faceType: _faceType,
        userId: widget.userId,
      );

      await UserAttributeService.saveUserAttributes(attributes);

      if (mounted) {
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('¡Información guardada exitosamente!'),
            backgroundColor: AppPalette.success,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Navegar a la página principal
        context.go('/main');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _skipOnboarding() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Omitir configuración',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Para una mejor asesoría de moda, te recomendamos completar todos los campos. ¿Estás seguro de que deseas omitir?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Completar',
              style: TextStyle(color: AppPalette.charcoalGray),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Omitir',
              style: TextStyle(
                color: Colors.red.shade400,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      // Guardar lo que tenga hasta ahora (incluso vacío para marcar que pasó el onboarding)
      await _finishOnboarding();
    }
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return '¿Cuál es tu género?';
      case 1:
        return '¿Cuántos años tienes?';
      case 2:
        return 'Medidas físicas';
      case 3:
        return '¿A qué te dedicas?';
      case 4:
        return '¿Cuál es tu tono de piel?';
      case 5:
        return 'Forma de tu rostro';
      default:
        return '';
    }
  }

  String _getStepSubtitle(int step) {
    switch (step) {
      case 0:
        return 'Esto nos ayuda a personalizar tu experiencia';
      case 1:
        return 'Para recomendaciones adecuadas a tu edad';
      case 2:
        return 'Para sugerencias de tallas precisas';
      case 3:
        return 'Conocer tu profesión nos ayuda a entender tu estilo de vida';
      case 4:
        return 'Tu tono de piel nos ayuda a sugerir colores ideales';
      case 5:
        return 'La forma de tu rostro influye en las recomendaciones';
      default:
        return '';
    }
  }

  final List<String> _genders = ['Masculino', 'Femenino', 'Otro'];
  final List<String> _faceTypes = [
    'Ovalada',
    'Redonda',
    'Cuadrada',
    'Alargada',
    'Triangular',
    'Diamante',
  ];
  final Map<String, Color> _skinToneColors = {
    'Muy clara': const Color(0xFFFFE5D4),
    'Clara': const Color(0xFFFFD5B8),
    'Media': const Color(0xFFD4A574),
    'Morena': const Color(0xFFB07D4B),
    'Oscura': const Color(0xFF8B5A2B),
    'Muy oscura': const Color(0xFF5D3A1A),
  };
}
