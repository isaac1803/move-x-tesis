import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultPasswordFieldWithAlert.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultTextField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultDateField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultEmailField.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_driver/bloc/RegisterDriverBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_driver/bloc/RegisterDriverEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_driver/bloc/RegisterDriverState.dart';

class RegisterDriverContent extends StatefulWidget {
  const RegisterDriverContent({super.key});

  @override
  State<RegisterDriverContent> createState() => _RegisterDriverContentState();
}

class _RegisterDriverContentState extends State<RegisterDriverContent> {
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _numeroDocumentoController = TextEditingController();
  DateTime? _fechaNacimiento;
  final _correoController = TextEditingController();
  final _lugarController = TextEditingController();
  final _celularController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarController = TextEditingController();
  
  // bool _obscurePassword = true;
  // bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidosController.dispose();
    _numeroDocumentoController.dispose();
    _correoController.dispose();
    _lugarController.dispose();
    _celularController.dispose();
    _contrasenaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterDriverBloc, RegisterDriverState>(
      listener: (context, state) {
        if (state.isSuccess) {
          // Navegar a página de éxito
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RegisterSuccessPage()),
          );
        } else if (state.errorMessage != null) {
          // Mostrar error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.errorMessage!)),
                ],
              ),
              backgroundColor: Colors.red[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Fondo con gradiente
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color.fromARGB(255, 12, 62, 93),
                    Color.fromARGB(255, 11, 85, 131),
                  ],
                ),
              ),
            ),

            // Contenido con formulario
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        spreadRadius: 10,
                        blurRadius: 10,
                        offset: const Offset(6, 3),
                      ),
                    ],
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.fromARGB(255, 7, 44, 66),
                        Color.fromARGB(255, 11, 85, 131),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: BlocBuilder<RegisterDriverBloc, RegisterDriverState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          const SizedBox(height: 30),
                          

                          // Nombres
                          DefaultTextField(text: 'Nombres', icon: Icons.person_outlined, error: state.nombresError,
                            onChanged: (text) {
                              _nombresController.text = text;
                              context.read<RegisterDriverBloc>().add(NombresChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(NombresChanged(''));
                            },
                          ),

                          // Apellidos
                          DefaultTextField( text: 'Apellidos', icon: Icons.person_2_outlined, error: state.apellidosError,
                            onChanged: (text) {
                              _apellidosController.text = text;
                              context.read<RegisterDriverBloc>().add(ApellidosChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(ApellidosChanged(''));
                            },
                          ),

                          // Número de documento
                          DefaultTextField(text: 'Número de documento', icon: Icons.badge_outlined, error: state.numeroDocumentoError,
                            onChanged: (text) {
                              _numeroDocumentoController.text = text;
                              context.read<RegisterDriverBloc>().add(NumeroDocumentoChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(NumeroDocumentoChanged(''));
                            },
                          ),
                          
                          // Fecha de nacimiento
                          DefaultDateField(text: 'Fecha de nacimiento', icon: Icons.calendar_today_outlined, selectedDate: _fechaNacimiento, error: state.fechaNacimientoError,
                            onDateSelected: (date) {
                              setState(() => _fechaNacimiento = date);
                              context.read<RegisterDriverBloc>().add(FechaNacimientoChanged(date));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(FechaNacimientoChanged(DateTime.now()));
                            },
                          ),

                           // Fecha de nacimiento
                          DefaultEmailField(text: 'Correo electrónico', icon: Icons.email_outlined, controller: _correoController, error: state.correoError,
                            onChanged: (text) {
                              _correoController.text = text;
                              context.read<RegisterDriverBloc>().add(CorreoChanged(text));
                              },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(CorreoChanged(''));
                            },
                          ),

                          // Lugar de residencia
                          DefaultTextField(text: 'Lugar de residencia', icon: Icons.location_on_outlined, error: state.lugarResidenciaError,
                            onChanged: (text) {
                              _lugarController.text = text;
                              context.read<RegisterDriverBloc>().add(LugarResidenciaChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(LugarResidenciaChanged(''));
                            },
                          ),
                          
                          // Celular
                          DefaultTextField(text: 'Celular', icon: Icons.phone_android_outlined, keyboardType: TextInputType.phone, error: state.celularError,
                            onChanged: (text) {
                              _celularController.text = text;
                              context.read<RegisterDriverBloc>().add(CelularChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(CelularChanged(''));
                            },
                          ),

                           // Contraseña - USANDO DefaultPasswordFieldWithAlert
                          DefaultPasswordFieldWithAlert(text: 'Contraseña', icon: Icons.lock_outline, controller: _contrasenaController, error: state.contrasenaError,
                            onChanged: (text) {
                              _contrasenaController.text = text;
                              context.read<RegisterDriverBloc>().add(ContrasenaChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(ContrasenaChanged(''));
                            },
                          ),

                          // Confirmar Contraseña - USANDO DefaultPasswordFieldWithAlert
                          DefaultPasswordFieldWithAlert(text: 'Confirmar Contraseña', icon: Icons.lock_outline, controller: _confirmarController, error: state.confirmarContrasenaError,
                            onChanged: (text) {
                              _confirmarController.text = text;
                              context.read<RegisterDriverBloc>().add(ConfirmarContrasenaChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterDriverBloc>().add(ConfirmarContrasenaChanged(''));
                            },
                          ),
                          
                          
                          const SizedBox(height: 10),
                          
                          // Botón de registro
                          DefaultButton(
                            text: state.isLoading ? 'Registrando...' : 'Continuar',
                            colorText: Colors.white,
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<RegisterDriverBloc>().add(
                                          SubmitDriverRegistration(
                                            nombres: _nombresController.text,
                                            apellidos: _apellidosController.text,
                                            numeroDocumento: _numeroDocumentoController.text,
                                            fechaNacimiento: _fechaNacimiento ?? DateTime(1900, 1, 1),
                                            correo: _correoController.text,
                                            lugarResidencia: _lugarController.text,
                                            celular: _celularController.text,
                                            contrasena: _contrasenaController.text,
                                            confirmarContrasena: _confirmarController.text,
                                          ),
                                        );
                                  },
                          ),
                          
                          // const SizedBox(height: 10),
                          
                          // Separador
                          _separador(),
                          
                          // const SizedBox(height: 10),
                          
                          // Ya tengo cuenta
                          _yaTengoCuenta(context),
                          
                          const SizedBox(height: 30),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _separador() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 25,
            height: 1,
            color: Colors.white,
            margin: const EdgeInsets.only(right: 10),
          ),
          const Text(
            'O',
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          Container(
            width: 25,
            height: 1,
            color: Colors.white,
            margin: const EdgeInsets.only(left: 10),
          ),
        ],
      );

  Widget _yaTengoCuenta(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '¿Ya tienes una cuenta?',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () { //doble pop para volver al login
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Inicia sesión',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      );
}

// Página de éxito
class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.fromARGB(255, 12, 62, 93),
              Color.fromARGB(255, 11, 85, 131),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono de éxito
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    spreadRadius: 5,
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 80,
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Título
            const Text(
              '¡Registro Exitoso!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Subtítulo
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Tu cuenta ha sido creada correctamente',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Botón para volver al login
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: DefaultButton(
                text: 'Ir a Iniciar Sesión',
                colorText: Colors.white,
                onPressed: () {
                  // Opción 1: Pop hasta llegar a la primera ruta (login)
                  Navigator.popUntil(context, (route) => route.isFirst);
                  
                  // Opción 2: Si necesitas ir específicamente al login
                  // Navigator.of(context).popUntil((route) => route.settings.name == 'login');
                  
                  // Opción 3: Pop múltiple (si sabes cuántas pantallas hay)
                  // Navigator.pop(context); // Cierra RegisterSuccessPage
                  // Navigator.pop(context); // Cierra RegisterDriverPage
                  // Navigator.pop(context); // Cierra la pantalla de selección (si existe)
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}