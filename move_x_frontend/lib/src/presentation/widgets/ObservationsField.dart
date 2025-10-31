import 'package:flutter/material.dart';

class ObservationsField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final VoidCallback? onTap;

  const ObservationsField({
    Key? key,
    required this.controller,
    required this.onChanged,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título con badge de opcional
          Row(
            children: [
              const Icon(
                Icons.note_alt,
                color: Color.fromARGB(255, 255, 255, 255),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Observaciones Adicionales',
                style: TextStyle(
                  color: Color.fromARGB(255, 255, 255, 255),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF072C42).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF072C42).withOpacity(0.3),
                  ),
                ),
                child: const Text(
                  'Opcional',
                  style: TextStyle(
                    color: Color(0xFF072C42),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 50,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 59, 130, 246), Colors.transparent],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Campo de texto multilinea
          TextFormField(
            controller: controller,
            maxLines: 4,
            onChanged: onChanged,
            onTap: onTap,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              labelText: 'Ej: Carga frágil, requiere refrigeración, etc.',
              labelStyle: const TextStyle(
                color: Color.fromRGBO(0, 0, 0, 0.6),
              ),
              fillColor: const Color.fromRGBO(214, 235, 238, 1),
              filled: true,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 18, horizontal: 16),

              // Ícono a la izquierda con separador
              prefixIcon: Container(
                padding: const EdgeInsets.only(left: 12, right: 10, top: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.comment,
                      color: Color(0xFF072C42),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 25,
                      width: 1,
                      color: Colors.black,
                    ),
                  ],
                ),
              ),

              // Bordes
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(214, 235, 238, 1),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.0),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(94, 19, 19, 0.498),
                  width: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
