import 'package:equatable/equatable.dart';

class ProfileCompanyState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final Map<String, dynamic>? userData;
  final bool hasData;

  const ProfileCompanyState({
    this.isLoading = false,
    this.errorMessage,
    this.userData,
    this.hasData = false,
  }) : super();

  ProfileCompanyState copyWith({
    bool? isLoading,
    String? errorMessage,
    Map<String, dynamic>? userData,
    bool? hasData,
  }) {
    return ProfileCompanyState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      userData: userData ?? this.userData,
      hasData: hasData ?? this.hasData,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, userData, hasData];
}