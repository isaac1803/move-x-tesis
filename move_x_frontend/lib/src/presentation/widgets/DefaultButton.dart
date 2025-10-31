import 'package:flutter/material.dart';

class DefaultButton extends StatelessWidget {

  // final Function() onPressed;
  final Function()? onPressed;

  final String text;
  final Color colorText;
  final IconData? icon;


  DefaultButton({super.key,
    required this.onPressed,

    required this.text,
    required this.colorText,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(19, 66, 94, 1).withOpacity(0.6), // Color de la sombra
              spreadRadius: 3, // Extensión de la sombra
              blurRadius: 10, // Difuminado de la sombra
              offset: Offset(0, 3), // Desplazamiento de la sombra
            ),
          ],
        ),
        height: 50,
        width: MediaQuery.of(context).size.width, // Ancho igual al ancho de la pantalla
        child: ElevatedButton(
          onPressed: onPressed != null ? () {
             onPressed!();     //! Función que se ejecuta al presionar el botón
          } : null,
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.all<Color>(Color.fromRGBO(13, 62, 91, 1)), // Color de la sombra
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0), // Radio de borde
              ),
            ),
            backgroundColor: MaterialStateProperty.all<Color>(Color.fromARGB(255, 13, 70, 100)),
            foregroundColor: MaterialStateProperty.all<Color>(Colors.white)
          ),
          child: icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: colorText, size: 20),
                  SizedBox(width: 8),
                  Text(
                    text,
                    style: TextStyle(
                      color: colorText,
                      fontSize: 16.0,
                    ),
                  ),
                ],
              )
            : Text(
                text,
                style: TextStyle(
                  color: colorText,
                  fontSize: 16.0,
                ),
              ),
        ),
      ),
    );
  }
}