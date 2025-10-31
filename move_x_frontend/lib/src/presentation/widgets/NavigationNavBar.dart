import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';

class NavigationNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const NavigationNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFf0f2f4), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            context: context,
            icon: Icons.person,
            label: 'Cuenta',
            index: 0,
            isSelected: selectedIndex == 0,
            onTap: () async {
              if (selectedIndex != 0) {

                onItemTapped(0);
                
                // Detect user role and navigate accordingly
                try {
                  final authService = AuthStorageService();
                  final userData = await authService.getUserData();
                  final userRole = userData?['role'];

                  if (userRole == 'empresa') {
                    Navigator.pushNamed(context, 'profile_company');
                  } else {
                    Navigator.pushNamed(context, 'profile');
                  }
                } catch (e) {
                  Navigator.pushNamed(context, 'profile');
                }
              }
            },
          ),
          _buildNavItem(
            context: context,
            icon: Icons.home,
            label: 'Inicio',
            index: 1,
            isSelected: selectedIndex == 1,
            onTap: () {
              if (selectedIndex != 1) {
                onItemTapped(1);
                Navigator.pushReplacementNamed(context, 'home');
              }
            },
          ),
          _buildNavItem(
            context: context,
            icon: Icons.help,
            label: 'Ayuda',
            index: 2,
            isSelected: selectedIndex == 2,
            onTap: () {
              if (selectedIndex != 2) {
                onItemTapped(2);
                Navigator.pushReplacementNamed(context, 'help');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF111418) : const Color(0xFF617589),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF111418) : const Color(0xFF617589),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}