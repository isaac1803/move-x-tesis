import { Controller, Get, Post, Body, Param, UseGuards, Query, Patch } from '@nestjs/common';
import { ViajesService } from './viajes.service';
import { SearchViajesDto } from './dto/search-viajes.dto';
import { SolicitarViajeDto } from './dto/solicitar-viaje.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';

@Controller('viajes')
export class ViajesController {
  constructor(private readonly viajesService: ViajesService) {}

  @Get('buscar')
  @UseGuards(JwtAuthGuard)
  async buscarViajes(@Query() searchDto: SearchViajesDto) {
    return this.viajesService.findAll(searchDto);
  }

  @Get('mis-viajes')
  @UseGuards(JwtAuthGuard)
  async getMisViajes(@CurrentUser() user: any) {
    return this.viajesService.getMisViajes(user.userId, user.role);
  }

  @Get('estadisticas')
  @UseGuards(JwtAuthGuard)
  async getEstadisticas(@CurrentUser() user: any) {
    return this.viajesService.getEstadisticas(user.userId, user.role);
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  async getDetalleViaje(@Param('id') id: string) {
    return this.viajesService.findOne(id);
  }

  @Post(':id/solicitar')
  @UseGuards(JwtAuthGuard)
  async solicitarViaje(
    @Param('id') id: string,
    @Body() solicitarDto: SolicitarViajeDto,
    @CurrentUser() user: any,
  ) {
    return this.viajesService.solicitarViaje(id, user.userId, solicitarDto.mensaje);
  }

  @Patch(':id/confirmar')
  @UseGuards(JwtAuthGuard)
  async confirmarViaje(@Param('id') id: string, @CurrentUser() user: any) {
    return this.viajesService.confirmarViaje(id, user.userId);
  }

  @Patch(':id/iniciar')
  @UseGuards(JwtAuthGuard)
  async iniciarViaje(@Param('id') id: string, @CurrentUser() user: any) {
    return this.viajesService.iniciarViaje(id, user.userId);
  }

  @Patch(':id/completar')
  @UseGuards(JwtAuthGuard)
  async completarViaje(@Param('id') id: string, @CurrentUser() user: any) {
    return this.viajesService.completarViaje(id, user.userId);
  }

  @Patch(':id/cancelar')
  @UseGuards(JwtAuthGuard)
  async cancelarViaje(
    @Param('id') id: string,
    @Body('motivo') motivo: string,
    @CurrentUser() user: any,
  ) {
    return this.viajesService.cancelarViaje(id, user.userId, motivo);
  }

  @Post('sync')
  @UseGuards(JwtAuthGuard)
  async syncViajes() {
    await this.viajesService.syncViajesFromCargas();
    return { message: 'Viajes sincronizados correctamente' };
  }
}