import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultDateField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultDropdownField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultEmailField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultPasswordFieldWithAlert.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultTextField.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_company/bloc/RegisterCompanyBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_company/bloc/RegisterCompanyEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_company/bloc/RegisterCompanyState.dart';

class RegisterCompanyContent extends StatefulWidget {
  const RegisterCompanyContent({super.key});

  @override
  State<RegisterCompanyContent> createState() => _RegisterCompanyContentState();
}

class _RegisterCompanyContentState extends State<RegisterCompanyContent> {
  final _nombreEmpresaController = TextEditingController();
  final _razonSocialController = TextEditingController();
  final _nitController = TextEditingController();
  DateTime? _fechaMatricula;
  final _correoController = TextEditingController();
  final _direccionController = TextEditingController();
  final _celularController = TextEditingController();
  String? _tipoSociedad;
  final _nombreRepresentanteController = TextEditingController();
  final _cedulaRepresentanteController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarController = TextEditingController();

  @override
  void dispose() {
    _nombreEmpresaController.dispose();
    _razonSocialController.dispose();
    _nitController.dispose();
    _correoController.dispose();
    _direccionController.dispose();
    _celularController.dispose();
    _nombreRepresentanteController.dispose();
    _cedulaRepresentanteController.dispose();
    _contrasenaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCompanyBloc, RegisterCompanyState>(
      listener: (context, state) {
        if (state.isSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RegisterCompanySuccessPage()),
          );
        } else if (state.errorMessage != null) {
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
                  child: BlocBuilder<RegisterCompanyBloc, RegisterCompanyState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          const SizedBox(height: 30),

                          // Nombre de la empresa
                          DefaultTextField(
                            text: 'Nombre de la empresa',
                            icon: Icons.business_outlined,
                            error: state.nombreEmpresaError,
                            onChanged: (text) {
                              _nombreEmpresaController.text = text;
                              context.read<RegisterCompanyBloc>().add(NombreEmpresaChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const NombreEmpresaChanged(''));
                            },
                          ),

                          // Razón social
                          DefaultTextField(
                            text: 'Razón social',
                            icon: Icons.business_center_outlined,
                            error: state.razonSocialError,
                            onChanged: (text) {
                              _razonSocialController.text = text;
                              context.read<RegisterCompanyBloc>().add(RazonSocialChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const RazonSocialChanged(''));
                            },
                          ),

                          // NIT
                          DefaultTextField(
                            text: 'NIT',
                            icon: Icons.badge_outlined,
                            keyboardType: TextInputType.number,
                            error: state.nitError,
                            onChanged: (text) {
                              _nitController.text = text;
                              context.read<RegisterCompanyBloc>().add(NitChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const NitChanged(''));
                            },
                          ),

                          // Fecha de matrícula
                          DefaultDateField(
                            text: 'Fecha de matrícula',
                            icon: Icons.calendar_today_outlined,
                            selectedDate: _fechaMatricula,
                            error: state.fechaMatriculaError,
                            onDateSelected: (date) {
                              setState(() => _fechaMatricula = date);
                              context.read<RegisterCompanyBloc>().add(FechaMatriculaChanged(date));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(FechaMatriculaChanged(DateTime.now()));
                            },
                          ),

                          // Correo electrónico
                          DefaultEmailField(
                            text: 'Correo electrónico',
                            icon: Icons.email_outlined,
                            controller: _correoController,
                            error: state.correoError,
                            onChanged: (text) {
                              _correoController.text = text;
                              context.read<RegisterCompanyBloc>().add(CorreoChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const CorreoChanged(''));
                            },
                          ),

                          // Dirección
                          DefaultTextField(
                            text: 'Dirección',
                            icon: Icons.location_on_outlined,
                            error: state.direccionError,
                            onChanged: (text) {
                              _direccionController.text = text;
                              context.read<RegisterCompanyBloc>().add(DireccionChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const DireccionChanged(''));
                            },
                          ),

                          // Celular
                          DefaultTextField(
                            text: 'Celular',
                            icon: Icons.phone_android_outlined,
                            keyboardType: TextInputType.phone,
                            error: state.celularError,
                            onChanged: (text) {
                              _celularController.text = text;
                              context.read<RegisterCompanyBloc>().add(CelularChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const CelularChanged(''));
                            },
                          ),

                          // Tipo de sociedad (Dropdown)
                          // _buildSocietyTypeDropdown(state),
                          DefaultDropdownField<String>(
                          text: 'Tipo de sociedad',
                          icon: Icons.account_balance_outlined,
                          value: _tipoSociedad,
                          error: state.tipoSociedadError,
                          items: const [
                            DropdownMenuItem(
                              value: 'SAS',
                              child: Text('Sociedad por Acciones Simplificada (SAS)'),
                            ),
                            DropdownMenuItem(
                              value: 'SA',
                              child: Text('Sociedad Anónima (SA)'),
                            ),
                            DropdownMenuItem(
                              value: 'LTDA',
                              child: Text('Sociedad Limitada (LTDA)'),
                            ),
                            DropdownMenuItem(
                              value: 'Comandita',
                              child: Text('Sociedad Comandita'),
                            ),
                            DropdownMenuItem(
                              value: 'Colectiva',
                              child: Text('Sociedad Colectiva'),
                            ),
                            DropdownMenuItem(
                              value: 'Otro',
                              child: Text('Otro'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => _tipoSociedad = value);
                            context.read<RegisterCompanyBloc>().add(TipoSociedadChanged(value ?? ''));
                          },
                          onTap: () {
                            context.read<RegisterCompanyBloc>().add(const TipoSociedadChanged(''));
                          },
                        ),

                          // Nombre del representante legal
                          DefaultTextField(
                            text: 'Nombre del representante legal',
                            icon: Icons.person_outlined,
                            error: state.nombreRepresentanteError,
                            onChanged: (text) {
                              _nombreRepresentanteController.text = text;
                              context.read<RegisterCompanyBloc>().add(NombreRepresentanteChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const NombreRepresentanteChanged(''));
                            },
                          ),

                          // Cédula del representante legal
                          DefaultTextField(
                            text: 'Cédula del representante legal',
                            icon: Icons.credit_card_outlined,
                            keyboardType: TextInputType.number,
                            error: state.cedulaRepresentanteError,
                            onChanged: (text) {
                              _cedulaRepresentanteController.text = text;
                              context.read<RegisterCompanyBloc>().add(CedulaRepresentanteChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const CedulaRepresentanteChanged(''));
                            },
                          ),

                          // Contraseña
                          DefaultPasswordFieldWithAlert(
                            text: 'Contraseña',
                            icon: Icons.lock_outline,
                            controller: _contrasenaController,
                            error: state.contrasenaError,
                            onChanged: (text) {
                              _contrasenaController.text = text;
                              context.read<RegisterCompanyBloc>().add(ContrasenaChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const ContrasenaChanged(''));
                            },
                          ),

                          // Confirmar Contraseña
                          DefaultPasswordFieldWithAlert(
                            text: 'Confirmar Contraseña',
                            icon: Icons.lock_outline,
                            controller: _confirmarController,
                            error: state.confirmarContrasenaError,
                            onChanged: (text) {
                              _confirmarController.text = text;
                              context.read<RegisterCompanyBloc>().add(ConfirmarContrasenaChanged(text));
                            },
                            onTap: () {
                              context.read<RegisterCompanyBloc>().add(const ConfirmarContrasenaChanged(''));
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
                                    context.read<RegisterCompanyBloc>().add(
                                          SubmitCompanyRegistration(
                                            nombreEmpresa: _nombreEmpresaController.text,
                                            razonSocial: _razonSocialController.text,
                                            nit: _nitController.text,
                                            fechaMatricula: _fechaMatricula ?? DateTime(1900, 1, 1),
                                            correo: _correoController.text,
                                            direccion: _direccionController.text,
                                            celular: _celularController.text,
                                            tipoSociedad: _tipoSociedad ?? '',
                                            nombreRepresentante: _nombreRepresentanteController.text,
                                            cedulaRepresentante: _cedulaRepresentanteController.text,
                                            contrasena: _contrasenaController.text,
                                            confirmarContrasena: _confirmarController.text,
                                          ),
                                        );
                                  },
                          ),

                          // Separador
                          _separador(),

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

  // Widget Dropdown para tipo de sociedad
  Widget _buildSocietyTypeDropdown(RegisterCompanyState state) {
    final hasError = state.tipoSociedadError != null && state.tipoSociedadError!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color.fromRGBO(214, 235, 238, 1),
              borderRadius: BorderRadius.circular(10),
              border: hasError
                  ? Border.all(color: const Color.fromARGB(255, 139, 0, 0), width: 1.5)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 0),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          color: hasError
                              ? const Color.fromARGB(255, 139, 0, 0)
                              : const Color(0xFF072C42),
                          size: 22,
                        ),
                        Container(
                          height: 25,
                          width: 1,
                          margin: const EdgeInsets.only(left: 12),
                          color: hasError
                              ? const Color.fromARGB(255, 139, 0, 0)
                              : Colors.black54,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _tipoSociedad,
                      decoration: const InputDecoration(
                        hintText: 'Tipo de sociedad',
                        hintStyle: TextStyle(
                          color: Color(0xFF072C42),
                          fontSize: 16,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 18),
                        errorStyle: TextStyle(fontSize: 0, height: 0),
                      ),
                      dropdownColor: const Color.fromRGBO(214, 235, 238, 1),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: hasError
                            ? const Color.fromARGB(255, 139, 0, 0)
                            : const Color(0xFF617589),
                      ),
                      isExpanded: true,
                      style: const TextStyle(
                        color: Color(0xFF072C42),
                        fontSize: 16,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'SAS',
                          child: Text('Sociedad por Acciones Simplificada (SAS)'),
                        ),
                        DropdownMenuItem(
                          value: 'SA',
                          child: Text('Sociedad Anónima (SA)'),
                        ),
                        DropdownMenuItem(
                          value: 'LTDA',
                          child: Text('Sociedad Limitada (LTDA)'),
                        ),
                        DropdownMenuItem(
                          value: 'Comandita',
                          child: Text('Sociedad Comandita'),
                        ),
                        DropdownMenuItem(
                          value: 'Colectiva',
                          child: Text('Sociedad Colectiva'),
                        ),
                        DropdownMenuItem(
                          value: 'Otro',
                          child: Text('Otro'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _tipoSociedad = value);
                        context.read<RegisterCompanyBloc>().add(TipoSociedadChanged(value ?? ''));
                      },
                      onTap: () {
                        context.read<RegisterCompanyBloc>().add(const TipoSociedadChanged(''));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Mensaje de error personalizado
          if (hasError)
            Container(
              margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.5),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_rounded,
                    color: Color.fromARGB(255, 255, 152, 0),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.tipoSociedadError!,
                      style: const TextStyle(
                        color: Color.fromARGB(255, 255, 152, 0),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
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
            onTap: () {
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
class RegisterCompanySuccessPage extends StatelessWidget {
  const RegisterCompanySuccessPage({Key? key}) : super(key: key);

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
                'Tu empresa ha sido registrada correctamente',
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
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}