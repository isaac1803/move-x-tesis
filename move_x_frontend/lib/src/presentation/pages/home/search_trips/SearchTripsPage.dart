import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/search_trips_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_trips/SearchTripsContent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_trips/bloc/search_trips_bloc.dart';

class SearchTripsPage extends StatelessWidget {
  const SearchTripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchTripsBloc(
        SearchTripsRepository(AuthStorageService()),
        AuthStorageService(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Buscar Viajes',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            color: Colors.white,
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          backgroundColor: Color.fromARGB(255, 07, 44, 66),
          toolbarHeight: 60,
        ),
        body: SearchTripsContent(),
      ),
    );
  }
}