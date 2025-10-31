import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/presentation/pages/home/trip_details/TripDetailsContent.dart';

class TripDetailsPage extends StatelessWidget {
  final Trip trip;

  const TripDetailsPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detalles del viaje',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.015,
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
      ),
      body: TripDetailsContent(trip: trip, empresaInfo: trip.empresaInfo),
    );
  }
}