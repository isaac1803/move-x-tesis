import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/pages/home/news/NewsDetailPage.dart';

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Noticias del Transporte',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color.fromARGB(255, 07, 44, 66),
        leading: IconButton(
          color: Colors.white,
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0xFFF8FAFF),
              Color(0xFFE8F4FD),
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            _buildNewsCard(
              context,
              'Nuevas Regulaciones de Transporte 2025',
              'El Ministerio de Transporte anuncia cambios importantes en las regulaciones para el transporte de carga...',
              'Hace 2 horas',
              Icons.gavel,
              Colors.red.shade600,
              '''El Ministerio de Transporte ha anunciado una serie de cambios significativos en las regulaciones del transporte de carga para el año 2025. Estas nuevas medidas buscan mejorar la seguridad vial, reducir la contaminación ambiental y modernizar el sector logístico del país.

Entre las principales modificaciones se encuentran:

• Requisitos más estrictos para la certificación de vehículos de carga pesada
• Implementación obligatoria de sistemas de rastreo GPS en todos los camiones
• Nuevos límites de emisiones para vehículos diésel
• Programas de capacitación continua para conductores profesionales
• Incentivos tributarios para empresas que adopten tecnologías limpias

Las empresas transportadoras tendrán un plazo de 6 meses para adaptarse a las nuevas normativas. El incumplimiento podría resultar en sanciones económicas y suspensión temporal de licencias de operación.

El ministro destacó que estas medidas posicionarán a Colombia como líder regional en transporte de carga sostenible y seguro.''',
              isFirst: true,
            ),
            _buildNewsCard(
              context,
              'Inauguración de Nueva Autopista Norte',
              'Se inauguró el tramo que conecta Bogotá con la Costa Atlántica, reduciendo tiempos de viaje...',
              'Hace 5 horas',
              Icons.route,
              Colors.blue.shade600,
              '''Hoy se llevó a cabo la inauguración oficial del nuevo corredor vial que conecta Bogotá con la Costa Atlántica, una obra que promete revolucionar el transporte de carga en el país.

Este megaproyecto de infraestructura incluye:

• 450 kilómetros de autopista de doble calzada
• 12 túneles estratégicos que atraviesan la cordillera
• 35 puentes vehiculares de última generación
• Áreas de descanso cada 80 kilómetros
• Iluminación LED en toda su extensión

Se estima que los tiempos de viaje se reducirán en un 40%, lo que representa un ahorro significativo en combustible y costos operativos para las empresas transportadoras. Además, la nueva ruta facilitará el comercio entre el interior del país y los puertos del Caribe.

La inversión total del proyecto fue de 8 billones de pesos y generó más de 15,000 empleos durante su construcción.''',
            ),
            _buildNewsCard(
              context,
              'Programa de Modernización Vehicular',
              'Incentivos gubernamentales para renovar la flota de transporte de carga en Colombia...',
              'Hace 1 día',
              Icons.local_shipping,
              Colors.green.shade600,
              '''El gobierno nacional lanzó un ambicioso programa de modernización de la flota vehicular de transporte de carga, con el objetivo de renovar más de 50,000 vehículos en los próximos 3 años.

Beneficios del programa:

• Subsidios de hasta el 30% en la compra de vehículos nuevos
• Tasas de interés preferenciales en créditos vehiculares
• Exención del IVA para vehículos eléctricos e híbridos
• Programa de chatarrización con bonos canjeables
• Descuentos en seguros para vehículos nuevos

Para acceder a estos beneficios, las empresas y conductores independientes deben registrarse en el portal del Ministerio de Transporte y cumplir con requisitos básicos de formalización.

Este programa no solo busca modernizar la flota, sino también reducir la edad promedio de los vehículos de carga, que actualmente supera los 18 años. Se espera que esto mejore la competitividad del sector y reduzca las emisiones contaminantes.''',
            ),
            _buildNewsCard(
              context,
              'Nuevo Sistema de Peajes Electrónicos',
              'Se implementará el cobro automático en todas las autopistas del país a partir de marzo...',
              'Hace 2 días',
              Icons.toll,
              Colors.orange.shade600,
              '''A partir del próximo mes, Colombia dará un paso importante hacia la digitalización del transporte con la implementación del Sistema Nacional de Peajes Electrónicos (SNPE).

Características del sistema:

• Cobro automático sin necesidad de detenerse
• Facturación electrónica en tiempo real
• Descuentos para usuarios frecuentes
• Aplicación móvil para gestionar pagos
• Compatible con todos los vehículos de carga

Los transportadores deberán instalar un dispositivo TAG en sus vehículos, el cual se entregará de forma gratuita en las estaciones de servicio autorizadas. El sistema permitirá ahorrar hasta 30 minutos por cada peaje cruzado.

Las empresas podrán vincular múltiples vehículos a una sola cuenta corporativa, facilitando la gestión administrativa y contable. Se espera que este sistema reduzca los costos operativos y mejore la eficiencia del transporte de carga.''',
            ),
            _buildNewsCard(
              context,
              'Alerta: Cierre Temporal Vía Bogotá-Villavicencio',
              'Por trabajos de mantenimiento, la vía estará cerrada en horario nocturno durante dos semanas...',
              'Hace 3 días',
              Icons.warning,
              Colors.amber.shade700,
              '''La Agencia Nacional de Infraestructura (ANI) informó sobre el cierre temporal de la vía Bogotá-Villavicencio para realizar trabajos urgentes de mantenimiento preventivo.

Detalles del cierre:

• Horario: 10:00 PM a 5:00 AM
• Duración: Del 25 de octubre al 8 de noviembre
• Tramos afectados: Km 45 al Km 62
• Rutas alternas disponibles
• Señalización y personal de apoyo en sitio

Se recomienda a los transportadores planificar sus rutas con anticipación y considerar las rutas alternas sugeridas por las autoridades de tránsito. Los trabajos incluyen reparcheo de vía, limpieza de cunetas y reparación de señalización.

La ANI habilitó una línea telefónica 24/7 para atender consultas y reportes: 018000 123 456. También se puede consultar el estado de la vía en tiempo real a través de la aplicación móvil "Vías Seguras Colombia".''',
            ),
            _buildNewsCard(
              context,
              'Feria Internacional de Transporte y Logística 2025',
              'Del 15 al 18 de noviembre se realizará el evento más importante del sector en Corferias...',
              'Hace 4 días',
              Icons.event,
              Colors.purple.shade600,
              '''Corferias será sede de la décima edición de la Feria Internacional de Transporte y Logística, el evento más importante del sector en América Latina.

Qué esperar del evento:

• Más de 300 expositores internacionales
• Conferencias con expertos del sector
• Lanzamiento de nuevas tecnologías
• Ruedas de negocios B2B
• Zona de prueba de vehículos

Los asistentes podrán conocer las últimas innovaciones en vehículos eléctricos, sistemas de rastreo, software de gestión logística y soluciones de carga inteligente. Además, habrá paneles de discusión sobre sostenibilidad, regulaciones y futuro del transporte.

La entrada es gratuita previa inscripción en el sitio web oficial. Se espera la participación de más de 25,000 visitantes, incluyendo empresarios, conductores, inversionistas y autoridades del sector.

No pierda la oportunidad de conectar con los principales actores de la industria y descubrir las tendencias que marcarán el futuro del transporte de carga en Colombia.''',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsCard(
    BuildContext context,
    String title,
    String content,
    String time,
    IconData icon,
    Color color,
    String fullContent, {
    bool isFirst = false,
  }) {
    return GestureDetector(
      onTap: isFirst
          ? () {
              // Solo la primera noticia abre el detalle
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NewsDetailPage(
                    title: title,
                    content: content,
                    time: time,
                    fullContent: fullContent,
                    icon: icon,
                    color: color,
                  ),
                ),
              );
            }
          : null,
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
          // Borde especial para la primera noticia
          border: isFirst
              ? Border.all(
                  color: color.withOpacity(0.3),
                  width: 2,
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D141C),
                    ),
                  ),
                ),
                // Indicador de que es clickeable (solo primera noticia)
                if (isFirst)
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: color,
                  ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
                if (isFirst)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Toca para leer más',
                      style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}