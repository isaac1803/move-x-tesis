import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_disponibility/bloc/PublishDisponibilityBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_disponibility/PublishDisponibilityContent.dart';

class PublishDisponibilityPage extends StatelessWidget {
  const PublishDisponibilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PublishDisponibilityBloc(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Publicar Disponibilidad',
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
          toolbarHeight: 60,
        ),
        body: const PublishDisponibilityContent(),
      ),
    );
  }
}