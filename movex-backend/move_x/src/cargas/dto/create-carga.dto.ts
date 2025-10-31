import { IsNotEmpty, IsString, IsNumber, IsOptional, IsEnum, IsDateString, Min } from 'class-validator';
import { TipoCarga } from '../entities/carga.entity';

export class CreateCargaDto {
  @IsString()
  @IsNotEmpty()
  ciudadOrigen: string;

  @IsOptional()
  @IsNumber()
  latitudOrigen?: number;

  @IsOptional()
  @IsNumber()
  longitudOrigen?: number;

  @IsString()
  @IsNotEmpty()
  ciudadDestino: string;

  @IsOptional()
  @IsNumber()
  latitudDestino?: number;

  @IsOptional()
  @IsNumber()
  longitudDestino?: number;

  @IsOptional()
  @IsNumber()
  distanciaKm?: number;

  @IsString()
  @IsNotEmpty()
  tipoVehiculo: string;

  @IsString()
  @IsNotEmpty()
  tipoCarroceria: string;

  @IsEnum(TipoCarga)
  @IsNotEmpty()
  tipoCarga: TipoCarga;

  @IsNumber()
  @Min(0)
  @IsNotEmpty()
  peso: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  ancho?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  alto?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  largo?: number;

  @IsDateString()
  @IsNotEmpty()
  fechaViaje: string;

  @IsNumber()
  @Min(0)
  @IsNotEmpty()
  valorEstimado: number;

  @IsOptional()
  @IsString()
  observaciones?: string;
}