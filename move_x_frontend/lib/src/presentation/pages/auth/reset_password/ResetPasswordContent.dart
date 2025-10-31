import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultPasswordFieldWithAlert.dart';

class ResetPasswordContent extends StatefulWidget {
  const ResetPasswordContent({super.key});

  @override
  State<ResetPasswordContent> createState() => _ResetPasswordContentState();
}

class _ResetPasswordContentState extends State<ResetPasswordContent> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  String? _passwordError;
  String? _confirmPasswordError;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _passwordFocusNode.addListener(_onPasswordFocusChange);
    _confirmPasswordFocusNode.addListener(_onConfirmPasswordFocusChange);
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocusNode.hasFocus) {
      _validatePassword();
    }
  }

  void _onConfirmPasswordFocusChange() {
    if (!_confirmPasswordFocusNode.hasFocus) {
      _validateConfirmPassword();
    }
  }

  bool _isPasswordValid(String password) {
    if (password.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(password)) return false;
    if (!RegExp(r'[0-9]').hasMatch(password)) return false;
    return true;
  }

  void _validatePassword() {
    setState(() {
      _passwordError = null;
      String password = _passwordController.text;

      if (password.isNotEmpty && !_isPasswordValid(password)) {
        _passwordError =
            'La contraseña debe tener al menos 8 caracteres, una mayúscula y un número';
      }
    });
  }

  void _validateConfirmPassword() {
    setState(() {
      _confirmPasswordError = null;
      String password = _passwordController.text;
      String confirmPassword = _confirmPasswordController.text;

      if (confirmPassword.isNotEmpty && password != confirmPassword) {
        _confirmPasswordError = 'Las contraseñas no coinciden';
      }
    });
  }

  void _validateOnSubmit() {
    setState(() {
      _passwordError = null;
      _confirmPasswordError = null;

      String password = _passwordController.text;
      String confirmPassword = _confirmPasswordController.text;

      if (password.isEmpty) {
        _passwordError = 'La contraseña es requerida';
      } else if (!_isPasswordValid(password)) {
        _passwordError =
            'La contraseña debe tener al menos 8 caracteres, una mayúscula y un número';
      }

      if (confirmPassword.isEmpty) {
        _confirmPasswordError = 'Confirma tu contraseña';
      } else if (password != confirmPassword) {
        _confirmPasswordError = 'Las contraseñas no coinciden';
      }
    });
  }

  bool _isFormValid() {
    return _passwordError == null &&
        _confirmPasswordError == null &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty;
  }

  void _savePassword() async {
    // Validar completamente antes de enviar
    _validateOnSubmit();
    
    if (!_isFormValid()) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    // Show success message and navigate back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Contraseña restablecida exitosamente')),
    );

    Navigator.of(context).pushNamedAndRemoveUntil('login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        //! Cuerpo de la página.
        body: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [
                Color.fromRGBO(255, 255, 255, 1),
                Color.fromRGBO(214, 235, 238, 1)
              ],
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 20),
                  Text(
                    'Por favor digite la nueva contraseña, asegúrese de que sea segura y fácil de recordar.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Focus(
                    focusNode: _passwordFocusNode,
                    child: DefaultPasswordFieldWithAlert(
                      text: 'Digita tu nueva contraseña',
                      icon: Icons.lock,
                      onChanged: (text) {
                        // Limpiar error mientras escribe
                        if (_passwordError != null) {
                          setState(() {
                            _passwordError = null;
                          });
                        }
                      },
                      controller: _passwordController,
                    ),
                  ),
                  if (_passwordError != null)
                    Padding( padding: EdgeInsets.only(left: 20, top: 8),
                      child: Text(
                        _passwordError!,
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  // SizedBox(height: 20),
                  Focus(
                    focusNode: _confirmPasswordFocusNode,
                    child: DefaultPasswordFieldWithAlert(
                      text: 'Repite la nueva contraseña',
                      icon: Icons.lock,
                      onChanged: (text) {
                        // Limpiar error mientras escribe
                        if (_confirmPasswordError != null) {
                          setState(() {
                            _confirmPasswordError = null;
                          });
                        }
                      },
                      controller: _confirmPasswordController,
                    ),
                  ),
                  if (_confirmPasswordError != null)
                    Padding(
                      padding: EdgeInsets.only(left: 20, top: 8),
                      child: Text(
                        _confirmPasswordError!,
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  SizedBox(height: 10),
                  _isLoading
                      ? CircularProgressIndicator()
                      : DefaultButton(
                          text: 'Guardar',
                          colorText: Colors.white,
                          onPressed: _savePassword,
                        ),
                ],
              ),
            ),
          ),
        )
    );
  }

  @override
  void dispose() {
    _passwordFocusNode.removeListener(_onPasswordFocusChange);
    _confirmPasswordFocusNode.removeListener(_onConfirmPasswordFocusChange);
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
