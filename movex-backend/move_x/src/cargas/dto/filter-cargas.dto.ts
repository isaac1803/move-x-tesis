import { IsOptional, IsString, IsEnum, IsDateString } from 'class-validator';
import { EstadoCarga, TipoCarga } from '../entities/carga.entity';

export class FilterCargasDto {
  @IsOptional()
  @IsString()
  ciudadOrigen?: string;

  @IsOptional()
  @IsString()
  ciudadDestino?: string;

  @IsOptional()
  @IsString()
  tipoVehiculo?: string;

  @IsOptional()
  @IsString()
  tipoCarroceria?: string;

  @IsOptional()
  @IsEnum(TipoCarga)
  tipoCarga?: TipoCarga;

  @IsOptional()
  @IsEnum(EstadoCarga)
  estado?: EstadoCarga;

  @IsOptional()
  @IsDateString()
  fechaDesde?: string;

  @IsOptional()
  @IsDateString()
  fechaHasta?: string;
}