import { Injectable, NotFoundException, BadRequestException, Logger, Inject, forwardRef } from '@nestjs/common';
import { FirebaseService } from '../firebase/firebase.service';
import { NotificationsService } from '../notifications/notifications.service';
import { EnviarMensajeDto } from './dto/enviar-mensaje.dto';
import { TipoMensaje, ArchivoAdjunto } from './schemas/mensaje.schema';
import { NotificationType } from '../notifications/entities/notification.entity';
import * as admin from 'firebase-admin';

export interface Mensaje {
  id?: string;
  viajeId: string;
  remitenteId: string;
  remitenteNombre: string;
  remitenteTipo: string;
  destinatarioId: string;
  destinatarioNombre: string;
  destinatarioTipo: string;
  tipo: TipoMensaje;
  contenido: string;
  archivos: ArchivoAdjunto[];
  leido: boolean;
  leidoEn?: Date;
  createdAt?: Date;
  updatedAt?: Date;
}

export interface Conversacion {
  id?: string;
  viajeId: string;
  empresaId: string;
  empresaNombre: string;
  conductorId: string;
  conductorNombre: string;
  mensajesNoLeidosEmpresa: number;
  mensajesNoLeidosConductor: number;
  ultimoMensaje?: string;
  ultimoMensajeFecha?: Date;
  activa: boolean;
  bloqueada: boolean;
  motivoBloqueo?: string;
  createdAt?: Date;
  updatedAt?: Date;
}

@Injectable()
export class ChatService {
  private readonly logger = new Logger(ChatService.name);

  constructor(
    private firebaseService: FirebaseService,
    @Inject(forwardRef(() => NotificationsService))
    private notificationsService: NotificationsService,
  ) {}

