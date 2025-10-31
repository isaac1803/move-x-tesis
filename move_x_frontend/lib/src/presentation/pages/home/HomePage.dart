import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/pages/home/HomeContent.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeContent(),
    );
  }
}