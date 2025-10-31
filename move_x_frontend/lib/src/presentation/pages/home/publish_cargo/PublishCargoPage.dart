
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_cargo/bloc/PublishCargoBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_cargo/PublishCargoContent.dart';
// import 'PublishCargoBloc.dart';
// import 'PublishCargoContent.dart';

class PublishCargoPage extends StatelessWidget {
  const PublishCargoPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authStorageService = AuthStorageService();
    return BlocProvider(
      create: (_) => PublishCargoBloc(authStorageService),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Publicar Carga'),
        ),
        body: const PublishCargoContent(),
      ),
    );
  }
}
