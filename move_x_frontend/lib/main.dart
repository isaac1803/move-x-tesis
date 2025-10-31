import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:move_x_frontend/src/config/mapbox_config.dart';
import 'package:move_x_frontend/src/data/repositories/auth_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/LoginPage.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_as/RegisterASPage.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_driver/RegisterDriverPage.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_company/RegisterCompanyPage.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/forgot/ForgotPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/HomePage.dart';
import 'package:move_x_frontend/src/presentation/pages/profile/ProfilePage.dart';
import 'package:move_x_frontend/src/presentation/pages/profile_company/ProfileCompanyPage.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/reset_password/ResetPasswordPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_trips/SearchTripsPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_drivers/SearchDriversPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_cargo/PublishCargoPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_disponibility/PublishDisponibilityPage.dart';
import 'package:move_x_frontend/src/presentation/pages/help/HelpPage.dart';
import 'package:move_x_frontend/src/presentation/pages/help/HelpCategoryPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/trip_details/TripDetailsPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/news/NewsPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/company_trips_history/CompanyTripsHistoryPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/DriverTripsHistoryPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/interested_drivers/InterestedDriversPage.dart';
import 'package:move_x_frontend/src/presentation/pages/home/map/MapPage.dart';
import 'package:move_x_frontend/src/presentation/chat/company_contact/CompanyContactPage.dart';
import 'package:move_x_frontend/src/presentation/chat/driver_contact/DriverContactPage.dart';
import 'package:move_x_frontend/src/presentation/chat/ChatPage.dart';
import 'package:move_x_frontend/src/models/EmpresaInfo.dart' show EmpresaInfo, ContactoEmpresa;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();   //!Esto está ligado al "BLOC" para el manejo de estados

  // Initialize Mapbox only for supported platforms
  final isPlatformSupported = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  if (isPlatformSupported) {
    try {
      MapboxOptions.setAccessToken(MapboxConfig.ACCESS_TOKEN);
    } catch (e) {
      // Handle initialization error gracefully
      debugPrint('Mapbox initialization failed: $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepository(); // Instancia del repositorio
    final authStorageService = AuthStorageService(); // Instancia del servicio de almacenamiento
    return Provider<AuthStorageService>(
      create: (_) => authStorageService,
      child: BlocProvider(
        create: (context) => LoginBloc(authRepository, authStorageService)..add(LoginInitEvent()), //! Inicializamos el bloc de "LoginBloc"
        child: MaterialApp(
          title: 'Move X',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          //! Aquí trabajo con rutas para poder navegar entre las páginas
          // además se trabajar con las rutas de modo dinámico y definir login como main usando initialRoute.
          initialRoute: 'login',
          routes: {
            'login': (BuildContext context) => LoginPage(),
            'register-as':(BuildContext context) => RegisterAsPage(),
            'register-driver':(BuildContext context) => RegisterDriverPage(),
            'register-company':(BuildContext context) => RegisterCompanyPage(),
            'forgot':(BuildContext context) => ForgotPage(),
            'home': (BuildContext context) => HomePage(),
            'profile': (BuildContext context) => ProfilePage(),
            'profile_company': (BuildContext context) => ProfileCompanyPage(),
            'reset-password': (BuildContext context) => ResetPasswordPage(),
            'search-trips': (context) => SearchTripsPage(),
            'search-drivers': (context) => SearchDriversPage(),
            'publish-cargo': (context) => PublishCargoPage(),
            'publish-disponibility': (context) => PublishDisponibilityPage(),
            'help': (context) => HelpPage(),
            'help-category': (context) => HelpCategoryPage(),
            'news': (context) => NewsPage(),
            'map': (context) => MapPage(),
            'company_trips_history': (context) => CompanyTripsHistoryPage(),
            'driver_trips_history': (context) => DriverTripsHistoryPage(),
            'interested_drivers': (context) {
              final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
              final trip = args?['trip'] as Trip;
              return InterestedDriversPage(trip: trip);
            },
          },
          onGenerateRoute: (settings) {
            if (settings.name == 'trip_details') {
              final trip = settings.arguments as Trip;
              return MaterialPageRoute(
                builder: (context) => TripDetailsPage(trip: trip),
              );
            }

            if (settings.name == 'company_contact') {
              // Manejar ambos casos: Map con trip y empresaInfo, o solo trip
              if (settings.arguments is Map<String, dynamic>) {
                final args = settings.arguments as Map<String, dynamic>;
                final trip = args['trip'] as Trip;
                final empresaInfo = args['empresaInfo'] as EmpresaInfo?;
                return MaterialPageRoute(
                  builder: (context) => CompanyContactPage(trip: trip, empresaInfo: empresaInfo),
                );
              } else if (settings.arguments is Trip) {
                // Caso de compatibilidad hacia atrás
                final trip = settings.arguments as Trip;
                return MaterialPageRoute(
                  builder: (context) => CompanyContactPage(trip: trip, empresaInfo: null),
                );
              } else {
                throw ArgumentError('Invalid arguments for company_contact route');
              }
            }

            if (settings.name == 'driver_contact') {
              final args = settings.arguments as Map<String, dynamic>;
              final conductorId = args['conductorId'] as String;
              final conductorNombre = args['conductorNombre'] as String?;
              return MaterialPageRoute(
                builder: (context) => DriverContactPage(
                  conductorId: conductorId,
                  conductorNombre: conductorNombre,
                ),
              );
            }

            if (settings.name == 'chat') {
              final args = settings.arguments as Map<String, dynamic>;
              final trip = args['trip'] as Trip;

              // Puede venir empresaInfo (cuando conductor contacta empresa)
              // O puede venir conductorId/conductorNombre (cuando empresa contacta conductor)
              EmpresaInfo? empresaInfo = args['empresaInfo'] as EmpresaInfo?;

              // Si vienen datos de conductor, crear un EmpresaInfo temporal con esa info
              if (empresaInfo == null && args.containsKey('conductorId')) {
                empresaInfo = EmpresaInfo(
                  id: args['conductorId'] as String,
                  userId: args['conductorId'] as String,
                  tipo: 'conductor',
                  nombreCompleto: args['conductorNombre'] as String? ?? 'Conductor',
                  nombreEmpresa: args['conductorNombre'] as String? ?? 'Conductor',
                  razonSocial: '',
                  nit: '',
                  calificacion: 0.0,
                  totalViajes: 0,
                  verificado: false,
                  contacto: ContactoEmpresa(
                    celular: args['conductorCelular'] as String? ?? '',
                    email: '',
                    direccion: '',
                    nombreRepresentanteLegal: '',
                    cedulaRepresentanteLegal: '',
                  ),
                  tipoSociedad: '',
                  fechaMatricula: '',
                );
              }

              return MaterialPageRoute(
                builder: (context) => ChatPage(
                  trip: trip,
                  empresaInfo: empresaInfo,
                ),
              );
            }

            return null;
          },
        ),
      ),
    );
  }
}