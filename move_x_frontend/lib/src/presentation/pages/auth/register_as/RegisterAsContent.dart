import 'package:flutter/material.dart';

class RegisterAsContent extends StatefulWidget {
  const RegisterAsContent({super.key});

  @override
  State<RegisterAsContent> createState() => _RegisterAsContentState();
}

class _RegisterAsContentState extends State<RegisterAsContent> {
  String? _selectedOption;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF8FAFF),
              Color(0xFFE9F2FA),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const SizedBox(height: 60),
            Text(
              '¡Bienvenido!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF072C42),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Elija la opción que más se adecúe a usted',
              style: TextStyle(
                color: Color(0xFF617589),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Registrarse como',
              style: TextStyle(
                color: Color(0xFF111418),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Opciones
            _buildOptionCard(
              title: 'Conductor',
              value: 'conductor',
              icon: Icons.local_shipping_outlined,
              color: Colors.blueAccent,
            ),
            const SizedBox(height: 16),
            _buildOptionCard(
              title: 'Empresa',
              value: 'empresa',
              icon: Icons.business_outlined,
              color: Colors.green,
            ),

            const Spacer(),

            // Botón siguiente
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _selectedOption != null ? _onNextPressed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedOption != null
                      ? const Color(0xFF072C42)
                      : const Color(0xFFDBE0E6),
                  elevation: _selectedOption != null ? 4 : 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Siguiente',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedOption == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.9) : const Color(0xFFDBE0E6),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color.withOpacity(0.15)
                  : Colors.black.withOpacity(0.04),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.1)
                    : const Color(0xFFF0F2F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? color : const Color(0xFF617589),
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFF111418)
                      : const Color(0xFF617589),
                  fontSize: 18,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: isSelected ? 1.0 : 0.0,
              child: Icon(
                Icons.check_circle,
                color: color,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onNextPressed() {
    if (_selectedOption == 'conductor') {
      Navigator.pushNamed(context, 'register-driver');
    } else if (_selectedOption == 'empresa') {
      Navigator.pushNamed(context, 'register-company');
    }
  }
}
