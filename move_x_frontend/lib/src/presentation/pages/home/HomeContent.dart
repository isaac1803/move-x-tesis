import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/widgets/NavigationNavBar.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  int _selectedIndex = 1; // Home is selected
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    try {
      final authService = AuthStorageService();
      final userData = await authService.getUserData();
      setState(() {
        _userRole = userData?['role'];
      });
    } catch (e) {
      setState(() {
        _userRole = null; // Default to driver if error
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 2) {
      Navigator.pushNamed(context, 'help');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Previene el botón de atrás del sistema
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Color.fromARGB(255, 07, 44, 66),
          automaticallyImplyLeading: false, // Quita la flecha de atrás automática
        toolbarHeight: 60,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.local_shipping,
                color: Colors.white,
                size: 24,
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Move X',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Encuentra tu carga perfecta',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                IconButton(
                  icon: Icon(Icons.notifications_outlined, color: Colors.white),
                  onPressed: () {
                    // TODO: Show notifications
                  },
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent[700],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '0',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Container(
          //   margin: EdgeInsets.only(right: 16),
          //   decoration: BoxDecoration(
          //     color: Colors.white.withOpacity(0.2),
          //     borderRadius: BorderRadius.circular(12),
          //   ),
          //   child: IconButton(
          //     icon: Icon(Icons.tune, color: Colors.white),
          //     onPressed: () {
          //       
          //     },
          //   ),
          // ),
        ],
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
  
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Welcome Section
              Container(
                margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    Colors.grey.shade50,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    spreadRadius: 0,
                    blurRadius: 20,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFF1976D2).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.waving_hand,
                          color: Color(0xFF1976D2),
                          size: 28,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '¡Bienvenido de nuevo!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D141C),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Gestiona tus cargas de manera inteligente',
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
                  SizedBox(height: 20),
                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMenuCard(
                        'Noticias',
                        'Últimas del sector',
                        Icons.newspaper,
                        Colors.purple.shade600,
                        () => Navigator.pushNamed(context, 'news'),
                      ),
                      _buildMenuCard(
                        'Mis Viajes y Cargas',
                        'Historial y estado',
                        Icons.assignment_turned_in,
                        Colors.blue.shade600,
                        () async {
                          // Detect user role and navigate accordingly
                          try {
                            final authService = AuthStorageService();
                            final userData = await authService.getUserData();
                            final userRole = userData?['role'];

                            if (userRole == 'empresa') {
                              Navigator.pushNamed(context, 'company_trips_history');
                            } else {
                              Navigator.pushNamed(context, 'driver_trips_history');
                            }
                          } catch (e) {
                            Navigator.pushNamed(context, 'driver_trips_history');
                          }
                        },
                      ),
                      _buildMenuCard(
                        'Mapa',
                        'Ver rutas activas',
                        Icons.map,
                        Colors.green.shade600,
                        () => Navigator.pushNamed(context, 'map'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Quick Actions Section
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Acciones Rápidas',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D141C),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Show loading while fetching user role
                  if (_userRole == null) ...[
                    // Loading state
                    Container(
                      height: 100,
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1976D2)),
                        ),
                      ),
                    ),
                  ] else if (_userRole == 'empresa') ...[
                    // Company role actions
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            'Publicar Carga',
                            'Encuentra transportistas para tu carga',
                            Icons.add_circle,
                            Color(0xFF1976D2),
                            () => Navigator.pushNamed(context, 'publish-cargo'),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildActionCard(
                            'Buscar Conductores',
                            'Encuentra conductores disponibles',
                            Icons.search,
                            Color(0xFF1976D2),
                            () => Navigator.pushNamed(context, 'search-drivers'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Driver role actions (default)
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            'Buscar más Cargas',
                            'Encuentra cargas disponibles',
                            Icons.search,
                            Color(0xFF4CAF50),
                            () => Navigator.pushNamed(context, 'search-trips'),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildActionCard(
                            'Publicar Vehículo',
                            'Ofrece tu servicio de transporte',
                            Icons.add_circle,
                            Color(0xFF4CAF50),
                            () => Navigator.pushNamed(context, 'publish-disponibility'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 16),
                  // Generic stores option for both roles
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          'Tiendas',
                          'Encuentra lo que necesitas para tu vehículo',
                          Icons.store,
                          Color(0xFF9E9E9E),
                          () {
                            // TODO: Implement stores functionality
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Funcionalidad de tiendas próximamente'),
                                backgroundColor: Colors.blue,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          ],
        ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavigationNavBar(
          selectedIndex: _selectedIndex,
          onItemTapped: _onItemTapped,
        ),
      ),
      ),
    );
  }


 Widget _buildActionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
   return GestureDetector(
     onTap: onTap,
     child: Container(
       padding: EdgeInsets.all(16),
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
           Container(
             padding: EdgeInsets.all(12),
             decoration: BoxDecoration(
               color: color.withOpacity(0.1),
               borderRadius: BorderRadius.circular(12),
             ),
             child: Icon(icon, color: color, size: 24),
           ),
           SizedBox(width: 16),
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Text(
                   title,
                   style: TextStyle(
                     fontSize: 16,
                     fontWeight: FontWeight.w600,
                     color: Color(0xFF0D141C),
                   ),
                 ),
                 SizedBox(height: 4),
                 Text(
                   subtitle,
                   style: TextStyle(
                     fontSize: 14,
                     color: Colors.grey.shade600,
                   ),
                 ),
               ],
             ),
           ),
           Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
         ],
       ),
     ),
   );
 }

 Widget _buildMenuCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
   return Expanded(
     child: GestureDetector(
       onTap: onTap,
       child: Container(
         margin: EdgeInsets.symmetric(horizontal: 4),
         padding: EdgeInsets.all(12),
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
         child: Column(
           children: [
             Container(
               padding: EdgeInsets.all(8),
               decoration: BoxDecoration(
                 color: color.withOpacity(0.1),
                 borderRadius: BorderRadius.circular(8),
               ),
               child: Icon(icon, color: color, size: 28),
             ),
             SizedBox(height: 8),
             Text(
               title,
               style: TextStyle(
                 fontSize: 14,
                 fontWeight: FontWeight.w600,
                 color: Color(0xFF0D141C),
               ),
               textAlign: TextAlign.center,
             ),
             SizedBox(height: 4),
             Text(
               subtitle,
               style: TextStyle(
                 fontSize: 12,
                 color: Colors.grey.shade600,
               ),
               textAlign: TextAlign.center,
             ),
           ],
         ),
       ),
     ),
   );
 }

}