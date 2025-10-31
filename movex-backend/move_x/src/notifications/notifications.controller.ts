import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { RegisterTokenDto } from './dto/register-token.dto';
import { SendNotificationDto, SendTopicNotificationDto } from './dto/send-notification.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';

@Controller('notifications')
@UseGuards(JwtAuthGuard)
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  /**
   * Registra un device token para recibir notificaciones push
   */
  @Post('register-token')
  @HttpCode(HttpStatus.OK)
  async registerToken(
    @CurrentUser() user: any,
    @Body() dto: RegisterTokenDto,
  ) {
    const deviceToken = await this.notificationsService.registerToken(user.userId, dto);

    // Suscribir al usuario a los topics correspondientes
    await this.notificationsService.subscribeUserToTopics(user.userId, user.role);

    return {
      message: 'Token registrado exitosamente',
      deviceToken,
    };
  }

  /**
   * Desregistra un device token
   */
  @Delete('unregister-token')
  @HttpCode(HttpStatus.OK)
  async unregisterToken(
    @CurrentUser() user: any,
    @Body('token') token: string,
  ) {
    await this.notificationsService.unregisterToken(user.userId, token);
    return {
      message: 'Token eliminado exitosamente',
    };
  }

  /**
   * Envía una notificación a uno o varios usuarios
   */
  @Post('send')
  @HttpCode(HttpStatus.OK)
  async sendNotification(@Body() dto: SendNotificationDto) {
    const result = await this.notificationsService.sendNotification(dto);
    return {
      message: 'Notificación enviada',
      ...result,
    };
  }

  /**
   * Envía una notificación a un topic
   */
  @Post('send-topic')
  @HttpCode(HttpStatus.OK)
  async sendTopicNotification(@Body() dto: SendTopicNotificationDto) {
    const result = await this.notificationsService.sendTopicNotification(dto);
    return {
      message: 'Notificación de topic enviada',
      ...result,
    };
  }

  /**
   * Obtiene las notificaciones del usuario actual
   */
  @Get()
  async getNotifications(
    @CurrentUser() user: any,
    @Query('limit') limit?: string,
    @Query('offset') offset?: string,
    @Query('onlyUnread') onlyUnread?: string,
  ) {
    const limitNum = limit ? parseInt(limit, 10) : 50;
    const offsetNum = offset ? parseInt(offset, 10) : 0;
    const onlyUnreadBool = onlyUnread === 'true';

    return this.notificationsService.getUserNotifications(
      user.userId,
      limitNum,
      offsetNum,
      onlyUnreadBool,
    );
  }

  /**
   * Obtiene el conteo de notificaciones no leídas
   */
  @Get('unread-count')
  async getUnreadCount(@CurrentUser() user: any) {
    const count = await this.notificationsService.getUnreadCount(user.userId);
    return { count };
  }

  /**
   * Marca una notificación como leída
   */
  @Patch(':id/read')
  async markAsRead(
    @CurrentUser() user: any,
    @Param('id') notificationId: string,
  ) {
    const notification = await this.notificationsService.markAsRead(
      notificationId,
      user.userId,
    );
    return {
      message: 'Notificación marcada como leída',
      notification,
    };
  }

  /**
   * Marca todas las notificaciones como leídas
   */
  @Patch('mark-all-read')
  @HttpCode(HttpStatus.OK)
  async markAllAsRead(@CurrentUser() user: any) {
    await this.notificationsService.markAllAsRead(user.userId);
    return {
      message: 'Todas las notificaciones marcadas como leídas',
    };
  }

  /**
   * Elimina una notificación
   */
  @Delete(':id')
  async deleteNotification(
    @CurrentUser() user: any,
    @Param('id') notificationId: string,
  ) {
    await this.notificationsService.deleteNotification(notificationId, user.userId);
    return {
      message: 'Notificación eliminada',
    };
  }

  /**
   * Obtiene los tokens registrados del usuario
   */
  @Get('my-tokens')
  async getMyTokens(@CurrentUser() user: any) {
    const tokens = await this.notificationsService.getUserTokens(user.userId);
    return { tokens };
  }

  /**
   * Suscribe al usuario a un topic específico
   */
  @Post('subscribe-topic/:topic')
  @HttpCode(HttpStatus.OK)
  async subscribeToTopic(
    @CurrentUser() user: any,
    @Param('topic') topic: string,
  ) {
    await this.notificationsService.subscribeUserToTopics(user.userId, topic);
    return {
      message: `Suscrito al topic ${topic}`,
    };
  }

  /**
   * Desuscribe al usuario de un topic específico
   */
  @Delete('unsubscribe-topic/:topic')
  @HttpCode(HttpStatus.OK)
  async unsubscribeFromTopic(
    @CurrentUser() user: any,
    @Param('topic') topic: string,
  ) {
    await this.notificationsService.unsubscribeUserFromTopic(user.userId, topic);
    return {
      message: `Desuscrito del topic ${topic}`,
    };
  }
}
