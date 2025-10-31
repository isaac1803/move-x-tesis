export class CreateConductorDto {
  email: string;
  password: string;
  nombres: string;
  apellidos: string;
  fechaNacimiento: string; // ISO date string
  numeroDocumento: string;
  lugarResidencia: string;
  celular: string;
}
