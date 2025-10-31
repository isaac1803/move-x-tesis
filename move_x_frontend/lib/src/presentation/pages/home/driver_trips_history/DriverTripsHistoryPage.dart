import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/my_driver_trips_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/bloc/DriverTripsHistoryBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/DriverTripsHistoryContent.dart';

class DriverTripsHistoryPage extends StatelessWidget {
  const DriverTripsHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DriverTripsHistoryBloc(
        DriverTripsHistoryRepository(context.read<AuthStorageService>()),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Mis Viajes',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color.fromARGB(255, 07, 44, 66),
          leading: IconButton(
            color: Colors.white,
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF8FAFF),
                Color(0xFFE8F4FD),
              ],
            ),
          ),
          child: const DriverTripsHistoryContent(),
        ),
      ),
    );
  }
}