import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_driver/bloc/RegisterDriverBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_driver/RegisterDriverContent.dart';

class RegisterDriverPage extends StatelessWidget {
  const RegisterDriverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registrar Conductor',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          color: Colors.white,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: const Color.fromARGB(255, 07, 44, 66),
      ),
      body: BlocProvider(
        create: (_) => RegisterDriverBloc(),
        child: const SafeArea(
          child: RegisterDriverContent(),
        ),
      ),
    );
  }
}