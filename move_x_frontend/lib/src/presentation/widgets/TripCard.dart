import 'package:flutter/material.dart';

class TripCard extends StatelessWidget {
  final String company;
  final String weight;
  final String volume;
  final String vehicle;
  final String bodyType;
  final String price;
  final String imageUrl;
  final VoidCallback onViewDetails;

  const TripCard({
    super.key,
    required this.company,
    required this.weight,
    required this.volume,
    required this.vehicle,
    required this.bodyType,
    required this.price,
    required this.imageUrl,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: (imageUrl.isNotEmpty)
                ? ClipOval(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: 70,
                      height: 70,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.business, size: 48, color: Color(0xFF617589)),
                    ),
                  )
                : const Center(
                    child: Icon(Icons.business, size: 48, color: Color(0xFF617589)),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company,
                  style: const TextStyle(
                    color: Color(0xFF111418),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Peso: $weight',
                  style: const TextStyle(
                    color: Color(0xFF617589),
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Volumen: $volume',
                  style: const TextStyle(
                    color: Color(0xFF617589),
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Vehículo: $vehicle',
                  style: const TextStyle(
                    color: Color(0xFF617589),
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Carrocería: $bodyType',
                  style: const TextStyle(
                    color: Color(0xFF617589),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFf0f2f4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  price,
                  style: const TextStyle(
                    color: Color(0xFF111418),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: onViewDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFf0f2f4),
                  foregroundColor: const Color(0xFF111418),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: const Text('Ver detalles'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
