import { PartialType } from '@nestjs/mapped-types';
import { CreateCargaDto } from './create-carga.dto';
import { IsEnum, IsOptional } from 'class-validator';
import { EstadoCarga } from '../entities/carga.entity';

export class UpdateCargaDto extends PartialType(CreateCargaDto) {
  @IsOptional()
  @IsEnum(EstadoCarga)
  estado?: EstadoCarga;
}