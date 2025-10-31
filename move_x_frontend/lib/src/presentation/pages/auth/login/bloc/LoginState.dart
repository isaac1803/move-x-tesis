import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/presentation/utils/BlocFormItem.dart';

class LoginState extends Equatable{
  
  //- Se DEFINEN LAS VARIABLES del formulario que van a cambiar de estado y su tipo de dato.
  final BlocformItem email;               //!Estas variables capturan tantp el valor del campo del formulario como el valor de error que se definió en BlocFormItem.dart.
  final BlocformItem password;            //!Estas variables capturan tanto el valor del campo del formulario como el valor de error que se definió en BlocFormItem.dart.
  final GlobalKey<FormState>? formKey;    //?Esta variable siempre debe ir ya que es quien se encarga de manejar el estado del formulario
  final bool isLoading;                 //?Esta variable es para manejar el estado de carga del formulario, por ejemplo cuando se envía la información a la base de datos.
  final bool isSuccess;                 //?Esta variable es para manejar el estado de éxito del formulario, por ejemplo cuando se envía la información a la base de datos y se recibe una respuesta exitosa.
  final String? errorMessage;            //?Esta variable es para manejar el estado de error del formulario, por ejemplo cuando se envía la información a la base de datos y se recibe una respuesta de error.

//- Se les ASIGNA UN VALOR crea un constructor que recibe los campos del formulario y se les asigna un valor por defecto ''.
  const LoginState({
    this.email = const BlocformItem(),              //?Se le asigna un valor por defecto vacío, sin errores iniciales.
    this.password = const BlocformItem(),      //?Se le asigna un valor por defecto vacío, sin errores iniciales.
    this.formKey,                                                                  // Aquí no se le asigna un valor por defecto ya que es un campo opcional. que lo definimos en la linea 10.
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage
  });

  LoginState copyWith({                                                  
    BlocformItem? email,                                                          //? También se modifica para adaptarlo a los cambios realizados.
    BlocformItem? password,                                                       //? También se modifica para adaptarlo a los cambios realizados.
    GlobalKey<FormState>? formKey,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool clearSuccess = false,
  }){
    return LoginState(
      email: email ?? this.email, //?Si el email enviado/capturado desde el ususario es nulo se le asigna el valor de this.email del constructor.
      password: password ?? this.password,
      formKey: formKey,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: clearSuccess ? false : (isSuccess ?? this.isSuccess),
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    ); 
  }

//! Se sobreescribe el método "props" para que pueda comparar los campos del formulario y saber si son iguales o no.
// @override
// List<Object?> get props => [email, password];

@override
List<Object?> get props => [email, password, formKey, isLoading, isSuccess, errorMessage];

}