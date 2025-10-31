class BlocformItem {
  final String value;
  final String? error;    //Dejamos que sea opcional debido a que no siempre se va a digitar un valor de error

//Constructor de la clase BlocformItem que recibe los valores de value y error
  const BlocformItem({
    this.value = '',
    this.error
    });

    BlocformItem copyWith({
      String? value,
      String? error
    }){
       return BlocformItem(
      value: value ?? this.value,
      error: error ?? this.error
     );
  }
}