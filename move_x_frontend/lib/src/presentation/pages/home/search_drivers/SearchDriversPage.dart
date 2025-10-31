import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_drivers/SearchDriversContent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_drivers/bloc/SearchDriversBloc.dart';

class SearchDriversPage extends StatelessWidget {
  const SearchDriversPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchDriversBloc(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Buscar Conductores',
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
        body: SearchDriversContent(),
      ),
    );
  }
}