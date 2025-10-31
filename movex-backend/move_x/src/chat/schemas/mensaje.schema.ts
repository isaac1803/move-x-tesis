import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type MensajeDocument = Mensaje & Document;

export enum TipoMensaje {
  TEXTO = 'texto',
  IMAGEN = 'imagen',
}


@Schema({ _id: false })
export class ArchivoAdjunto {
  @Prop({ required: true })
  url: string;

  @Prop({ required: true })
  tipo: string; // image/jpeg, image/png, etc.

  @Prop()
  nombre: string;

  @Prop()
  tamano: number; // en bytes
}

export const ArchivoAdjuntoSchema = SchemaFactory.createForClass(ArchivoAdjunto);

@Schema({ timestamps: true })
export class Mensaje {
  @Prop({ required: true })
  viajeId: string;

  @Prop({ required: true })
  remitenteId: string;

  @Prop({ required: true })
  remitenteNombre: string;

  @Prop({ required: true })
  remitenteTipo: string; // 'conductor', 'empresa', 'usuario'

  @Prop({ required: true })
  destinatarioId: string;

  @Prop({ required: true })
  destinatarioNombre: string;

  @Prop({ required: true })
  destinatarioTipo: string; // 'conductor', 'empresa', 'usuario'

  @Prop({ required: true, enum: TipoMensaje, default: TipoMensaje.TEXTO })
  tipo: TipoMensaje;

  @Prop({ required: true })
  contenido: string;

  @Prop({ type: [ArchivoAdjuntoSchema], default: [] })
  archivos: ArchivoAdjunto[];

  @Prop({ default: false })
  leido: boolean;

  @Prop()
  leidoEn: Date;
}

export const MensajeSchema = SchemaFactory.createForClass(Mensaje);

// Índices para optimizar consultas
MensajeSchema.index({ viajeId: 1, createdAt: -1 });
MensajeSchema.index({ remitenteId: 1, destinatarioId: 1 });
MensajeSchema.index({ leido: 1 });
