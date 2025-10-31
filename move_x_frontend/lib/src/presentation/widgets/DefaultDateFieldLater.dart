import 'package:flutter/material.dart';

class DefaultDateFieldLater extends StatefulWidget {
  final String text;
  final IconData icon;
  final DateTime? selectedDate;
  final Function(DateTime)? onDateSelected;
  final VoidCallback? onTap;
  final String? error;

  const DefaultDateFieldLater({
    super.key,
    required this.text,
    required this.icon,
    this.selectedDate,
    this.onDateSelected,
    this.onTap,
    this.error,
  });

  @override
  _DefaultDateFieldLaterState createState() => _DefaultDateFieldLaterState();
}

class _DefaultDateFieldLaterState extends State<DefaultDateFieldLater> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate;
  }

  @override
  void didUpdateWidget(DefaultDateFieldLater oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != oldWidget.selectedDate) {
      _selectedDate = widget.selectedDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determinar si hay error
    final hasError = widget.error != null && widget.error!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            readOnly: true,
            controller: TextEditingController(
              text: _selectedDate != null
                  ? "${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}"
                  : '',
            ),
            decoration: InputDecoration(
              labelText: widget.text,
              labelStyle: TextStyle(
               color: hasError
                      ? const Color.fromARGB(255, 139, 0, 0)
                      : const Color.fromRGBO(0, 0, 0, 1),
              ),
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
              filled: true,
              fillColor: const Color.fromRGBO(214, 235, 238, 1),
              border: _buildBorder(
                hasError
                ? const Color.fromARGB(255, 139, 0, 0)
                : const Color.fromRGBO(214, 235, 238, 1)
              ),
              
              
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              errorText: widget.error,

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
            onTap: () async {
              final DateTime? pickedDate = await showDatePicker(
                context: context,
                // Fecha inicial: hoy (si no hay fecha seleccionada)
                initialDate: _selectedDate ?? DateTime.now(),
                // Fecha mínima: hoy (no permite fechas pasadas)
                firstDate: DateTime.now(),
                // Fecha máxima: 1 año en el futuro
                lastDate: DateTime.now().add(const Duration(days: 365)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color.fromARGB(255, 12, 38, 145),
                        onPrimary: Colors.white,
                        surface: Colors.white,
                        onSurface: Colors.black,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (pickedDate != null && pickedDate != _selectedDate) {
                setState(() {
                  _selectedDate = pickedDate;
                });
                widget.onDateSelected?.call(pickedDate);
              }
            },
          ),

          //  ─── Mensaje de error personalizado debajo del campo ───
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
                      widget.error!,
                      style: const TextStyle(
                        color: Color.fromARGB(255, 255, 152, 0),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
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

    OutlineInputBorder _buildBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

