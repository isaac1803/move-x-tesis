import 'package:move_x_frontend/src/presentation/utils/BlocFormItem.dart';

abstract class LoginEvent {
  const LoginEvent();
}

class LoginInitEvent extends LoginEvent {}
 

class EmailChanged extends LoginEvent {
    
    final BlocformItem email;

    EmailChanged({required this.email});
}

class PasswordChanged extends LoginEvent {
    // final String password;
    final BlocformItem password;

    PasswordChanged({required this.password});
}

// class FormSubmit extends LoginEvent {}

class LoginSubmitted extends LoginEvent {}

class ClearErrorMessage extends LoginEvent {
  const ClearErrorMessage();
}

class ResetLoginState extends LoginEvent {
  const ResetLoginState();
}