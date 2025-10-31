import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/widgets/NavigationNavBar.dart';
import 'package:move_x_frontend/src/presentation/pages/profile/bloc/profile_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/profile/bloc/profile_event.dart';
import 'package:move_x_frontend/src/presentation/pages/profile/bloc/profile_state.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginEvent.dart';

class ProfileContent extends StatefulWidget {
  const ProfileContent({super.key});

  @override
  State<ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<ProfileContent> {
  int _selectedIndex = 0; // Profile is selected (index 0)

  @override
  void initState() {
    super.initState();
    // Load profile data when the widget is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileBloc>().add(LoadProfile());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state.isLoading && !state.hasData) {
          return _buildLoadingView();
        }

        if (state.errorMessage != null && !state.hasData) {
          return _buildErrorView(state.errorMessage!);
        }

        return _buildProfileView(state.userData);
      },
    );
  }

  Widget _buildLoadingView() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color.fromARGB(255, 12, 62, 93),
              Color.fromARGB(255, 11, 85, 131)
            ],
          ),
        ),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(String errorMessage) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color.fromARGB(255, 12, 62, 93),
              Color.fromARGB(255, 11, 85, 131)
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 64),
              SizedBox(height: 16),
              Text(
                'Error al cargar el perfil',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                errorMessage,
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<ProfileBloc>().add(LoadProfile()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 59, 130, 246),
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: Text('Reintentar', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileView(Map<String, dynamic>? userData) {
    return WillPopScope(
      onWillPop: () async => false, // Previene el botón de atrás del sistema
      child: Scaffold(
        body: Stack(
          children: [
          // Container de fondo con gradiente
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [
                  Color.fromARGB(255, 12, 62, 93),
                  Color.fromARGB(255, 11, 85, 131)
                ],
              ),
            ),
          ),

          // Contenido con scroll
          SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: 100 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              children: [
                // Header con botones
                _buildHeader(context),

                // Foto de portada y perfil
                _buildCoverAndProfileImage(userData),

                SizedBox(height: 60),

                // Nombre y verificación
                _buildUserInfo(userData),

                SizedBox(height: 20),

                // Botón editar perfil
                // _buildEditButton(context),

                SizedBox(height: 20),

                // Información personal
                _buildPersonalInfoCard(userData),

                SizedBox(height: 16),

                // Información del vehículo
                _buildVehicleInfoCard(userData),

                SizedBox(height: 30),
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
      ),
    );
  }

Widget _buildHeader(BuildContext context) {
  return Container(
    padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(width: 48), // Espaciador para centrar el título
        Text(
          'Perfil de usuario',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Colors.white),
          color: Color.fromARGB(255, 7, 44, 66),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          onSelected: (String value) {
            switch (value) {
              case 'editar':
                // Navegar a editar perfil
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Editar perfil'),
                    backgroundColor: Color.fromARGB(255, 59, 130, 246),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
                break;
              case 'compartir':
                // Compartir perfil
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Compartir perfil'),
                    backgroundColor: Color.fromARGB(255, 59, 130, 246),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
                break;
              case 'configuracion':
                // Ir a configuración
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Configuración'),
                    backgroundColor: Color.fromARGB(255, 59, 130, 246),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
                break;
              case 'cerrar_sesion':
                // Cerrar sesión
                _showLogoutDialog(context);
                break;
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<String>(
              value: 'editar',
              child: Row(
                children: const [
                  Icon(Icons.edit, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Editar perfil',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'compartir',
              child: Row(
                children: const [
                  Icon(Icons.share, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Compartir perfil',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'configuracion',
              child: Row(
                children: const [
                  Icon(Icons.settings, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Configuración',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            PopupMenuDivider(height: 1),
            PopupMenuItem<String>(
              value: 'cerrar_sesion',
              child: Row(
                children: const [
                  Icon(Icons.logout, color: Color.fromARGB(255, 255, 40, 40), size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Cerrar sesión',
                    style: TextStyle(color: Color.fromARGB(255, 255, 40, 40)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

void _showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: Color.fromARGB(255, 7, 44, 66),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 28),
            SizedBox(width: 10),
            Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ],
        ),
        content: Text(
          '¿Estás seguro que deseas cerrar sesión?',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Cerrar diálogo

              // Call logout through BLoC using the original context
              context.read<ProfileBloc>().add(Logout());
              
              // Reset LoginBloc state to clear isSuccess flag
              context.read<LoginBloc>().add(const ResetLoginState());

              // Navigate to login screen
              Navigator.pushNamedAndRemoveUntil(
                context,
                'login',
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );
}

  Widget _buildCoverAndProfileImage(Map<String, dynamic>? userData) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Foto de portada
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          height: 250,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              userData?['fotoVehiculo'] ??
              'https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?w=800',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Color.fromARGB(255, 30, 80, 110),
                  child: Icon(Icons.local_shipping, size: 80, color: Colors.white54),
                );
              },
            ),
          ),
        ),

        // Badge de calificación
        Positioned(
          top: 16,
          right: 32,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.white, size: 18),
                SizedBox(width: 4),
                Text(
                  userData != null && userData['calificacion'] != null
                      ? userData['calificacion'].toString()
                      : 'N/A',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Badge de viajes
        Positioned(
          top: 16,
          left: 32,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 59, 130, 246),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_shipping, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Text(
                  userData != null && userData['totalViajes'] != null
                      ? userData['totalViajes'].toString()
                      : 'N/A',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Foto de perfil
        Positioned(
          bottom: -50,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Color.fromARGB(255, 11, 85, 131), width: 5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(
                    userData?['fotoPerfil'] ?? 'https://i.pravatar.cc/300?img=12',
                  ),
                  onBackgroundImageError: (exception, stackTrace) {
                    print('Error loading image');
                  },
                  child: null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo(Map<String, dynamic>? userData) {
    final name = userData?['nombres'] ?? userData?['name'] ?? 'Usuario';
    final lastName = userData?['apellidos'] ?? userData?['lastName'] ?? '';
    final isVerified = userData?['verificado'] ?? false;

    return Column(
      children: [
        Text(
          name + ' ' + lastName,
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified, color: isVerified ? Colors.green : Colors.amber, size: 18),
            SizedBox(width: 6),
            Text(
              isVerified ? 'Conductor verificado' : 'Pendiente de verificación',
              style: TextStyle(
                color: isVerified ? Colors.green : Colors.amber,
                // color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPersonalInfoCard(Map<String, dynamic>? userData) {
    final document = userData?['numeroDocumento'] ?? userData?['documentNumber'] ?? 'No disponible';
    final email = userData?['correo'] ?? userData?['email'] ?? 'No disponible';
    final phone = userData?['telefono'] ?? userData?['phone'] ?? 'No disponible';
    final city = userData?['ciudadResidencia'] ?? userData?['city'] ?? 'No disponible';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 7, 44, 66).withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Información Personal',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Container(
            height: 2,
            width: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: const [Color.fromARGB(255, 59, 130, 246), Colors.transparent],
              ),
            ),
          ),
          SizedBox(height: 20),
          _buildInfoRow(Icons.badge, 'Número de documento', document.toString()),
          SizedBox(height: 16),
          _buildInfoRow(Icons.email, 'Correo electrónico', email.toString()),
          SizedBox(height: 16),
          _buildInfoRow(Icons.phone, 'Número de teléfono', phone.toString()),
          SizedBox(height: 16),
          _buildInfoRow(Icons.location_city, 'Ciudad de residencia', city.toString()),
        ],
      ),
    );
  }

  Widget _buildVehicleInfoCard(Map<String, dynamic>? userData) {
    final vehicleType = userData?['informacionVehiculo']?['tipoVehiculo'] ?? 'No disponible';
    final bodyType = userData?['informacionVehiculo']?['tipoCarroceria'] ?? 'No disponible';
    final weight = userData?['informacionVehiculo']?['peso'] ?? 'No disponible';
    final volume = userData?['informacionVehiculo']?['volumen'] ?? 'No disponible';
    final dimensions = userData?['informacionVehiculo']?['dimensiones'] ?? 'No disponible';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 7, 44, 66).withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Información del Vehículo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Container(
            height: 2,
            width: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: const [Color.fromARGB(255, 59, 130, 246), Colors.transparent],
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(Icons.local_shipping, 'Tipo vehículo', vehicleType.toString()),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildInfoRow(Icons.directions_bus, 'Tipo carrocería', bodyType.toString()),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(Icons.fitness_center, 'Peso', weight.toString()),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildInfoRow(Icons.straighten, 'Volumen', volume.toString()),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildInfoRow(Icons.aspect_ratio, 'Dimensiones', dimensions.toString()),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          margin: EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: Color.fromARGB(255, 59, 130, 246).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Color.fromARGB(255, 59, 130, 246),
            size: 22,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
