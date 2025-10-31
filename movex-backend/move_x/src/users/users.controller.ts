import {
  Controller,
  Get,
  Put,
  Body,
  UseGuards,
  Param,
  Patch,
  Query,
  Post,
  UseInterceptors,
  UploadedFile,
  BadRequestException
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { UsersService } from './users.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';
import { UpdateConductorProfileDto } from './dto/update-conductor-profile.dto';
import { UpdateUsuarioProfileDto } from './dto/update-usuario-profile.dto';
import { CambiarVerificacionDto } from './dto/cambiar-verificacion.dto';
import { multerConfig, multerConfigConductor } from '../common/config/multer.config';

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private usersService: UsersService) {}

  @Get('conductor/profile')
  async getConductorProfile(@CurrentUser() user: any) {
    return this.usersService.getConductorProfilePublic(user.userId, user.userId);
  }

  @Get('empresa/profile')
  async getEmpresaProfile(@CurrentUser() user: any) {
    return this.usersService.getEmpresaProfilePublic(user.userId, user.userId);
  }

  @Put('conductor/profile')
  async updateConductorProfile(
    @CurrentUser() user: any,
    @Body() updateDto: UpdateConductorProfileDto,
  ) {
    return this.usersService.updateConductorProfile(user.userId, updateDto, user.userId);
  }

  // Endpoint para ver perfil público de otro conductor
  @Get('conductor/:id/public')
  async getConductorPublicProfile(@Param('id') id: string, @CurrentUser() user: any) {
    return this.usersService.getConductorProfilePublic(id, user.userId);
  }

  // Endpoint para ver perfil público de otra empresa
  @Get('empresa/:id/public')
  async getEmpresaPublicProfile(@Param('id') id: string, @CurrentUser() user: any) {
    return this.usersService.getEmpresaProfilePublic(id, user.userId);
  }

  // ✅ NUEVO: Verificar conductor (cambiar a true)
  @Patch('conductor/:id/verificar')
  async verificarConductor(@Param('id') id: string) {
    return this.usersService.verificarConductor(id);
  }

  // ✅ NUEVO: Desverificar conductor (cambiar a false)
  @Patch('conductor/:id/desverificar')
  async desverificarConductor(@Param('id') id: string) {
    return this.usersService.desverificarConductor(id);
  }

  // ✅ NUEVO: Cambiar estado de verificación del conductor (true/false)
  @Patch('conductor/:id/cambiar-verificacion')
  async cambiarVerificacionConductor(
    @Param('id') id: string,
    @Body() cambiarDto: CambiarVerificacionDto,
  ) {
    return this.usersService.cambiarEstadoVerificacionConductor(id, cambiarDto.verificado);
  }

  // ✅ NUEVO: Verificar empresa (cambiar a true)
  @Patch('empresa/:id/verificar')
  async verificarEmpresa(@Param('id') id: string) {
    return this.usersService.verificarEmpresa(id);
  }

  // ✅ NUEVO: Desverificar empresa (cambiar a false)
  @Patch('empresa/:id/desverificar')
  async desverificarEmpresa(@Param('id') id: string) {
    return this.usersService.desverificarEmpresa(id);
  }

  // ✅ NUEVO: Cambiar estado de verificación de la empresa (true/false)
  @Patch('empresa/:id/cambiar-verificacion')
  async cambiarVerificacionEmpresa(
    @Param('id') id: string,
    @Body() cambiarDto: CambiarVerificacionDto,
  ) {
    return this.usersService.cambiarEstadoVerificacionEmpresa(id, cambiarDto.verificado);
  }

  // ✅ NUEVO: Estadísticas de verificación
  @Get('verificacion/estadisticas')
  async getEstadisticasVerificacion() {
    return this.usersService.getEstadisticasVerificacion();
  }

  // ✅ NUEVO: Listar conductores verificados/no verificados
  @Get('conductores/por-verificacion')
  async getConductoresByVerificacion(@Query('verificado') verificado: string) {
    const esVerificado = verificado === 'true';
    return this.usersService.getConductoresByVerificacion(esVerificado);
  }

  // ✅ NUEVO: Listar empresas verificadas/no verificadas
  @Get('empresas/por-verificacion')
  async getEmpresasByVerificacion(@Query('verificado') verificado: string) {
    const esVerificado = verificado === 'true';
    return this.usersService.getEmpresasByVerificacion(esVerificado);
  }

  // ✅ NUEVO: Subir logo de empresa
  @Post('empresa/logo')
  @UseInterceptors(FileInterceptor('logo', multerConfig))
  async subirLogoEmpresa(
    @CurrentUser() user: any,
    @UploadedFile() file: Express.Multer.File,
  ) {
    if (!file) {
      throw new BadRequestException('No se proporcionó ninguna imagen');
    }

    // Guardar la ruta en la base de datos
    const logoPath = `/uploads/logos/${file.filename}`;
    await this.usersService.actualizarLogoEmpresa(user.userId, logoPath);

    return {
      message: 'Logo actualizado exitosamente',
      logo: logoPath,
    };
  }

  // ✅ NUEVO: Subir foto de perfil de conductor
  @Post('conductor/foto-perfil')
  @UseInterceptors(FileInterceptor('fotoPerfil', multerConfigConductor))
  async subirFotoPerfilConductor(
    @CurrentUser() user: any,
    @UploadedFile() file: Express.Multer.File,
  ) {
    if (!file) {
      throw new BadRequestException('No se proporcionó ninguna imagen');
    }

    const fotoPath = `/uploads/conductores/${file.filename}`;
    await this.usersService.actualizarFotoPerfil(user.userId, fotoPath);

    return {
      message: 'Foto de perfil actualizada exitosamente',
      fotoPerfil: fotoPath,
    };
  }

  // ✅ NUEVO: Subir foto de vehículo
  @Post('conductor/foto-vehiculo')
  @UseInterceptors(FileInterceptor('fotoVehiculo', multerConfigConductor))
  async subirFotoVehiculoConductor(
    @CurrentUser() user: any,
    @UploadedFile() file: Express.Multer.File,
  ) {
    if (!file) {
      throw new BadRequestException('No se proporcionó ninguna imagen');
    }

    const fotoPath = `/uploads/conductores/${file.filename}`;
    await this.usersService.actualizarFotoVehiculo(user.userId, fotoPath);

    return {
      message: 'Foto de vehículo actualizada exitosamente',
      fotoVehiculo: fotoPath,
    };
  }

  // ✅ NUEVO: Actualizar calificación de empresa
  @Patch('empresa/:id/calificacion')
  async actualizarCalificacionEmpresa(
    @Param('id') id: string,
    @Body('calificacion') calificacion: number,
  ) {
    if (calificacion < 0 || calificacion > 5) {
      throw new BadRequestException('La calificación debe estar entre 0 y 5');
    }

    return this.usersService.actualizarCalificacionEmpresa(id, calificacion);
  }

  // ✅ NUEVO: Incrementar viajes de empresa
  @Patch('empresa/:id/incrementar-viajes')
  async incrementarViajesEmpresa(@Param('id') id: string) {
    return this.usersService.incrementarViajesEmpresa(id);
  }

  // ====================================
  // ENDPOINTS PARA USUARIO (PERSONA NATURAL)
  // ====================================

  @Get('usuario/profile')
  async getUsuarioProfile(@CurrentUser() user: any) {
    return this.usersService.getUsuarioProfilePublic(user.userId, user.userId);
  }

  @Put('usuario/profile')
  async updateUsuarioProfile(
    @CurrentUser() user: any,
    @Body() updateDto: UpdateUsuarioProfileDto,
  ) {
    return this.usersService.updateUsuarioProfile(user.userId, updateDto, user.userId);
  }

  // Endpoint para ver perfil público de otro usuario
  @Get('usuario/:id/public')
  async getUsuarioPublicProfile(@Param('id') id: string, @CurrentUser() user: any) {
    return this.usersService.getUsuarioProfilePublic(id, user.userId);
  }

  // Verificar usuario
  @Patch('usuario/:id/verificar')
  async verificarUsuario(@Param('id') id: string) {
    return this.usersService.verificarUsuario(id);
  }

  // Desverificar usuario
  @Patch('usuario/:id/desverificar')
  async desverificarUsuario(@Param('id') id: string) {
    return this.usersService.desverificarUsuario(id);
  }

  // Cambiar estado de verificación del usuario
  @Patch('usuario/:id/cambiar-verificacion')
  async cambiarVerificacionUsuario(
    @Param('id') id: string,
    @Body() cambiarDto: CambiarVerificacionDto,
  ) {
    return this.usersService.cambiarEstadoVerificacionUsuario(id, cambiarDto.verificado);
  }

  // Subir foto de perfil de usuario
  @Post('usuario/foto-perfil')
  @UseInterceptors(FileInterceptor('fotoPerfil', multerConfigConductor))
  async subirFotoPerfilUsuario(
    @CurrentUser() user: any,
    @UploadedFile() file: Express.Multer.File,
  ) {
    if (!file) {
      throw new BadRequestException('No se proporcionó ninguna imagen');
    }

    const fotoPath = `/uploads/conductores/${file.filename}`;
    await this.usersService.actualizarFotoPerfilUsuario(user.userId, fotoPath);

    return {
      message: 'Foto de perfil actualizada exitosamente',
      fotoPerfil: fotoPath,
    };
  }

  // Actualizar calificación de usuario
  @Patch('usuario/:id/calificacion')
  async actualizarCalificacionUsuario(
    @Param('id') id: string,
    @Body('calificacion') calificacion: number,
  ) {
    if (calificacion < 0 || calificacion > 5) {
      throw new BadRequestException('La calificación debe estar entre 0 y 5');
    }

    return this.usersService.actualizarCalificacionUsuario(id, calificacion);
  }

  // Incrementar viajes de usuario
  @Patch('usuario/:id/incrementar-viajes')
  async incrementarViajesUsuario(@Param('id') id: string) {
    return this.usersService.incrementarViajesUsuario(id);
  }

  // Listar usuarios verificados/no verificados
  @Get('usuarios/por-verificacion')
  async getUsuariosByVerificacion(@Query('verificado') verificado: string) {
    const esVerificado = verificado === 'true';
    return this.usersService.getUsuariosByVerificacion(esVerificado);
  }

  // ====================================
  // ENDPOINTS PARA INFORMACIÓN RESUMIDA
  // ====================================

  // Información resumida del conductor
  @Get('conductor/:id/info-resumida')
  async getConductorInfoResumida(@Param('id') id: string) {
    return this.usersService.getConductorInfoResumida(id);
  }

  // Información resumida de la empresa
  @Get('empresa/:id/info-resumida')
  async getEmpresaInfoResumida(@Param('id') id: string) {
    return this.usersService.getEmpresaInfoResumida(id);
  }

  // Información resumida del usuario (persona natural)
  @Get('usuario/:id/info-resumida')
  async getUsuarioInfoResumida(@Param('id') id: string) {
    return this.usersService.getUsuarioInfoResumida(id);
  }

  // Información resumida desde User (detecta automáticamente el tipo)
  @Get(':id/info-resumida')
  async getUserInfoResumida(@Param('id') id: string) {
    return this.usersService.getUserInfoResumida(id);
  }
}