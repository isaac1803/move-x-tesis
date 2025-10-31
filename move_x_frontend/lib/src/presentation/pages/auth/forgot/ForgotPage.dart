// ignore: file_names
import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/forgot/ForgotContent.dart';

class ForgotPage extends StatefulWidget {
  const ForgotPage({super.key});

  @override
  State<ForgotPage> createState() => _ForgotPageState();
}
class _ForgotPageState extends State<ForgotPage> {
  
   @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recuperar tu cuenta',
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
            Navigator.pop(context); // Volver al menú de login
          },
        ),   
      ),
      body: ForgotContent(),
    );
  }
}