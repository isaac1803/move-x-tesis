import { Injectable, Logger, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { DeviceToken } from './entities/device-token.entity';
import { Notification, NotificationType } from './entities/notification.entity';
import { FirebaseService } from '../firebase/firebase.service';
import { RegisterTokenDto } from './dto/register-token.dto';
import { SendNotificationDto, SendTopicNotificationDto } from './dto/send-notification.dto';
import { User } from '../users/entities/user.entity';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    @InjectRepository(DeviceToken)
    private deviceTokenRepository: Repository<DeviceToken>,
    @InjectRepository(Notification)
    private notificationRepository: Repository<Notification>,
    private firebaseService: FirebaseService,
  ) {}

  /**
   * Registra o actualiza un device token para un usuario
   */
  async registerToken(userId: string, dto: RegisterTokenDto): Promise<DeviceToken> {
    try {
      // Buscar si ya existe el token para este usuario
      let deviceToken = await this.deviceTokenRepository.findOne({
        where: {
          user: { id: userId },
          token: dto.token
        },
        relations: ['user'],
      });

      if (deviceToken) {
        // Actualizar el token existente
        deviceToken.platform = dto.platform;
        if (dto.deviceInfo) {
          deviceToken.deviceInfo = dto.deviceInfo;
        }
        deviceToken.active = true;
        deviceToken.updatedAt = new Date();
      } else {
        // Crear un nuevo token
        deviceToken = this.deviceTokenRepository.create({
          user: { id: userId } as User,
          token: dto.token,
          platform: dto.platform,
          deviceInfo: dto.deviceInfo,
          active: true,
        });
      }

      const savedToken = await this.deviceTokenRepository.save(deviceToken);
      this.logger.log(`Device token registered for user ${userId}`);

      // Suscribir al topic según el rol del usuario
      // Esto lo puedes hacer cuando tengas la info del usuario
      // await this.subscribeUserToTopics(userId, [dto.token]);

      return savedToken;
    } catch (error) {
      this.logger.error(`Error registering device token: ${error.message}`, error.stack);
      throw new BadRequestException('Error al registrar el token del dispositivo');
    }
  }

  /**
   * Desregistra un device token
   */
  async unregisterToken(userId: string, token: string): Promise<void> {
    try {
      const result = await this.deviceTokenRepository.delete({
        user: { id: userId },
        token,
      });

      if (result.affected === 0) {
        throw new NotFoundException('Token no encontrado');
      }

      this.logger.log(`Device token unregistered for user ${userId}`);
    } catch (error) {
      this.logger.error(`Error unregistering device token: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Obtiene todos los tokens activos de un usuario
   */
  async getUserTokens(userId: string): Promise<DeviceToken[]> {
    return this.deviceTokenRepository.find({
      where: {
        user: { id: userId },
        active: true,
      },
    });
  }

  /**
   * Envía una notificación a uno o varios usuarios
   */
  async sendNotification(dto: SendNotificationDto): Promise<any> {
    try {
      if (!dto.userIds || dto.userIds.length === 0) {
        throw new BadRequestException('Se requiere al menos un usuario destinatario');
      }

      // Obtener los tokens de los usuarios
      const deviceTokens = await this.deviceTokenRepository.find({
        where: {
          user: { id: In(dto.userIds) },
          active: true,
        },
        relations: ['user'],
      });

      if (deviceTokens.length === 0) {
        this.logger.warn(`No se encontraron tokens activos para los usuarios especificados`);
        return { success: false, message: 'No hay dispositivos registrados para estos usuarios' };
      }

      const tokens = deviceTokens.map(dt => dt.token);

      // Enviar notificación push usando Firebase
      const notification = {
        title: dto.title,
        body: dto.body,
      };

      const data = {
        type: dto.type || NotificationType.GENERAL,
        ...dto.data,
      };

      let response;
      if (tokens.length === 1) {
        response = await this.firebaseService.sendPushNotification(tokens[0], notification, data);
      } else {
        response = await this.firebaseService.sendMulticastNotification(tokens, notification, data);
      }

      // Guardar notificaciones en la base de datos
      const notifications = dto.userIds.map(userId =>
        this.notificationRepository.create({
          user: { id: userId } as User,
          title: dto.title,
          body: dto.body,
          type: dto.type || NotificationType.GENERAL,
          data: dto.data,
          sent: true,
          sentAt: new Date(),
          read: false,
        })
      );

      await this.notificationRepository.save(notifications);

      this.logger.log(`Notification sent to ${tokens.length} devices`);

      return {
        success: true,
        sentCount: tokens.length,
        response,
      };
    } catch (error) {
      this.logger.error(`Error sending notification: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Envía una notificación a un usuario específico
   */
  async sendNotificationToUser(
    userId: string,
    title: string,
    body: string,
    type: NotificationType = NotificationType.GENERAL,
    data?: any
  ): Promise<any> {
    return this.sendNotification({
      userIds: [userId],
      title,
      body,
      type,
      data,
    });
  }

  /**
   * Envía una notificación a un topic
   */
  async sendTopicNotification(dto: SendTopicNotificationDto): Promise<any> {
    try {
      const notification = {
        title: dto.title,
        body: dto.body,
      };

      const data = {
        type: dto.type || NotificationType.GENERAL,
        ...dto.data,
      };

      const response = await this.firebaseService.sendTopicNotification(
        dto.topic,
        notification,
        data
      );

      this.logger.log(`Topic notification sent to ${dto.topic}`);

      return {
        success: true,
        topic: dto.topic,
        response,
      };
    } catch (error) {
      this.logger.error(`Error sending topic notification: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Obtiene las notificaciones de un usuario
   */
  async getUserNotifications(
    userId: string,
    limit: number = 50,
    offset: number = 0,
    onlyUnread: boolean = false
  ): Promise<{ notifications: Notification[], total: number }> {
    const where: any = { user: { id: userId } };
    if (onlyUnread) {
      where.read = false;
    }

    const [notifications, total] = await this.notificationRepository.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      take: limit,
      skip: offset,
    });

    return { notifications, total };
  }

  /**
   * Marca una notificación como leída
   */
  async markAsRead(notificationId: string, userId: string): Promise<Notification> {
    const notification = await this.notificationRepository.findOne({
      where: {
        id: notificationId,
        user: { id: userId }
      },
    });

    if (!notification) {
      throw new NotFoundException('Notificación no encontrada');
    }

    if (!notification.read) {
      notification.read = true;
      notification.readAt = new Date();
      await this.notificationRepository.save(notification);
    }

    return notification;
  }

  /**
   * Marca todas las notificaciones de un usuario como leídas
   */
  async markAllAsRead(userId: string): Promise<void> {
    await this.notificationRepository.update(
      { user: { id: userId }, read: false },
      { read: true, readAt: new Date() }
    );
  }

  /**
   * Elimina una notificación
   */
  async deleteNotification(notificationId: string, userId: string): Promise<void> {
    const result = await this.notificationRepository.delete({
      id: notificationId,
      user: { id: userId },
    });

    if (result.affected === 0) {
      throw new NotFoundException('Notificación no encontrada');
    }
  }

  /**
   * Cuenta las notificaciones no leídas de un usuario
   */
  async getUnreadCount(userId: string): Promise<number> {
    return this.notificationRepository.count({
      where: {
        user: { id: userId },
        read: false,
      },
    });
  }

  /**
   * Suscribe los tokens de un usuario a topics según su rol
   */
  async subscribeUserToTopics(userId: string, userRole: string): Promise<void> {
    try {
      const deviceTokens = await this.getUserTokens(userId);

      if (deviceTokens.length === 0) {
        this.logger.warn(`No tokens found for user ${userId} to subscribe to topics`);
        return;
      }

      const tokens = deviceTokens.map(dt => dt.token);

      // Suscribir según el rol del usuario
      let topic = '';
      if (userRole === 'conductor') {
        topic = 'conductores';
      } else if (userRole === 'empresa') {
        topic = 'empresas';
      } else if (userRole === 'administrador') {
        topic = 'administradores';
      }

      if (topic) {
        await this.firebaseService.subscribeToTopic(tokens, topic);
        this.logger.log(`User ${userId} subscribed to topic: ${topic}`);
      }

      // Suscribir a topic general para todos los usuarios
      await this.firebaseService.subscribeToTopic(tokens, 'all_users');
    } catch (error) {
      this.logger.error(`Error subscribing user to topics: ${error.message}`, error.stack);
    }
  }

  /**
   * Desuscribe los tokens de un usuario de un topic
   */
  async unsubscribeUserFromTopic(userId: string, topic: string): Promise<void> {
    try {
      const deviceTokens = await this.getUserTokens(userId);

      if (deviceTokens.length === 0) {
        this.logger.warn(`No tokens found for user ${userId} to unsubscribe from topic`);
        return;
      }

      const tokens = deviceTokens.map(dt => dt.token);
      await this.firebaseService.unsubscribeFromTopic(tokens, topic);

      this.logger.log(`User ${userId} unsubscribed from topic: ${topic}`);
    } catch (error) {
      this.logger.error(`Error unsubscribing user from topic: ${error.message}`, error.stack);
    }
  }

  /**
   * Limpia tokens inválidos o expirados
   */
  async cleanupInvalidTokens(): Promise<void> {
    try {
      // Aquí podrías implementar lógica para eliminar tokens que ya no son válidos
      // Por ejemplo, tokens que llevan mucho tiempo sin usarse
      const threeMonthsAgo = new Date();
      threeMonthsAgo.setMonth(threeMonthsAgo.getMonth() - 3);

      const result = await this.deviceTokenRepository.delete({
        updatedAt: In([threeMonthsAgo]),
        active: false,
      });

      this.logger.log(`Cleaned up ${result.affected} invalid tokens`);
    } catch (error) {
      this.logger.error(`Error cleaning up tokens: ${error.message}`, error.stack);
    }
  }
}
