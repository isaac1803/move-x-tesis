import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DimensionsField extends StatefulWidget {
  final TextEditingController widthController;
  final TextEditingController heightController;
  final TextEditingController lengthController;
  final String? widthError;
  final String? heightError;
  final String? lengthError;
  final Function(String) onWidthChanged;
  final Function(String) onHeightChanged;
  final Function(String) onLengthChanged;
  final VoidCallback? onWidthTap;
  final VoidCallback? onHeightTap;
  final VoidCallback? onLengthTap;
  final String? volumeText;

  const DimensionsField({
    Key? key,
    required this.widthController,
    required this.heightController,
    required this.lengthController,
    this.widthError,
    this.heightError,
    this.lengthError,
    required this.onWidthChanged,
    required this.onHeightChanged,
    required this.onLengthChanged,
    this.onWidthTap,
    this.onHeightTap,
    this.onLengthTap,
    this.volumeText,
  }) : super(key: key);

  @override
  _DimensionsFieldState createState() => _DimensionsFieldState();
}
class _DimensionsFieldState extends State<DimensionsField> {
  late TextEditingController widthController;
  late TextEditingController heightController;
  late TextEditingController lengthController;

  @override
  void initState() {
    super.initState();
    widthController = widget.widthController;
    heightController = widget.heightController;
    lengthController = widget.lengthController;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título de la sección
          Row(
            children: const [
              Icon(
                Icons.view_in_ar,
                color: Color.fromARGB(255, 255, 255, 255),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Dimensiones (metros)',
                style: TextStyle(
                  color: Color.fromARGB(255, 255, 255, 255),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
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

          // Tres campos en fila
          Row(
            children: [
              // Ancho
              Expanded(
                child: _buildDimensionField(
                  label: 'Ancho',
                  controller: widthController,
                  error: widget.widthError,
                  onChanged: widget.onWidthChanged,
                  onTap: widget.onWidthTap,
                ),
              ),
              const SizedBox(width: 8),

              // Alto
              Expanded(
                child: _buildDimensionField(
                  label: 'Alto',
                  controller: heightController,
                  error: widget.heightError,
                  onChanged: widget.onHeightChanged,
                  onTap: widget.onHeightTap,
                ),
              ),
              const SizedBox(width: 8),

              // Largo
              Expanded(
                child: _buildDimensionField(
                  label: 'Largo',
                  controller: lengthController,
                  error: widget.lengthError,
                  onChanged: widget.onLengthChanged,
                  onTap: widget.onLengthTap,
                ),
              ),
            ],
          ),

          // Mostrar errores individuales debajo de cada campo si existen
          if (widget.widthError != null || widget.heightError != null || widget.lengthError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
              ),
            ),

          // Volumen calculado
          if (widget.volumeText != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 59, 130, 246).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Color.fromARGB(255, 59, 130, 246).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calculate,
                    color: Color.fromARGB(255, 59, 221, 246),
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    widget.volumeText!,
                    style: TextStyle(
                      color: Color.fromARGB(255, 59, 221, 246),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDimensionField({
    required String label,
    required TextEditingController controller,
    String? error,
    required Function(String) onChanged,
    VoidCallback? onTap,
  }) {
    final hasError = error != null && error.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Campo de entrada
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
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
            ],
            onChanged: onChanged,
            onTap: onTap,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(
                color: hasError
                    ? const Color.fromARGB(255, 139, 0, 0)
                    : const Color.fromRGBO(0, 0, 0, 1),
                fontSize: 13,
              ),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              errorStyle: const TextStyle(
                fontSize: 0,
                height: 0,
              ),
            ),
          ),
        ),

        // Mensaje de error personalizado FUERA del campo
        if (hasError)
          Container(
            margin: const EdgeInsets.only(top: 8, left: 4, right: 4),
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
                    error,
                    style: const TextStyle(
                      color: Color.fromARGB(255, 255, 152, 0),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
