import { IsEmail, IsNotEmpty, IsString, MinLength, IsDateString, Matches, IsOptional, IsNumber, Min, Max } from 'class-validator';

export class RegisterConductorDto {
  @IsString()
  @IsNotEmpty()
  nombres: string;

  @IsString()
  @IsNotEmpty()
  apellidos: string;

  @IsDateString()
  @IsNotEmpty()
  fechaNacimiento: string;

  @IsString()
  @IsNotEmpty()
  numeroDocumento: string;

  @IsEmail()
  @IsNotEmpty()
  email: string;

  @IsString()
  @IsNotEmpty()
  lugarResidencia: string;

  @IsString()
  @IsNotEmpty()
  @Matches(/^(\+57)?[0-9]{10}$/, { message: 'El celular debe tener 10 dígitos o incluir +57' })
  celular: string;

  // Información del vehículo (opcional en registro inicial)
  @IsOptional()
  @IsString()
  tipoVehiculo?: string;

  @IsOptional()
  @IsString()
  tipoCarroceria?: string;

  @IsOptional()
  @IsNumber()
  peso?: number;

  @IsOptional()
  @IsNumber()
  volumen?: number;

  @IsOptional()
  @IsString()
  dimensiones?: string;

  @IsString()
  @MinLength(8)
  @IsNotEmpty()
  password: string;

  @IsString()
  @IsNotEmpty()
  confirmarPassword: string;
}