import { PartialType } from '@nestjs/mapped-types';
import { CreateDisponibilidadDto } from './create-disponibilidad.dto';
import { IsEnum, IsOptional, IsBoolean } from 'class-validator';
import { EstadoDisponibilidad } from '../entities/disponibilidad.entity';

export class UpdateDisponibilidadDto extends PartialType(CreateDisponibilidadDto) {
  @IsOptional()
  @IsEnum(EstadoDisponibilidad)
  estado?: EstadoDisponibilidad;

  @IsOptional()
  @IsBoolean()
  activo?: boolean;
}