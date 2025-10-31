import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/models/HelpCategory.dart';
import 'package:move_x_frontend/src/presentation/widgets/SupportButton.dart';
import 'package:move_x_frontend/src/presentation/widgets/NavigationNavBar.dart';
import 'package:move_x_frontend/src/presentation/widgets/MainAppBar.dart';

class HelpContent extends StatefulWidget {
  const HelpContent({super.key});

  @override
  State<HelpContent> createState() => _HelpContentState();
}

class _HelpContentState extends State<HelpContent> {
  int _selectedIndex = 2; // Help is selected (index 2)
  final TextEditingController _searchController = TextEditingController();
  List<HelpCategory> _filteredCategories = [];

  final List<HelpCategory> _allCategories = [
    HelpCategory(
      id: 'viajes',
      title: 'Viajes',
      icon: '🚚',
      topics: [
        HelpTopic(
          id: 'ayuda_viaje',
          title: 'Ayuda con un viaje',
          action: 'load_trip_history',
        ),
      ],
    ),
    HelpCategory(
      id: 'cuenta',
      title: 'Cuenta',
      icon: '🔑',
      topics: [
        HelpTopic(id: 'no_aceptar_carga', title: 'No puedo aceptar una carga'),
        HelpTopic(id: 'no_ofrecer_servicios', title: 'No puedo ofrecer mis servicios'),
        HelpTopic(id: 'metodos_pago', title: 'Métodos de pago'),
        HelpTopic(id: 'configuracion_cuenta', title: 'Configuración de cuenta'),
        HelpTopic(id: 'problemas_seguridad', title: 'Problemas de seguridad'),
      ],
    ),
    HelpCategory(
      id: 'membresia',
      title: 'Membresía',
      icon: '⭐',
      topics: [
        HelpTopic(id: 'info_general', title: 'Información general sobre membresías'),
        HelpTopic(id: 'beneficios_limitaciones', title: 'Beneficios y limitaciones'),
        HelpTopic(id: 'renovacion_cancelacion', title: 'Renovación o cancelación'),
      ],
    ),
    HelpCategory(
      id: 'guias_recursos',
      title: 'Guías y recursos',
      icon: '📜',
      topics: [
        HelpTopic(id: 'como_registrarse', title: 'Cómo registrarse'),
        HelpTopic(id: 'contactar_empresa', title: 'Cómo contactar una empresa'),
        HelpTopic(id: 'reglamentos', title: 'Reglamentos'),
        HelpTopic(id: 'datos_privacidad', title: 'Datos y privacidad'),
        HelpTopic(id: 'precios_tarifas', title: 'Precios y tarifas'),
        HelpTopic(id: 'preguntas_frecuentes', title: 'Preguntas frecuentes'),
      ],
    ),
    HelpCategory(
      id: 'mapa',
      title: 'Mapa',
      icon: '🗺️',
      topics: [
        HelpTopic(id: 'reportar_problema_mapa', title: 'Reportar un problema con el mapa'),
        HelpTopic(id: 'puntos_referencia_errados', title: 'Puntos de referencia errados'),
        HelpTopic(id: 'problema_direcciones', title: 'Informar un problema relacionado con direcciones'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _filteredCategories = _allCategories;
    _searchController.addListener(_filterCategories);
  }

  void _filterCategories() {
    String query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredCategories = _allCategories;
      });
      return;
    }

    setState(() {
      _filteredCategories = _allCategories.where((category) {
        // Search in category title
        if (category.title.toLowerCase().contains(query)) {
          return true;
        }
        // Search in topic titles
        return category.topics.any((topic) =>
            topic.title.toLowerCase().contains(query));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Previene el botón de atrás del sistema
      child: Stack(
        children: [
          // Header con barra azul
          MainAppBar(title: 'Centro de Ayuda'),
          
          Container(
            margin: EdgeInsets.only(top: 70), // Espacio para el header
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
          // Search Bar
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Escribe tu problema aquí...',
                  prefixIcon: Icon(Icons.search, color: Color(0xFF1976D2)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
          ),

          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Selecciona un tema para obtener asistencia',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Categories List
          Expanded(
            child: _filteredCategories.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No se encontraron temas',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Intenta con otras palabras clave',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 100 + MediaQuery.of(context).padding.bottom, // Espacio para NavBar
                    ),
                    itemCount: _filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = _filteredCategories[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 12),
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
                        child: ListTile(
                          leading: Text(
                            category.icon,
                            style: TextStyle(fontSize: 32),
                          ),
                          title: Text(
                            category.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0D141C),
                            ),
                          ),
                          subtitle: Text(
                            '${category.topics.length} temas disponibles',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey.shade400,
                            size: 16,
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              'help-category',
                              arguments: category,
                            );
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
        ),
        
        // Barra de navegación fixed to bottom
        Align(
          alignment: Alignment.bottomCenter,
          child: NavigationNavBar(
            selectedIndex: _selectedIndex,
            onItemTapped: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
        ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}