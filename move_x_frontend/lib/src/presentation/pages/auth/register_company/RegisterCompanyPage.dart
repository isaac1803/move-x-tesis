import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_company/bloc/RegisterCompanyBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/register_company/RegisterCompanyContent.dart';

class RegisterCompanyPage extends StatelessWidget {
  const RegisterCompanyPage({super.key});

 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registrar Compañía',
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
        create: (_) => RegisterCompanyBloc(),
        child: const SafeArea(
          child: RegisterCompanyContent(),
        ),
      ),
    );
  }
}