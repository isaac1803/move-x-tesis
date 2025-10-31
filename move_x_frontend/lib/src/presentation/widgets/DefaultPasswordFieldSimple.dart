import 'package:flutter/material.dart';

class DefaultPasswordFieldSimple extends StatefulWidget {
  final String text;
  final IconData icon;
  final TextEditingController? controller;
  final Function(String) onChanged;
  final String? error;
  

  const DefaultPasswordFieldSimple({
    super.key,
    required this.text,
    required this.onChanged,
    required this.icon,
    this.error,
    this.controller,
  });

  @override
  State<DefaultPasswordFieldSimple> createState() => _DefaultPasswordFieldSimpleState();
}

class _DefaultPasswordFieldSimpleState extends State<DefaultPasswordFieldSimple> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    // Determinar si hay error
    final hasError = widget.error != null && widget.error!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: widget.text,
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
                        widget.icon,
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

                // ─── Botón para mostrar/ocultar contraseña ───
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _showPassword = !_showPassword;
                    });
                  },
                  icon: Icon(
                    _showPassword ? Icons.visibility_off : Icons.visibility,
                    color: hasError
                        ? const Color.fromARGB(255, 139, 0, 0)
                        : const Color(0xFF072C42),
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

            // ─── Mensaje de error personalizado debajo del campo ───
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
            //             widget.error!,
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