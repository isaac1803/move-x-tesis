import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/models/HelpCategory.dart';
import 'package:move_x_frontend/src/presentation/widgets/SupportButton.dart';

class HelpCategoryContent extends StatelessWidget {
  final HelpCategory category;

  const HelpCategoryContent({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(
        children: [
          // Category Header
          Padding(
            padding: EdgeInsets.all(16),
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    category.icon,
                    style: TextStyle(fontSize: 48),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.title,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D141C),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Selecciona un tema específico',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Topics List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: category.topics.length,
              itemBuilder: (context, index) {
                final topic = category.topics[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        spreadRadius: 0,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    title: Text(
                      topic.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0D141C),
                      ),
                    ),
                    subtitle: topic.description != null
                        ? Text(
                            topic.description!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          )
                        : null,
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey.shade400,
                      size: 16,
                    ),
                    onTap: () {
                      if (topic.action == 'load_trip_history') {
                        // Special action for trip history
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Cargando historial de viajes...'),
                            backgroundColor: Color(0xFF1976D2),
                          ),
                        );
                        // TODO: Navigate to trip history
                      } else {
                        // Navigate to topic detail
                        Navigator.pushNamed(
                          context,
                          'help-topic',
                          arguments: {'category': category, 'topic': topic},
                        );
                      }
                    },
                    contentPadding: EdgeInsets.all(16),
                  ),
                );
              },
            ),
          ),

          // Contact Support Button
          SupportButton(),
        ],
      ),
    );
  }
}