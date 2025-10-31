import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

export type ConversacionDocument = Conversacion & Document;

@Schema({ timestamps: true })
export class Conversacion {
  @Prop({ required: true })
  viajeId: string;

  @Prop({ required: true })
  empresaId: string;

  @Prop({ required: true })
  empresaNombre: string;

  @Prop({ required: true })
  conductorId: string;

  @Prop()
  conductorNombre: string;

  @Prop({ default: 0 })
  mensajesNoLeidosEmpresa: number;

  @Prop({ default: 0 })
  mensajesNoLeidosConductor: number;

  @Prop()
  ultimoMensaje: string;

  @Prop()
  ultimoMensajeFecha: Date;

  @Prop({ default: true })
  activa: boolean;

  @Prop({ default: false })
  bloqueada: boolean;

  @Prop()
  motivoBloqueo: string;
}

export const ConversacionSchema = SchemaFactory.createForClass(Conversacion);

// Índice compuesto único para permitir múltiples conversaciones por viaje
// pero una sola conversación por combinación viaje+conductor
ConversacionSchema.index({ viajeId: 1, conductorId: 1 }, { unique: true });
ConversacionSchema.index({ empresaId: 1, activa: 1 });
ConversacionSchema.index({ conductorId: 1, activa: 1 });
