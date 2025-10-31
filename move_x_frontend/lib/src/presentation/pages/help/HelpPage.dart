import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/pages/help/HelpContent.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HelpContent(),
    );
  }
}