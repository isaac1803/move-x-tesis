import 'package:equatable/equatable.dart';

abstract class ProfileCompanyEvent extends Equatable {
  const ProfileCompanyEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfileCompany extends ProfileCompanyEvent {}

class Logout extends ProfileCompanyEvent {}