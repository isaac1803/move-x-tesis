import 'package:flutter/material.dart';

class SupportButton extends StatelessWidget {
  final String? customText;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? padding;

  const SupportButton({
    super.key,
    this.customText,
    this.onPressed,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.all(16),
      child: ElevatedButton.icon(
        onPressed: onPressed ?? _defaultSupportAction(context),
        icon: Icon(Icons.support_agent),
        label: Text(customText ?? 'Contactar Soporte'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Color.fromARGB(255, 07, 44, 66),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  VoidCallback _defaultSupportAction(BuildContext context) {
    return () {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Función de contacto próximamente'),
            ],
          ),
          backgroundColor: Color.fromARGB(255, 07, 44, 66),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          duration: Duration(seconds: 3),
        ),
      );
    };
  }
}