import { IsNotEmpty, IsString, IsNumber, IsOptional, IsBoolean, Min, Matches } from 'class-validator';

export class CreateDisponibilidadDto {
  @IsString()
  @IsNotEmpty()
  puntoInicio: string;

  @IsOptional()
  @IsNumber()
  latitudInicio?: number;

  @IsOptional()
  @IsNumber()
  longitudInicio?: number;

  @IsString()
  @IsNotEmpty()
  puntoFinal: string;

  @IsOptional()
  @IsNumber()
  latitudFinal?: number;

  @IsOptional()
  @IsNumber()
  longitudFinal?: number;

  @IsOptional()
  @IsNumber()
  distanciaKm?: number;

  @IsOptional()
  @IsString()
  @Matches(/^([01]\d|2[0-3]):([0-5]\d)$/, { message: 'El horario debe estar en formato HH:mm' })
  horarioDesde?: string;

  @IsOptional()
  @IsString()
  @Matches(/^([01]\d|2[0-3]):([0-5]\d)$/, { message: 'El horario debe estar en formato HH:mm' })
  horarioHasta?: string;

  @IsOptional()
  @IsBoolean()
  lunes?: boolean;

  @IsOptional()
  @IsBoolean()
  martes?: boolean;

  @IsOptional()
  @IsBoolean()
  miercoles?: boolean;

  @IsOptional()
  @IsBoolean()
  jueves?: boolean;

  @IsOptional()
  @IsBoolean()
  viernes?: boolean;

  @IsOptional()
  @IsBoolean()
  sabado?: boolean;

  @IsOptional()
  @IsBoolean()
  domingo?: boolean;

  @IsOptional()
  @IsBoolean()
  todos?: boolean;

  @IsNumber()
  @Min(0)
  @IsNotEmpty()
  valorEstimadoFlete: number;

  @IsString()
  @IsNotEmpty()
  tipoVehiculo: string;

  @IsOptional()
  @IsString()
  caracteristicasVehiculo?: string;

  @IsOptional()
  @IsString()
  observaciones?: string;
}