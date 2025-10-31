import 'package:flutter/material.dart';

class FilterModal extends StatefulWidget {
  const FilterModal({super.key});

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  String selectedDestination = 'Todos';
  DateTime? selectedDate;
  String selectedCargoType = 'Todos';
  bool truckAvailable = false;
  RangeValues priceRange = RangeValues(500, 5000);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Filtrar Viajes'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Destination
            DropdownButtonFormField<String>(
              value: selectedDestination,
              decoration: InputDecoration(labelText: 'Destino'),
              items: ['Todos', 'Bogotá', 'Medellín', 'Cali', 'Barranquilla']
                  .map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDestination = value!;
                });
              },
            ),
            SizedBox(height: 16),
            // Date
            TextFormField(
              decoration: InputDecoration(labelText: 'Fecha'),
              readOnly: true,
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2025, 12, 31),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
              controller: TextEditingController(
                text: selectedDate != null
                    ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                    : '',
              ),
            ),
            SizedBox(height: 16),
            // Cargo Type
            DropdownButtonFormField<String>(
              value: selectedCargoType,
              decoration: InputDecoration(labelText: 'Tipo de Carga'),
              items: ['Todos', 'Contenedores', 'Líquidos', 'Perecederos']
                  .map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCargoType = value!;
                });
              },
            ),
            SizedBox(height: 16),
            // Truck Availability
            CheckboxListTile(
              title: Text('Disponibilidad de Camiones'),
              value: truckAvailable,
              onChanged: (value) {
                setState(() {
                  truckAvailable = value!;
                });
              },
            ),
            SizedBox(height: 16),
            // Price Range
            Text('Rango de Precio: \$${priceRange.start.round()} - \$${priceRange.end.round()}'),
            RangeSlider(
              values: priceRange,
              min: 500,
              max: 5000,
              divisions: 45,
              labels: RangeLabels(
                '\$${priceRange.start.round()}',
                '\$${priceRange.end.round()}',
              ),
              onChanged: (values) {
                setState(() {
                  priceRange = values;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            // TODO: Apply filters
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1976D2),
          ),
          child: Text('Aplicar'),
        ),
      ],
    );
  }
}