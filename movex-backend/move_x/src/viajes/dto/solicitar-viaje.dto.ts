import { IsNotEmpty, IsString, IsOptional } from 'class-validator';

export class SolicitarViajeDto {
  @IsString()
  @IsNotEmpty()
  viajeId: string;

  @IsOptional()
  @IsString()
  mensaje?: string;
}