import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
  UseInterceptors,
  UploadedFiles,
  BadRequestException,
  Patch,
} from '@nestjs/common';
import { FilesInterceptor } from '@nestjs/platform-express';
import { ChatService } from './chat.service';
import { EnviarMensajeDto } from './dto/enviar-mensaje.dto';
import { MarcarLeidoDto } from './dto/marcar-leido.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';
import { multerConfigChat } from '../common/config/multer.config';
import { ArchivoAdjunto } from './schemas/mensaje.schema';

@Controller('chat')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private readonly chatService: ChatService) {}

  @Post('mensaje')
  async enviarMensaje(
    @CurrentUser() user: any,
    @Body() dto: EnviarMensajeDto,
  ) {
    // Determinar el tipo de usuario
    const usuarioTipo = user.role; // 'conductor', 'empresa', 'usuario'
    const usuarioNombre = user.nombre || user.email;

    return this.chatService.enviarMensaje(
      user.userId,
      usuarioNombre,
      usuarioTipo,
      dto,
    );
  }

  @Post('mensaje/con-imagenes')
  @UseInterceptors(FilesInterceptor('imagenes', 5, multerConfigChat))
  async enviarMensajeConImagenes(
    @CurrentUser() user: any,
    @Body() dto: EnviarMensajeDto,
    @UploadedFiles() files: Express.Multer.File[],
  ) {
    if (!files || files.length === 0) {
      throw new BadRequestException('No se proporcionaron imágenes');
    }

    // Validar que sean imágenes
    const archivosValidos = files.filter(file =>
      file.mimetype.startsWith('image/')
    );

    if (archivosValidos.length === 0) {
      throw new BadRequestException('Solo se permiten archivos de imagen');
    }

    // Preparar los archivos adjuntos
    const archivos: ArchivoAdjunto[] = archivosValidos.map(file => ({
      url: `/uploads/chat/${file.filename}`,
      tipo: file.mimetype,
      nombre: file.originalname,
      tamano: file.size,
    }));

    const usuarioTipo = user.role;
    const usuarioNombre = user.nombre || user.email;

    return this.chatService.enviarMensaje(
      user.userId,
      usuarioNombre,
      usuarioTipo,
      dto,
      archivos,
    );
  }

  @Get('viaje/:viajeId/mensajes')
  async obtenerMensajes(
    @CurrentUser() user: any,
    @Param('viajeId') viajeId: string,
    @Query('limit') limit?: string,
    @Query('skip') skip?: string,
  ) {
    const limitNum = limit ? parseInt(limit, 10) : 50;
    const skipNum = skip ? parseInt(skip, 10) : 0;

    return this.chatService.obtenerMensajesViaje(viajeId, user.userId, limitNum, skipNum);
  }

  @Patch('mensajes/marcar-leido')
  async marcarComoLeido(
    @CurrentUser() user: any,
    @Body() dto: MarcarLeidoDto,
  ) {
    await this.chatService.marcarComoLeido(dto.mensajeIds, user.userId);
    return { message: 'Mensajes marcados como leídos' };
  }

  @Get('mis-conversaciones')
  async obtenerMisConversaciones(@CurrentUser() user: any) {
    const usuarioTipo = user.role;
    return this.chatService.obtenerConversacionesUsuario(user.userId, usuarioTipo);
  }

  @Get('conversacion/:viajeId')
  async obtenerConversacion(
    @CurrentUser() user: any,
    @Param('viajeId') viajeId: string,
  ) {
    return this.chatService.obtenerConversacion(viajeId, user.userId);
  }

  @Post('conversacion/iniciar')
  async iniciarConversacion(
    @Body('viajeId') viajeId: string,
    @Body('empresaId') empresaId: string,
    @Body('empresaNombre') empresaNombre: string,
    @Body('conductorId') conductorId: string,
    @Body('conductorNombre') conductorNombre?: string,
  ) {
    if (!conductorId) {
      throw new BadRequestException('conductorId es requerido');
    }

    return this.chatService.iniciarConversacion(
      viajeId,
      empresaId,
      empresaNombre,
      conductorId,
      conductorNombre,
    );
  }

  @Patch('conversacion/:viajeId/cerrar')
  async cerrarConversacion(
    @CurrentUser() user: any,
    @Param('viajeId') viajeId: string,
  ) {
    await this.chatService.cerrarConversacion(viajeId, user.userId);
    return { message: 'Conversación cerrada' };
  }

  @Get('viaje/:viajeId/estadisticas')
  async obtenerEstadisticas(@Param('viajeId') viajeId: string) {
    return this.chatService.obtenerEstadisticas(viajeId);
  }

  @Post('viaje/:viajeId/bloquear-conversaciones')
  async bloquearConversacionesNoAsignadas(
    @Param('viajeId') viajeId: string,
    @Body('conductorAsignadoId') conductorAsignadoId: string,
  ) {
    if (!conductorAsignadoId) {
      throw new BadRequestException('conductorAsignadoId es requerido');
    }

    await this.chatService.bloquearConversacionesNoAsignadas(viajeId, conductorAsignadoId);
    return { message: 'Conversaciones de conductores no asignados bloqueadas exitosamente' };
  }

  @Get('viaje/:viajeId/conversaciones')
  async obtenerConversacionesPorViaje(@Param('viajeId') viajeId: string) {
    return this.chatService.obtenerConversacionesPorViaje(viajeId);
  }
}
