import { IsArray, IsString } from 'class-validator';

export class MarcarLeidoDto {
  @IsArray()
  @IsString({ each: true })
  mensajeIds: string[];
}
