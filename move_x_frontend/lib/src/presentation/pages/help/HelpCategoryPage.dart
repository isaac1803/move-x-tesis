import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/models/HelpCategory.dart';
import 'package:move_x_frontend/src/presentation/pages/help/HelpCategoryContent.dart';

class HelpCategoryPage extends StatelessWidget {
  const HelpCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final category = ModalRoute.of(context)!.settings.arguments as HelpCategory;

    return Scaffold(
      appBar: AppBar(
        title: Text(category.title, style: TextStyle(color: Colors.white)),
        backgroundColor: Color.fromARGB(255, 07, 44, 66),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: HelpCategoryContent(category: category),
    );
  }
}