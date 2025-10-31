import { Controller, Get, Post, Body, Put, Param, Delete, UseGuards, Query, Patch } from '@nestjs/common';
import { DisponibilidadService } from './disponibilidad.service';
import { CreateDisponibilidadDto } from './dto/create-disponibilidad.dto';
import { UpdateDisponibilidadDto } from './dto/update-disponibilidad.dto';
import { FilterDisponibilidadDto } from './dto/filter-disponibilidad.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';
import { EstadoDisponibilidad } from './entities/disponibilidad.entity';

@Controller('disponibilidad')
@UseGuards(JwtAuthGuard)
export class DisponibilidadController {
  constructor(private readonly disponibilidadService: DisponibilidadService) {}

  @Post()
  create(@Body() createDto: CreateDisponibilidadDto, @CurrentUser() user: any) {
    return this.disponibilidadService.create(createDto, user.userId);
  }

  @Get()
  findAll(@Query() filterDto: FilterDisponibilidadDto) {
    return this.disponibilidadService.findAll(filterDto);
  }

  @Get('disponibles')
  findDisponibles() {
    return this.disponibilidadService.findDisponibles();
  }

  @Get('mis-disponibilidades')
  findMisDisponibilidades(@CurrentUser() user: any) {
    return this.disponibilidadService.findByConductor(user.userId);
  }

  @Get('estadisticas')
  getEstadisticas(@CurrentUser() user: any) {
    return this.disponibilidadService.getEstadisticas(user.userId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.disponibilidadService.findOne(id);
  }

  @Get(':id/dias')
  getDiasDisponibles(@Param('id') id: string) {
    return this.disponibilidadService.getDiasDisponibles(id);
  }

  @Put(':id')
  update(
    @Param('id') id: string,
    @Body() updateDto: UpdateDisponibilidadDto,
    @CurrentUser() user: any,
  ) {
    return this.disponibilidadService.update(id, updateDto, user.userId);
  }

  @Patch(':id/estado')
  cambiarEstado(
    @Param('id') id: string,
    @Body('estado') estado: EstadoDisponibilidad,
    @CurrentUser() user: any,
  ) {
    return this.disponibilidadService.cambiarEstado(id, estado, user.userId);
  }

  @Patch(':id/desactivar')
  desactivar(@Param('id') id: string, @CurrentUser() user: any) {
    return this.disponibilidadService.desactivar(id, user.userId);
  }

  @Delete(':id')
  remove(@Param('id') id: string, @CurrentUser() user: any) {
    return this.disponibilidadService.remove(id, user.userId);
  }
}