import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';

class MyTripCard extends StatelessWidget {
  final String? company;
  final String? companyRating;
  final int? companyReviews;
  final String origin;
  final String destination;
  final String weight;
  final String volume;
  final String vehicle;
  final String bodyType;
  final String price;
  final String? status;
  final String? imageUrl;
  final VoidCallback onViewDetails;
  final VoidCallback? onCancel;

  const MyTripCard({
    super.key,
    this.company,
    this.companyRating,
    this.companyReviews,
    required this.origin,
    required this.destination,
    required this.weight,
    required this.volume,
    required this.vehicle,
    required this.bodyType,
    required this.price,
    this.status,
    this.imageUrl,
    required this.onViewDetails,
    this.onCancel,
  });

  Color _getStatusColor() {
    switch (status?.toLowerCase()) {
      case 'publicada':
      case 'disponible':
        return Colors.blue.shade600;
      case 'en_proceso':
        return Colors.orange.shade600;
      case 'asignada':
      case 'asignado':
        return Colors.purple.shade600;
      case 'en_transito':
      case 'en_progreso':
        return Colors.amber.shade700;
      case 'entregada':
      case 'completado':
        return Colors.green.shade600;
      case 'cancelada':
      case 'cancelado':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getStatusIcon() {
    switch (status?.toLowerCase()) {
      case 'publicada':
      case 'disponible':
        return Icons.schedule;
      case 'en_proceso':
      case 'solicitado':
        return Icons.hourglass_empty;
      case 'asignada':
      case 'asignado':
        return Icons.assignment_turned_in;
      case 'en_transito':
      case 'en_progreso':
        return Icons.local_shipping;
      case 'entregada':
      case 'completado':
        return Icons.check_circle;
      case 'cancelada':
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusText() {
    switch (status?.toLowerCase()) {
      case 'publicada':
        return 'Publicada';
      case 'disponible':
        return 'Disponible';
      case 'en_proceso':
        return 'En Proceso';
      case 'solicitado':
        return 'Solicitado';
      case 'asignada':
        return 'Asignada';
      case 'asignado':
        return 'Asignado';
      case 'en_transito':
        return 'En Tránsito';
      case 'en_progreso':
        return 'En Progreso';
      case 'entregada':
        return 'Entregada';
      case 'completado':
        return 'Completado';
      case 'cancelada':
        return 'Cancelada';
      case 'cancelado':
        return 'Cancelado';
      default:
        return status ?? 'Desconocido';
    }
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Optional company info section
          if (company != null && companyRating != null && companyReviews != null) ...[
            Row(
              children: [
                //! Company Avatar (optional)
                if (imageUrl != null && imageUrl!.isNotEmpty)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(imageUrl!),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {},
                      ),
                    ),
                  )
                else
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF1976D2),
                    ),
                    child: const Icon(
                      Icons.business,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                const SizedBox(width: 12),

                //! Company info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        company!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber.shade400),
                          const SizedBox(width: 4),
                          Text(
                            companyRating!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '($companyReviews)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                //! Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(_getStatusIcon(), size: 14, color: _getStatusColor()),
                      const SizedBox(width: 4),
                      Text(
                        _getStatusText(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getStatusColor(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '$origin → $destination',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                // Status badge (if company info is not shown)
                if (company == null || companyRating == null || companyReviews == null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(_getStatusIcon(), size: 14, color: _getStatusColor()),
                      const SizedBox(width: 4),
                      Text(
                        _getStatusText(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getStatusColor(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

          //! Trip details grid
          Row(
            children: [
              Expanded(
                child: _buildDetailItem('Peso', weight),
              ),
              Expanded(
                child: _buildDetailItem('Volumen', volume),
              ),
              Expanded(
                child: _buildDetailItem('Vehículo', vehicle),
              ),
            ],
          ),


          Row(
            children: [
              Expanded(
                child: _buildDetailItem('Carrocería', bodyType),
              ),
              const Expanded(child: SizedBox()), // Empty space
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Valor del Viaje',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Action button
          DefaultButton(
            text: 'Ver Detalles',
            colorText: Colors.white,
            onPressed: onViewDetails,
          ),
          
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

}
