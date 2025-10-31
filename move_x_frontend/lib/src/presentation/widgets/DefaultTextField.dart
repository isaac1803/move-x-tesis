import 'package:flutter/material.dart';

class DefaultTextField extends StatelessWidget {
  final String text;
  final IconData icon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool obscureText;
  final Function(String)? onChanged;
  final VoidCallback? onTap;   //Con esto se puede agregar una función al hacer tap en el TextField como limpiar el color de error
  final String? error;

  const DefaultTextField({
    super.key,
    required this.text,
    required this.icon,
    this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.obscureText = false,
    this.onChanged,
    this.onTap,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    
    final hasError = error != null && error!.isNotEmpty;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              obscureText: obscureText,
              onChanged: onChanged,
              onTap: onTap,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
              decoration: InputDecoration(
                labelText: text,
                labelStyle: TextStyle(
                  color: hasError
                      ? const Color.fromARGB(255, 139, 0, 0)
                      : const Color.fromRGBO(0, 0, 0, 1),
                ),
                fillColor: const Color.fromRGBO(214, 235, 238, 1),
                filled: true,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 16),

                // ─── Ícono a la izquierda con separador ───
                prefixIcon: Container(
                  padding: const EdgeInsets.only(left: 12, right: 10, top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: hasError
                            ? const Color.fromARGB(255, 139, 0, 0)
                            : const Color(0xFF072C42),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        height: 25,
                        width: 1,
                        color: hasError
                            ? const Color.fromARGB(255, 139, 0, 0)
                            : Colors.black,
                      ),
                    ],
                  ),
                ),

                // ─── Bordes ───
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

                // ─── Ocultar el error predeterminado ───
                errorStyle: const TextStyle(
                  fontSize: 0,
                  height: 0,
                ),
              ),
            ),

            //! ─── Mensaje de error personalizado ───
            // if (hasError)
            //   Container(
            //     margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
            //     padding: const EdgeInsets.all(10),
            //     decoration: BoxDecoration(
            //       color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.15),
            //       borderRadius: BorderRadius.circular(8),
            //       border: Border.all(
            //         color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.5),
            //       ),
            //     ),
            //     child: Row(
            //       children: [
            //         const Icon(
            //           Icons.warning_rounded,
            //           color: Color.fromARGB(255, 255, 152, 0),
            //           size: 16,
            //         ),
            //         const SizedBox(width: 8),
            //         Expanded(
            //           child: Text(
            //             error!,
            //             style: const TextStyle(
            //               color: Color.fromARGB(255, 255, 152, 0),
            //               fontSize: 12,
            //               fontWeight: FontWeight.w600,
            //             ),
            //           ),
            //         ),
            //       ],
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _buildBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}