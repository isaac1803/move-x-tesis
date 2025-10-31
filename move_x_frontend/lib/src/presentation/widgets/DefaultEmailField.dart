import 'package:flutter/material.dart';

class DefaultEmailField extends StatelessWidget {
  // ─────────────────────────────────────────────
  // Atributos personalizables del widget
  // ─────────────────────────────────────────────
  final String text; // Etiqueta del campo (por ejemplo: "Correo electrónico")
  final IconData icon; // Ícono que aparecerá al inicio del campo
  final TextEditingController? controller; // Controlador para manejar el texto
  final String? Function(String?)? validator; // Función opcional para validar (BLoC)
  final Function(String) onChanged; // Función que se ejecuta cuando cambia el texto
  final VoidCallback? onTap; // Función que se ejecuta al hacer tap en el campo
  final String? error; // Mensaje de error desde el BLoC
  
  

  const DefaultEmailField({
    super.key,
    required this.text,
    required this.icon,
    this.controller,
    this.validator,
    required this.onChanged,
    this.onTap,
    this.error,   
  });

  @override
  Widget build(BuildContext context) {
    // Determinar si hay error
    final hasError = error != null && error!.isNotEmpty;

    return Padding(
      // ─── Espaciado externo del campo ───
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Container(
        // ─── Sombra externa para resaltar el campo (opcional) ───
        // decoration: BoxDecoration(
        //   boxShadow: hasError
        //       ? [
        //           BoxShadow(
        //             color: Colors.red.withOpacity(0.3),
        //             spreadRadius: 1,
        //             blurRadius: 8,
        //             offset: const Offset(0, 2),
        //           ),
        //         ]
        //       : [],
        // ),

        // ─── Campo de texto principal ───
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: controller,
              validator: validator,
              onChanged: onChanged,
              onTap: onTap,
              keyboardType: TextInputType.emailAddress, // Tipo de teclado: correo electrónico

              decoration: InputDecoration(
                labelText: text, // Texto de etiqueta ("Correo electrónico", etc.)
                labelStyle: TextStyle(
                  color: hasError
                      ? const Color.fromARGB(255, 139, 0, 0)
                      : const Color.fromRGBO(0, 0, 0, 1),
                ),

                // ─── Colores de fondo ───
                fillColor: const Color.fromRGBO(214, 235, 238, 1),
                filled: true,

                // ─── Espaciado interno ───
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 16),

                // ─── Ícono a la izquierda con separador ───
                prefixIcon: Container(
                  // Margen interior del contenedor del ícono
                  padding: const EdgeInsets.only(left: 12, right: 10, top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: hasError
                            ? const Color.fromARGB(255, 139, 0, 0)
                            : const Color(0xFF072C42),
                      ), // Ícono en color azul oscuro o rojo
                      const SizedBox(width: 10), // Espacio entre ícono y línea divisoria
                      Container(
                        height: 25,
                        width: 1,
                        color: hasError
                            ? const Color.fromARGB(255, 139, 0, 0)
                            : Colors.black, // Línea divisoria negra o roja
                      ),
                    ],
                  ),
                ),

                // ─── Bordes del campo ───
                enabledBorder: _buildBorder(
                  hasError
                      ? const Color.fromARGB(255, 139, 0, 0)
                      : const Color.fromRGBO(214, 235, 238, 1),
                  width: hasError ? 1.5 : 1,
                ),
                focusedBorder: _buildBorder(
                  hasError
                      ? const Color.fromARGB(255, 139, 0, 0)
                      : const Color.fromRGBO(94, 19, 19, 0.498),
                  width: hasError ? 1.5 : 1,
                ),
                errorBorder: _buildBorder(
                  const Color.fromARGB(255, 139, 0, 0),
                  width: 1.5,
                ),
                focusedErrorBorder: _buildBorder(
                  const Color.fromARGB(255, 139, 0, 0),
                  width: 1.5,
                ),

                // ─── Estilo de los mensajes de error (ocultos, se mostrarán abajo) ───
                errorStyle: const TextStyle(
                  fontSize: 0, // Ocultar el error predeterminado
                  height: 0,
                ),
              ),
            ),

            // ─── Mensaje de error personalizado debajo del campo ───
            if (hasError)
            Container(
                margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_rounded,
                      color: Color.fromARGB(255, 255, 152, 0),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 255, 152, 0),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Método auxiliar para crear bordes redondeados
  // ─────────────────────────────────────────────
  OutlineInputBorder _buildBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}