  async enviarMensaje(
    remitenteId: string,
    remitenteNombre: string,
    remitenteTipo: string,
    dto: EnviarMensajeDto,
    archivos?: ArchivoAdjunto[],
  ): Promise<Mensaje> {
    const { viajeId, destinatarioId, contenido, tipo } = dto;

    try {
      // Buscar la conversación específica para este viaje y remitente
      let conversacion: Conversacion | null;

      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      if (remitenteTipo === 'empresa') {
        // Si el remitente es empresa, buscar la conversación con el destinatario (conductor)
        const snapshot = await conversacionesRef
          .where('viajeId', '==', viajeId)
          .where('conductorId', '==', destinatarioId)
          .limit(1)
          .get();

        conversacion = snapshot.empty ? null : { id: snapshot.docs[0].id, ...snapshot.docs[0].data() } as Conversacion;
      } else {
        // Si el remitente es conductor, buscar su conversación con la empresa
        const snapshot = await conversacionesRef
          .where('viajeId', '==', viajeId)
          .where('conductorId', '==', remitenteId)
          .limit(1)
          .get();

        conversacion = snapshot.empty ? null : { id: snapshot.docs[0].id, ...snapshot.docs[0].data() } as Conversacion;
      }

      if (!conversacion) {
        throw new NotFoundException('Conversación no encontrada para este viaje');
      }

      // Validar que la conversación no esté bloqueada
      if (conversacion.bloqueada && remitenteTipo === 'conductor') {
        throw new BadRequestException(
          conversacion.motivoBloqueo || 'Esta conversación ha sido bloqueada porque el viaje fue asignado a otro conductor'
        );
      }

      // Determinar el destinatario
      let destinatarioNombre: string;
      let destinatarioTipo: string;

      if (destinatarioId === conversacion.empresaId) {
        destinatarioNombre = conversacion.empresaNombre;
        destinatarioTipo = 'empresa';
      } else if (destinatarioId === conversacion.conductorId) {
        destinatarioNombre = conversacion.conductorNombre;
        destinatarioTipo = 'conductor';
      } else {
        throw new BadRequestException('El destinatario no es parte de este viaje');
      }

      // Crear el mensaje
      const mensaje: Mensaje = {
        viajeId,
        remitenteId,
        remitenteNombre,
        remitenteTipo,
        destinatarioId,
        destinatarioNombre,
        destinatarioTipo,
        tipo: tipo || (archivos && archivos.length > 0 ? TipoMensaje.IMAGEN : TipoMensaje.TEXTO),
        contenido,
        archivos: archivos || [],
        leido: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      // Guardar mensaje en Firestore
      const mensajesRef = this.firebaseService.getFirestore().collection('mensajes');
      const docRef = await mensajesRef.add({
        ...mensaje,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      const mensajeGuardado = { id: docRef.id, ...mensaje };

      // Actualizar la conversación
      await this.actualizarConversacion(viajeId, conversacion.conductorId, contenido, destinatarioTipo);

      // Enviar notificación push al destinatario
      try {
        await this.notificationsService.sendNotificationToUser(
          destinatarioId,
          `Nuevo mensaje de ${remitenteNombre}`,
          contenido.substring(0, 100),
          NotificationType.NEW_MESSAGE,
          {
            viajeId,
            conversacionId: conversacion.id,
            remitenteId,
            remitenteNombre,
          }
        );
      } catch (error) {
        this.logger.warn(`Failed to send push notification: ${error.message}`);
      }

      return mensajeGuardado;
    } catch (error) {
      this.logger.error(`Error enviando mensaje: ${error.message}`, error.stack);
      throw error;
    }
  }

  async obtenerMensajesViaje(
    viajeId: string,
    usuarioId: string,
    limit: number = 50,
    skip: number = 0
  ): Promise<Mensaje[]> {
    try {
      const mensajesRef = this.firebaseService.getFirestore().collection('mensajes');

      // Obtener mensajes donde el usuario es remitente o destinatario
      const snapshot = await mensajesRef
        .where('viajeId', '==', viajeId)
        .orderBy('createdAt', 'desc')
        .limit(limit)
        .offset(skip)
        .get();

      const mensajes = snapshot.docs
        .map(doc => ({ id: doc.id, ...doc.data() } as Mensaje))
        .filter(mensaje =>
          mensaje.remitenteId === usuarioId || mensaje.destinatarioId === usuarioId
        );

      return mensajes;
    } catch (error) {
      this.logger.error(`Error obteniendo mensajes: ${error.message}`, error.stack);
      throw error;
    }
  }

  async marcarComoLeido(mensajeIds: string[], usuarioId: string): Promise<void> {
    try {
      const batch = this.firebaseService.getFirestore().batch();
      const mensajesRef = this.firebaseService.getFirestore().collection('mensajes');

      for (const mensajeId of mensajeIds) {
        const mensajeDoc = await mensajesRef.doc(mensajeId).get();

        if (mensajeDoc.exists) {
          const mensaje = mensajeDoc.data() as Mensaje;

          if (mensaje.destinatarioId === usuarioId && !mensaje.leido) {
            batch.update(mensajesRef.doc(mensajeId), {
              leido: true,
              leidoEn: admin.firestore.FieldValue.serverTimestamp(),
            });
          }
        }
      }

      await batch.commit();

      // Actualizar contador de mensajes no leídos en la conversación
      if (mensajeIds.length > 0) {
        const primerMensajeDoc = await mensajesRef.doc(mensajeIds[0]).get();
        if (primerMensajeDoc.exists) {
          const mensaje = primerMensajeDoc.data() as Mensaje;
          const conductorId = mensaje.remitenteId === usuarioId ? mensaje.destinatarioId : mensaje.remitenteId;
          await this.actualizarContadorNoLeidos(mensaje.viajeId, conductorId);
        }
      }
    } catch (error) {
      this.logger.error(`Error marcando mensajes como leídos: ${error.message}`, error.stack);
      throw error;
    }
  }

  async obtenerConversacionesUsuario(usuarioId: string, usuarioTipo: string): Promise<Conversacion[]> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      let query = conversacionesRef.where('activa', '==', true);

      if (usuarioTipo === 'empresa') {
        query = query.where('empresaId', '==', usuarioId);
      } else {
        query = query.where('conductorId', '==', usuarioId);
      }

      const snapshot = await query.orderBy('ultimoMensajeFecha', 'desc').get();

      return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() } as Conversacion));
    } catch (error) {
      this.logger.error(`Error obteniendo conversaciones: ${error.message}`, error.stack);
      throw error;
    }
  }

  async iniciarConversacion(
    viajeId: string,
    empresaId: string,
    empresaNombre: string,
    conductorId: string,
    conductorNombre?: string,
  ): Promise<Conversacion> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      // Buscar conversación específica para este viaje y conductor
      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .where('conductorId', '==', conductorId)
        .limit(1)
        .get();

      if (!snapshot.empty) {
        return { id: snapshot.docs[0].id, ...snapshot.docs[0].data() } as Conversacion;
      }

      // Crear nueva conversación para este conductor y viaje
      const nuevaConversacion: Conversacion = {
        viajeId,
        empresaId,
        empresaNombre,
        conductorId,
        conductorNombre: conductorNombre || 'Conductor',
        mensajesNoLeidosEmpresa: 0,
        mensajesNoLeidosConductor: 0,
        activa: true,
        bloqueada: false,
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      const docRef = await conversacionesRef.add({
        ...nuevaConversacion,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return { id: docRef.id, ...nuevaConversacion };
    } catch (error) {
      this.logger.error(`Error iniciando conversación: ${error.message}`, error.stack);
      throw error;
    }
  }

  async obtenerConversacion(viajeId: string, conductorId: string): Promise<Conversacion> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .where('conductorId', '==', conductorId)
        .limit(1)
        .get();

      if (snapshot.empty) {
        throw new NotFoundException('Conversación no encontrada');
      }

      return { id: snapshot.docs[0].id, ...snapshot.docs[0].data() } as Conversacion;
    } catch (error) {
      this.logger.error(`Error obteniendo conversación: ${error.message}`, error.stack);
      throw error;
    }
  }

  async cerrarConversacion(viajeId: string, conductorId: string): Promise<void> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .where('conductorId', '==', conductorId)
        .limit(1)
        .get();

      if (!snapshot.empty) {
        await conversacionesRef.doc(snapshot.docs[0].id).update({
          activa: false,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      this.logger.error(`Error cerrando conversación: ${error.message}`, error.stack);
      throw error;
    }
  }

  async bloquearConversacionesNoAsignadas(viajeId: string, conductorAsignadoId: string): Promise<void> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .get();

      const batch = this.firebaseService.getFirestore().batch();

      snapshot.docs.forEach(doc => {
        const conversacion = doc.data() as Conversacion;
        if (conversacion.conductorId !== conductorAsignadoId) {
          batch.update(conversacionesRef.doc(doc.id), {
            bloqueada: true,
            motivoBloqueo: 'El viaje fue asignado a otro conductor. Ya no puedes enviar mensajes en esta conversación.',
            activa: false,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        }
      });

      await batch.commit();
    } catch (error) {
      this.logger.error(`Error bloqueando conversaciones: ${error.message}`, error.stack);
      throw error;
    }
  }

  async obtenerConversacionesPorViaje(viajeId: string): Promise<Conversacion[]> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .where('activa', '==', true)
        .orderBy('ultimoMensajeFecha', 'desc')
        .get();

      return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() } as Conversacion));
    } catch (error) {
      this.logger.error(`Error obteniendo conversaciones por viaje: ${error.message}`, error.stack);
      throw error;
    }
  }

  private async actualizarConversacion(
    viajeId: string,
    conductorId: string,
    ultimoMensaje: string,
    destinatarioTipo: string
  ): Promise<void> {
    try {
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .where('conductorId', '==', conductorId)
        .limit(1)
        .get();

      if (!snapshot.empty) {
        const updateData: any = {
          ultimoMensaje: ultimoMensaje.substring(0, 100),
          ultimoMensajeFecha: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        };

        if (destinatarioTipo === 'empresa') {
          updateData.mensajesNoLeidosEmpresa = admin.firestore.FieldValue.increment(1);
        } else {
          updateData.mensajesNoLeidosConductor = admin.firestore.FieldValue.increment(1);
        }

        await conversacionesRef.doc(snapshot.docs[0].id).update(updateData);
      }
    } catch (error) {
      this.logger.error(`Error actualizando conversación: ${error.message}`, error.stack);
      throw error;
    }
  }

  private async actualizarContadorNoLeidos(viajeId: string, conductorId: string): Promise<void> {
    try {
      const mensajesRef = this.firebaseService.getFirestore().collection('mensajes');

      // Contar mensajes no leídos para empresa
      const mensajesEmpresaSnapshot = await mensajesRef
        .where('viajeId', '==', viajeId)
        .where('destinatarioTipo', '==', 'empresa')
        .where('leido', '==', false)
        .get();

      const mensajesNoLeidosEmpresa = mensajesEmpresaSnapshot.size;

      // Contar mensajes no leídos para conductor
      const mensajesConductorSnapshot = await mensajesRef
        .where('viajeId', '==', viajeId)
        .where('destinatarioTipo', '==', 'conductor')
        .where('leido', '==', false)
        .get();

      const mensajesNoLeidosConductor = mensajesConductorSnapshot.size;

      // Actualizar conversación
      const conversacionesRef = this.firebaseService.getFirestore().collection('conversaciones');

      const snapshot = await conversacionesRef
        .where('viajeId', '==', viajeId)
        .where('conductorId', '==', conductorId)
        .limit(1)
        .get();

      if (!snapshot.empty) {
        await conversacionesRef.doc(snapshot.docs[0].id).update({
          mensajesNoLeidosEmpresa,
          mensajesNoLeidosConductor,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    } catch (error) {
      this.logger.error(`Error actualizando contador de no leídos: ${error.message}`, error.stack);
      throw error;
    }
  }

  async obtenerEstadisticas(viajeId: string): Promise<any> {
    try {
      const mensajesRef = this.firebaseService.getFirestore().collection('mensajes');

      const totalSnapshot = await mensajesRef
        .where('viajeId', '==', viajeId)
        .get();

      const totalMensajes = totalSnapshot.size;

      const imagenesSnapshot = await mensajesRef
        .where('viajeId', '==', viajeId)
        .where('tipo', '==', TipoMensaje.IMAGEN)
        .get();

      const mensajesConImagenes = imagenesSnapshot.size;

      return {
        totalMensajes,
        mensajesConImagenes,
        mensajesTexto: totalMensajes - mensajesConImagenes,
      };
    } catch (error) {
      this.logger.error(`Error obteniendo estadísticas: ${error.message}`, error.stack);
      throw error;
    }
  }
}
