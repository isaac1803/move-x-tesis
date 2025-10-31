import { Controller, Get, Post, Body, Put, Param, Delete, UseGuards, Query, Patch } from '@nestjs/common';
import { CargasService } from './cargas.service';
import { CreateCargaDto } from './dto/create-carga.dto';
import { UpdateCargaDto } from './dto/update-carga.dto';
import { FilterCargasDto } from './dto/filter-cargas.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../auth/decorators/current-user.decorator';
import { EstadoCarga } from './entities/carga.entity';

@Controller('cargas')
@UseGuards(JwtAuthGuard)
export class CargasController {
  constructor(private readonly cargasService: CargasService) {}

  @Post()
  create(@Body() createCargaDto: CreateCargaDto, @CurrentUser() user: any) {
    return this.cargasService.create(createCargaDto, user.userId);
  }

  @Get()
  findAll(@Query() filterDto: FilterCargasDto) {
    return this.cargasService.findAll(filterDto);
  }

  @Get('disponibles')
  findDisponibles() {
    return this.cargasService.findDisponibles();
  }

  @Get('mis-cargas')
  findMisCargas(@CurrentUser() user: any) {
    if (user.role === 'empresa') {
      return this.cargasService.findByEmpresa(user.userId);
    } else if (user.role === 'conductor') {
      return this.cargasService.findByConductor(user.userId);
    }
  }

  @Get('estadisticas')
  getEstadisticas(@CurrentUser() user: any) {
    return this.cargasService.getEstadisticas(user.userId, user.role);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.cargasService.findOne(id);
  }

  @Put(':id')
  update(
    @Param('id') id: string,
    @Body() updateCargaDto: UpdateCargaDto,
    @CurrentUser() user: any,
  ) {
    return this.cargasService.update(id, updateCargaDto, user.userId);
  }

  @Patch(':id/solicitar')
  solicitarCarga(
    @Param('id') id: string,
    @CurrentUser() user: any,
  ) {
    return this.cargasService.solicitarCarga(id, user.userId);
  }

  @Patch(':id/asignar/:conductorId')
  asignarConductor(
    @Param('id') id: string,
    @Param('conductorId') conductorId: string,
    @CurrentUser() user: any,
  ) {
    return this.cargasService.asignarConductor(id, conductorId, user.userId);
  }

  @Patch(':id/estado')
  cambiarEstado(
    @Param('id') id: string,
    @Body('estado') estado: EstadoCarga,
    @CurrentUser() user: any,
  ) {
    return this.cargasService.cambiarEstado(id, estado, user.userId);
  }

  @Delete(':id')
  remove(@Param('id') id: string, @CurrentUser() user: any) {
    return this.cargasService.remove(id, user.userId);
  }
}