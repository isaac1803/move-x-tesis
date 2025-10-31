export class CreateUsuarioDto {
  email: string;
  password: string;
  nombres: string;
  apellidos: string;
  numeroDocumento: string;
  fechaNacimiento: string; // ISO date string
  direccion: string;
  celular: string;
}
