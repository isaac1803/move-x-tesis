import { IsEmail, IsNotEmpty, IsString, MinLength, IsDateString, Matches, IsOptional } from 'class-validator';

export class RegisterAdministradorDto {
  @IsString()
  @IsNotEmpty()
  nombres: string;

  @IsString()
  @IsNotEmpty()
  apellidos: string;

  @IsString()
  @IsNotEmpty()
  numeroDocumento: string;

  @IsDateString()
  @IsNotEmpty()
  fechaNacimiento: string;

  @IsEmail()
  @IsNotEmpty()
  email: string;

  @IsString()
  @IsNotEmpty()
  direccion: string;

  @IsString()
  @IsNotEmpty()
  @Matches(/^[0-9]{10}$/, { message: 'El celular debe tener 10 dígitos' })
  celular: string;

  @IsString()
  @MinLength(8)
  @IsNotEmpty()
  password: string;

  @IsString()
  @IsNotEmpty()
  confirmarPassword: string;

  // Campos específicos de administrador
  @IsString()
  @IsOptional()
  cargo?: string;

  @IsString()
  @IsOptional()
  departamento?: string;
}
