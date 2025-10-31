import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/user_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/profile/ProfileContent.dart';
import 'package:move_x_frontend/src/presentation/pages/profile/bloc/profile_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileBloc(
        UserRepository(AuthStorageService()),
        AuthStorageService(),
      ),
      child: Scaffold(
        body: ProfileContent(),
      ),
    );
  }
}