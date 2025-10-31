import { IsOptional, IsString, IsEnum } from 'class-validator';
import { EstadoDisponibilidad } from '../entities/disponibilidad.entity';

export class FilterDisponibilidadDto {
  @IsOptional()
  @IsString()
  puntoInicio?: string;

  @IsOptional()
  @IsString()
  puntoFinal?: string;

  @IsOptional()
  @IsString()
  tipoVehiculo?: string;

  @IsOptional()
  @IsEnum(EstadoDisponibilidad)
  estado?: EstadoDisponibilidad;

  @IsOptional()
  @IsString()
  dia?: string; // lunes, martes, etc.
}