// ignore: file_names
import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultEmailField.dart';

class ForgotContent extends StatelessWidget {
  const ForgotContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      body: Stack(
        children: [
           Container(  
            height: MediaQuery.of(context).size.height, // Altura de la pantalla máxima.
            width: MediaQuery.of(context).size.width, // Ancho de la pantalla máxima.
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: const [
                  // Color.fromARGB(255, 93, 12, 12),
                  Color.fromARGB(255, 12, 62, 93),
                  // Color.fromARGB(255, 128, 50, 50)
                  Color.fromARGB(255, 11, 85, 131)
                ]
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // Alineación horizontal a la izquierda.
              mainAxisAlignment: MainAxisAlignment.center, // Alineación vertical al centro.
            ),
          ), 
          
          
          Container(
            margin: EdgeInsets.all(10),
            // margin: EdgeInsets.only(left: 60, right: 10, top: 20, bottom: 10),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color.fromARGB(255, 0, 0, 0).withOpacity(0.5), // Color de la sombra
                  spreadRadius: 10, // Extensión de la sombra
                  blurRadius: 10, // Difuminado de la sombra
                  offset: Offset(6, 3), // Desplazamiento de la sombra
                ),
              ],
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [
                Color.fromARGB(255, 07, 44, 66),
                Color.fromARGB(255, 11, 85, 131)
                ]
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.end,
                children: [        
                    Text(
                      '¿Olvidaste tu contraseña?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                
                    SizedBox(height: 20.0),            
                    Text(
                      'Ingresa tu correo electrónico, te enviaremos un enlace para recuperar tu cuenta.',
                      // textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.0,
                      ),
                    ),
                  
                //! Correo Electrónico
                  SizedBox(height: 8.0),            
                  DefaultEmailField(
                    text: 'Correo electrónico', 
                    icon: Icons.email_outlined,
                    onChanged: (text) {
                      // email = text;
                    },
                  ),
                
                //! Botón enviar
                  DefaultButton(
                    text: 'Enviar', 
                    colorText: Colors.white,
                    onPressed: () {
                      Navigator.pushNamed(context, 'reset-password');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}