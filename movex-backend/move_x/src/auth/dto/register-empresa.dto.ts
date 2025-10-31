import { IsEmail, IsNotEmpty, IsString, MinLength, IsDateString, Matches } from 'class-validator';

export class RegisterEmpresaDto {
  @IsString()
  @IsNotEmpty()
  nombreEmpresa: string;

  @IsString()
  @IsNotEmpty()
  razonSocial: string;

  @IsString()
  @IsNotEmpty()
  nit: string;

  @IsDateString()
  @IsNotEmpty()
  fechaMatricula: string;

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
  @IsNotEmpty()
  tipoSociedad: string;

  @IsString()
  @IsNotEmpty()
  nombreRepresentanteLegal: string;

  @IsString()
  @IsNotEmpty()
  cedulaRepresentanteLegal: string;

  @IsString()
  @MinLength(8)
  @IsNotEmpty()
  password: string;

  @IsString()
  @IsNotEmpty()
  confirmarPassword: string;
}