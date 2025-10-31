import { IsBoolean, IsNotEmpty } from 'class-validator';

export class CambiarVerificacionDto {
  @IsBoolean()
  @IsNotEmpty()
  verificado: boolean;
}