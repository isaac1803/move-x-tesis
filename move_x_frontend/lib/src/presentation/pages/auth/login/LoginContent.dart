import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginState.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultEmailField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultPasswordFieldWithAlert.dart';
import 'package:move_x_frontend/src/presentation/utils/BlocFormItem.dart';

class LoginContent extends StatelessWidget {
  final LoginBloc? bloc;
  
  const LoginContent(this.bloc, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        return Form(
          key: bloc?.state.formKey,
          child: Stack(
            children: [
              Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                color: const Color.fromARGB(255, 12, 62, 93),
              ),
              Container(
                margin: const EdgeInsets.all(10),
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.5),
                      spreadRadius: 10,
                      blurRadius: 10,
                    ),
                  ],
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.fromARGB(255, 7, 42, 63),
                      Color.fromARGB(255, 29, 104, 150)
                    ]
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(25)),
                ),
                child: SingleChildScrollView(
                  child: Container(
                    margin: const EdgeInsets.only(left: 20, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 25),
                        const Text(
                          'Bienvenido',
                          style: TextStyle(letterSpacing: 2, fontSize: 35,
                            fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      
                      const Text(
                        'a MOVE X',
                        style: TextStyle(
                          fontSize: 25,
                          color: Colors.white,
                        ),
                      ),
                      
                      Container(
                        margin: const EdgeInsets.only(top: 20, bottom: 0),
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/img/logoRe.png',
                          width: 300,
                          height: 300,
                        ),
                      ),
                      
                      const SizedBox(height: 10),

                      //! ─── Campo de correo electrónico ───
                      DefaultEmailField(
                        text: 'Correo electrónico',
                        icon: Icons.email_outlined,
                        onChanged: (text) {
                          // ✅ El error del backend se limpia automáticamente en EmailChanged
                          bloc?.add(EmailChanged(email: BlocformItem(value: text)));
                        },
                      ),
                      
                      //- Mostrar errores de validación si existen
                      if (state.email.error != null)
                        Container(
                          margin: const EdgeInsets.only(top: 0, left: 20, right: 20),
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
                                  state.email.error!,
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

                      //! ─── Campo de contraseña ───
                      DefaultPasswordFieldWithAlert(
                        text: 'Contraseña',
                        icon: Icons.lock_outline,
                        onChanged: (text) {
                          // ✅ El error del backend se limpia automáticamente en PasswordChanged
                          bloc?.add(PasswordChanged(password: BlocformItem(value: text)));
                        },
                      ),
                      
                      //- Mostrar errores de validación si existen
                      if (state.password.error != null)
                        Container(
                          margin: const EdgeInsets.only(top: 0, left: 20, right: 20),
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
                                  state.password.error!,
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

                      // Mostrar errores del backend si existen
                      if (state.errorMessage != null && !state.isLoading)
                        Container(
                          margin: const EdgeInsets.only(top: 10, left: 20, right: 20),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color.fromARGB(255, 255, 152, 0).withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Color.fromARGB(255, 255, 152, 0),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  state.errorMessage!,
                                  style: const TextStyle(
                                    color: Color.fromARGB(255, 255, 152, 0),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      // const SizedBox(height: 10),
                      
                      if (state.isLoading)
                        const CircularProgressIndicator(color: Colors.white)
                      else
                        DefaultButton(
                          text: 'Iniciar Sesión',
                          colorText: Colors.white,
                          onPressed: () {
                            bloc?.add(LoginSubmitted());
                          }
                        ),

                      BlocListener<LoginBloc, LoginState>(
                        listener: (context, state) {
                          if (state.isSuccess) {
                            // Clear any previous error states and navigate to home
                            Navigator.pushReplacementNamed(context, 'home');
                          }
                        },
                        child: const SizedBox.shrink(),
                      ),

                      // ─── Botones de navegación ───
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, 'forgot');
                        },
                        style: ButtonStyle(
                          overlayColor: MaterialStateProperty.all<Color>(
                            const Color.fromRGBO(13, 62, 91, 0.3)
                          ),
                          foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
                        ),
                        child: const Text('¿Olvidaste tu contraseña?'),
                      ),
                      
                      // ─── Botón de registro ───
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, 'register-as');
                        },
                        style: ButtonStyle(
                          overlayColor: MaterialStateProperty.all<Color>(
                            const Color.fromARGB(75, 3, 38, 58)
                          ),
                          foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
                        ),
                        child: const Text('¿No tienes una cuenta? Crea una'),
                      ),
                    ],
                  ),
                ),
              ),
              ),
            ],
          ),
        );
      },
    );
  }
}