import 'package:equatable/equatable.dart';

class ProfileState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final Map<String, dynamic>? userData;
  final bool hasData;

  const ProfileState({
    this.isLoading = false,
    this.errorMessage,
    this.userData,
    this.hasData = false,
  }) : super();

  ProfileState copyWith({
    bool? isLoading,
    String? errorMessage,
    Map<String, dynamic>? userData,
    bool? hasData,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      userData: userData ?? this.userData,
      hasData: hasData ?? this.hasData,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, userData, hasData];
}