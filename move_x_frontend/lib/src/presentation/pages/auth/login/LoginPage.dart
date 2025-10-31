import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/LoginContent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginState.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  LoginBloc? _bloc; //! Definimos el bloc de "LoginBloc" y acepta valor null

    @override
  void initState() {
    super.initState();
    // ✅ Resetear el estado del login cuando se carga la página
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _bloc != null) {
        _bloc!.add(const ResetLoginState());
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    //! Inicializamos el bloc de "LoginBloc"
    _bloc = BlocProvider.of<LoginBloc>(context);

    return Scaffold(
      // backgroundColor: Color.fromRGBO(30, 105, 151, 1),
      body: BlocBuilder<LoginBloc, LoginState>( //pasa LoginBloc.dart y LoginState.dart
        builder: (context, state) {
          return LoginContent(_bloc);
        },
      ), //! Pasamos el bloc como parámetro),
    );
  }
}
