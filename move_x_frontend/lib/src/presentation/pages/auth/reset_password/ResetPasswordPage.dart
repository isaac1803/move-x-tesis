import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/reset_password/ResetPasswordContent.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
            'Restablecer Contraseña',
            style: TextStyle(
              color: Colors.white, // Color del texto
              fontWeight: FontWeight.bold, // Aplica el formato en negrita
            ),
          ),
          backgroundColor: Color.fromARGB(255, 07, 44, 66),
          centerTitle: true, // Centra el título en el app bar
          //? Botón de volver.
          leading: IconButton(
            color: Colors.white,
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context); // Volver al menú anterior
            },
          ),
        ),
      body: ResetPasswordContent(),
    );
  }
}