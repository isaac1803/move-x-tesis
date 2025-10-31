import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/user_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/profile_company/ProfileCompanyContent.dart';
import 'package:move_x_frontend/src/presentation/pages/profile_company/bloc/ProfileCompanyBloc.dart';

class ProfileCompanyPage extends StatelessWidget {
  const ProfileCompanyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ProfileCompanyBloc(
          UserRepository(AuthStorageService()),
          AuthStorageService(),
        );
      },
      child: Scaffold(
        body: ProfileCompanyContent(),
      ),
    );
  }
}