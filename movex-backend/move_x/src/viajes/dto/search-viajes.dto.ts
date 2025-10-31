import { IsOptional, IsString, IsNumber, Min } from 'class-validator';

export class SearchViajesDto {
  @IsOptional()
  @IsString()
  buscar?: string; // Búsqueda general

  @IsOptional()
  @IsString()
  origen?: string;

  @IsOptional()
  @IsString()
  destino?: string;

  @IsOptional()
  @IsNumber()
  @Min(0)
  peso?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  volumen?: number;

  @IsOptional()
  @IsString()
  tipoVehiculo?: string;

  @IsOptional()
  @IsString()
  tipoCarroceria?: string;

  @IsOptional()
  @IsString()
  calificaciones?: string; // "alta", "media", "baja"

  @IsOptional()
  @IsString()
  tipoMercancia?: string;
}