import { IsString, IsNotEmpty, IsOptional, IsEnum } from 'class-validator';
import { TipoMensaje } from '../schemas/mensaje.schema';

export class EnviarMensajeDto {
  @IsString()
  @IsNotEmpty()
  viajeId: string;

  @IsString()
  @IsNotEmpty()
  destinatarioId: string;

  @IsEnum(TipoMensaje)
  @IsOptional()
  tipo?: TipoMensaje;

  @IsString()
  @IsNotEmpty()
  contenido: string;
}
