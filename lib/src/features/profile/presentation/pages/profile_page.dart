import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../wardrobe/presentation/providers/wardrobe_provider.dart';
import '../../data/models/user_attribute_model.dart';
import '../providers/profile_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesion'),
        content: const Text('Estas seguro de que deseas cerrar sesion?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.error,
            ),
            child: const Text('Cerrar sesion'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      // Limpiar todos los providers antes de cerrar sesión
      context.read<ProfileProvider>().clear();
      context.read<WardrobeProvider>().clear();

      // Cerrar sesión (elimina tokens y datos locales)
      await context.read<ProfileProvider>().logout();

      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi Perfil'),
            actions: [
              if (provider.hasData)
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => provider.loadProfile(force: true),
                  tooltip: 'Actualizar',
                ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
                tooltip: 'Configuracion',
              ),
            ],
          ),
          body: _buildBody(provider, theme),
        );
      },
    );
  }

  Widget _buildBody(ProfileProvider provider, ThemeData theme) {
    if (provider.isLoading && !provider.hasData) {
      return Center(
        child: CircularProgressIndicator(
          color: theme.colorScheme.primary,
        ),
      );
    }

    if (!provider.hasData) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage ?? 'No se pudo cargar la informacion',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => provider.loadProfile(force: true),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadProfile(force: true),
      color: theme.colorScheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // Avatar del usuario
            _buildAvatar(provider.user!, theme),
            const SizedBox(height: 24),
            // Nombre del usuario
            Text(
              provider.user!.name ?? 'Sin nombre',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Email
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.email_outlined,
                  size: 18,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: 8),
                Text(
                  provider.user!.email,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Card con información
            _buildInfoCard(provider.user!, theme),
            // Card con atributos del usuario
            if (provider.userAttributes != null) ...[
              const SizedBox(height: 20),
              _buildAttributesCard(provider.userAttributes!, theme),
            ],
            const SizedBox(height: 32),
            // Botón de logout
            _buildLogoutButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(User user, ThemeData theme) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: AppPalette.accentGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Text(
          (user.name?.isNotEmpty == true ? user.name![0] : '?').toUpperCase(),
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(User user, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInfoRow(
              theme: theme,
              icon: Icons.check_circle_outline,
              label: 'Estado',
              value: user.isActive ? 'Activo' : 'Inactivo',
              valueColor: user.isActive ? AppPalette.success : AppPalette.softGray,
            ),
            const Divider(height: 32),
            _buildInfoRow(
              theme: theme,
              icon: Icons.calendar_today_outlined,
              label: 'Miembro desde',
              value: _formatDate(user.createdAt),
            ),
            const Divider(height: 32),
            _buildInfoRow(
              theme: theme,
              icon: Icons.tag_outlined,
              label: 'ID',
              value: user.id,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesCard(UserAttribute attributes, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mi Perfil de Moda',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (attributes.gender != null)
              _buildInfoRow(
                theme: theme,
                icon: Icons.person,
                label: 'Género',
                value: attributes.gender!,
              ),
            if (attributes.age != null) ...[
              if (attributes.gender != null) const Divider(height: 24),
              _buildInfoRow(
                theme: theme,
                icon: Icons.cake,
                label: 'Edad',
                value: '${attributes.age} años',
              ),
            ],
            if (attributes.stature != null || attributes.weight != null) ...[
              if (attributes.age != null || attributes.gender != null)
                const Divider(height: 24),
              if (attributes.stature != null)
                _buildInfoRow(
                  theme: theme,
                  icon: Icons.height,
                  label: 'Estatura',
                  value:
                      '${attributes.stature!.toStringAsFixed(attributes.stature == attributes.stature!.roundToDouble() ? 0 : 1)} cm',
                ),
              if (attributes.stature != null && attributes.weight != null)
                const SizedBox(height: 16),
              if (attributes.weight != null)
                _buildInfoRow(
                  theme: theme,
                  icon: Icons.monitor_weight_outlined,
                  label: 'Peso',
                  value:
                      '${attributes.weight!.toStringAsFixed(attributes.weight == attributes.weight!.roundToDouble() ? 0 : 1)} kg',
                ),
            ],
            if (attributes.profession != null) ...[
              if (attributes.stature != null ||
                  attributes.weight != null ||
                  attributes.age != null ||
                  attributes.gender != null)
                const Divider(height: 24),
              _buildInfoRow(
                theme: theme,
                icon: Icons.work_outline,
                label: 'Profesión',
                value: attributes.profession!,
              ),
            ],
            if (attributes.testType != null) ...[
              if (attributes.profession != null ||
                  attributes.stature != null ||
                  attributes.weight != null ||
                  attributes.age != null ||
                  attributes.gender != null)
                const Divider(height: 24),
              _buildSkinToneRow(
                theme: theme,
                label: 'Tono de Piel',
                value: attributes.testType!,
              ),
            ],
            if (attributes.faceType != null) ...[
              if (attributes.testType != null ||
                  attributes.profession != null ||
                  attributes.stature != null ||
                  attributes.weight != null ||
                  attributes.age != null ||
                  attributes.gender != null)
                const Divider(height: 24),
              _buildInfoRow(
                theme: theme,
                icon: Icons.face_outlined,
                label: 'Forma del Rostro',
                value: attributes.faceType!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(Icons.logout),
        label: const Text(
          'Cerrar sesion',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.error,
          side: BorderSide(
            color: AppPalette.error,
            width: 2,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  static const Map<String, Color> _skinToneColors = {
    'Muy clara': Color(0xFFFFE5D4),
    'Clara': Color(0xFFFFD5B8),
    'Media': Color(0xFFD4A574),
    'Morena': Color(0xFFB07D4B),
    'Oscura': Color(0xFF8B5A2B),
    'Muy oscura': Color(0xFF5D3A1A),
  };

  Widget _buildSkinToneRow({
    required ThemeData theme,
    required String label,
    required String value,
  }) {
    final color = _skinToneColors[value] ?? theme.colorScheme.outline;
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: theme.colorScheme.primary,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required ThemeData theme,
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
