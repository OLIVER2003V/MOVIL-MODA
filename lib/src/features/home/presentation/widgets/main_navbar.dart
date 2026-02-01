import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:mobile/src/features/chat/presentation/pages/chat_page.dart';
import 'package:mobile/src/features/community/presentation/pages/community_page.dart';
import 'package:mobile/src/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/src/features/wardrobe/presentation/pages/wardrobe_page.dart';

class MainNavbar extends StatefulWidget {
  const MainNavbar({super.key});

  @override
  State<MainNavbar> createState() => _MainNavbarState();
}

class _MainNavbarState extends State<MainNavbar> {
  int _selectedIndex = 0;

  // Orden coherente:
  // 1. Outfit IA - Funcionalidad principal (crear outfits con IA)
  // 2. Armario - Gestión de prendas
  // 3. Comunidad - Social/compartir
  // 4. Perfil - Configuración personal (siempre al final)
  final List<Widget> _pages = const [
    ChatPage(),
    WardrobePage(),
    CommunityPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: GNav(
              gap: 8,
              activeColor: Colors.white,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              iconSize: 24,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              duration: const Duration(milliseconds: 400),
              tabBackgroundColor: theme.colorScheme.primary,
              tabs: const [
                GButton(icon: Icons.auto_awesome, text: 'Outfit IA'),
                GButton(icon: Icons.checkroom, text: 'Armario'),
                GButton(icon: Icons.groups, text: 'Comunidad'),
                GButton(icon: Icons.person, text: 'Perfil'),
              ],
              selectedIndex: _selectedIndex,
              onTabChange: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
          ),
        ),
      ),
    );
  }
}
