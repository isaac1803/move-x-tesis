import 'package:flutter/material.dart';

class DefaultDropdownField<T> extends StatelessWidget {
  final String text; // Hint text (ej. "Tipo de sociedad")
  final IconData icon; // Ícono a la izquierda
  final T? value; // Valor seleccionado actual
  final List<DropdownMenuItem<T>> items; // Lista de items
  final ValueChanged<T?>? onChanged; // Callback al cambiar
  final VoidCallback? onTap; // Callback al hacer tap (para limpiar error)
  final String? error; // Mensaje de error

  const DefaultDropdownField({
    super.key,
    required this.text,
    required this.icon,
    this.value,
    required this.items,
    this.onChanged,
    this.onTap,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color.fromRGBO(214, 235, 238, 1),
              borderRadius: BorderRadius.circular(10),
              border: hasError
                  ? Border.all(
                      color: const Color.fromARGB(255, 139, 0, 0),
                      width: 1.5,
                    )
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
              child: Row(
                children: [
                  // ✅ Ícono con separador
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          color: hasError
                              ? const Color.fromARGB(255, 139, 0, 0)
                              : const Color(0xFF072C42),
                          size: 22,
                        ),
                        Container(
                          height: 25,
                          width: 1,
                          margin: const EdgeInsets.only(left: 12),
                          color: hasError
                              ? const Color.fromARGB(255, 139, 0, 0)
                              : Colors.black54,
                        ),
                      ],
                    ),
                  ),

                  // ✅ Dropdown
                  Expanded(
                    child: DropdownButtonFormField<T>(
                      value: value,
                      decoration: InputDecoration(
                        hintText: text,
                        hintStyle: TextStyle(
                          color: hasError
                              ? const Color.fromARGB(255, 139, 0, 0)
                              : const Color(0xFF072C42),
                          fontSize: 16,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 18),
                        errorStyle: const TextStyle(fontSize: 0, height: 0),
                      ),
                      dropdownColor: const Color.fromRGBO(214, 235, 238, 1),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: hasError
                            ? const Color.fromARGB(255, 139, 0, 0)
                            : const Color(0xFF617589),
                      ),
                      isExpanded: true,
                      style: const TextStyle(
                        color: Color(0xFF072C42),
                        fontSize: 16,
                      ),
                      items: items,
                      onChanged: onChanged,
                      onTap: onTap, // ✅ Limpiar error al hacer tap
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ✅ Mensaje de error personalizado
          if (hasError && error != '')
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
    );
  }
}