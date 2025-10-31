import { Injectable, NotFoundException, ForbiddenException, BadRequestException, UnauthorizedException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Disponibilidad, EstadoDisponibilidad } from './entities/disponibilidad.entity';
import { CreateDisponibilidadDto } from './dto/create-disponibilidad.dto';
import { UpdateDisponibilidadDto } from './dto/update-disponibilidad.dto';
import { FilterDisponibilidadDto } from './dto/filter-disponibilidad.dto';
import { UsersService } from '../users/users.service';

@Injectable()
export class DisponibilidadService {
  constructor(
    @InjectRepository(Disponibilidad)
    private disponibilidadRepository: Repository<Disponibilidad>,
    private usersService: UsersService,
  ) {}

  // ✅ VALIDACIÓN 7: Solo conductores pueden publicar disponibilidad
  async create(createDto: CreateDisponibilidadDto, userId: string): Promise<Disponibilidad> {
    const user = await this.usersService.findById(userId);

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Usuario inactivo');
    }

    // Verificar que sea un conductor
    if (user.role !== 'conductor') {
      throw new ForbiddenException('Solo los conductores pueden publicar disponibilidad');
    }

    // Obtener información del conductor
    const conductorProfile = await this.usersService.getConductorProfile(userId);

    if (!conductorProfile) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    // Si "todos" está activado, poner todos los días en true
    let diasDisponibilidad = {
      lunes: createDto.lunes || false,
      martes: createDto.martes || false,
      miercoles: createDto.miercoles || false,
      jueves: createDto.jueves || false,
      viernes: createDto.viernes || false,
      sabado: createDto.sabado || false,
      domingo: createDto.domingo || false,
      todos: createDto.todos || false,
    };

    if (createDto.todos) {
      diasDisponibilidad = {
        lunes: true,
        martes: true,
        miercoles: true,
        jueves: true,
        viernes: true,
        sabado: true,
        domingo: true,
        todos: true,
      };
    }

    const tipoVehiculo = createDto.tipoVehiculo || conductorProfile.informacionVehiculo?.tipoVehiculo || 'No especificado';

    const disponibilidad = this.disponibilidadRepository.create({
      ...createDto,
      ...diasDisponibilidad,
      conductor: user,
      tipoVehiculo,
      estado: EstadoDisponibilidad.DISPONIBLE,
      activo: true,
    });

    return this.disponibilidadRepository.save(disponibilidad);
  }

  // Búsqueda pública - sin información sensible del conductor
  async findAll(filterDto?: FilterDisponibilidadDto): Promise<Disponibilidad[]> {
    const query = this.disponibilidadRepository.createQueryBuilder('disponibilidad')
      .leftJoinAndSelect('disponibilidad.conductor', 'conductor')
      .select([
        'disponibilidad.id',
        'disponibilidad.puntoInicio',
        'disponibilidad.puntoFinal',
        'disponibilidad.distanciaKm',
        'disponibilidad.horarioDesde',
        'disponibilidad.horarioHasta',
        'disponibilidad.lunes',
        'disponibilidad.martes',
        'disponibilidad.miercoles',
        'disponibilidad.jueves',
        'disponibilidad.viernes',
        'disponibilidad.sabado',
        'disponibilidad.domingo',
        'disponibilidad.todos',
        'disponibilidad.valorEstimadoFlete',
        'disponibilidad.tipoVehiculo',
        'disponibilidad.caracteristicasVehiculo',
        'disponibilidad.observaciones',
        'disponibilidad.estado',
        'disponibilidad.createdAt',
        // ✅ VALIDACIÓN 18: Ocultar info sensible del conductor
        'conductor.id',
      ])
      .where('disponibilidad.activo = :activo', { activo: true });

    // Aplicar filtros...
    if (filterDto?.puntoInicio) {
      query.andWhere('disponibilidad.puntoInicio LIKE :inicio', { inicio: `%${filterDto.puntoInicio}%` });
    }

    if (filterDto?.puntoFinal) {
      query.andWhere('disponibilidad.puntoFinal LIKE :final', { final: `%${filterDto.puntoFinal}%` });
    }

    if (filterDto?.tipoVehiculo) {
      query.andWhere('disponibilidad.tipoVehiculo = :tipoVehiculo', { tipoVehiculo: filterDto.tipoVehiculo });
    }

    if (filterDto?.estado) {
      query.andWhere('disponibilidad.estado = :estado', { estado: filterDto.estado });
    }

    if (filterDto?.dia) {
      const dia = filterDto.dia.toLowerCase();
      if (['lunes', 'martes', 'miercoles', 'jueves', 'viernes', 'sabado', 'domingo'].includes(dia)) {
        query.andWhere(`disponibilidad.${dia} = :valor`, { valor: true });
      }
    }

    query.orderBy('disponibilidad.createdAt', 'DESC');

    return query.getMany();
  }

  async findOne(id: string): Promise<Disponibilidad> {
    const disponibilidad = await this.disponibilidadRepository.findOne({
      where: { id },
      relations: ['conductor'],
    });

    if (!disponibilidad) {
      throw new NotFoundException('Disponibilidad no encontrada');
    }

    return disponibilidad;
  }

  // ✅ VALIDACIÓN 8: Conductores solo ven sus propias disponibilidades
  async findByConductor(userId: string): Promise<Disponibilidad[]> {
    const user = await this.usersService.findById(userId);

    if (!user || user.role !== 'conductor') {
      throw new ForbiddenException('Acceso denegado');
    }

    return this.disponibilidadRepository.find({
      where: { conductor: { id: userId } },
      order: { createdAt: 'DESC' },
    });
  }

  async findDisponibles(): Promise<any[]> {
    const disponibilidades = await this.disponibilidadRepository.find({
      where: {
        estado: EstadoDisponibilidad.DISPONIBLE,
        activo: true,
      },
      relations: ['conductor'],
      order: { createdAt: 'DESC' },
    });

    // Enriquecer con información del conductor
    const disponibilidadesEnriquecidas = await Promise.all(
      disponibilidades.map(async (disp) => {
        let conductorInfo: {
          id: string;
          nombre: string;
          calificacion: number;
          totalViajes: number;
          verificado: boolean;
          fotoPerfil: string | null;
        } = {
          id: disp.conductor.id,
          nombre: 'Conductor',
          calificacion: 0,
          totalViajes: 0,
          verificado: false,
          fotoPerfil: null,
        };

        try {
          const conductorProfile = await this.usersService.getConductorProfile(disp.conductor.id);
          if (conductorProfile) {
            conductorInfo = {
              id: disp.conductor.id,
              nombre: `${conductorProfile.nombres} ${conductorProfile.apellidos}`,
              calificacion: conductorProfile.calificacion || 0,
              totalViajes: conductorProfile.totalViajes || 0,
              verificado: conductorProfile.verificado || false,
              fotoPerfil: conductorProfile.fotoPerfil || null,
            };
          }
        } catch (e) {
          // Mantener valores por defecto si falla
        }

        return {
          id: disp.id,
          puntoInicio: disp.puntoInicio,
          puntoFinal: disp.puntoFinal,
          distanciaKm: disp.distanciaKm,
          horarioDesde: disp.horarioDesde,
          horarioHasta: disp.horarioHasta,
          lunes: disp.lunes,
          martes: disp.martes,
          miercoles: disp.miercoles,
          jueves: disp.jueves,
          viernes: disp.viernes,
          sabado: disp.sabado,
          domingo: disp.domingo,
          todos: disp.todos,
          valorEstimadoFlete: disp.valorEstimadoFlete,
          tipoVehiculo: disp.tipoVehiculo,
          caracteristicasVehiculo: disp.caracteristicasVehiculo,
          observaciones: disp.observaciones,
          estado: disp.estado,
          createdAt: disp.createdAt,
          conductor: conductorInfo,
        };
      })
    );

    return disponibilidadesEnriquecidas;
  }

  // ✅ VALIDACIÓN 8 y 9: Solo el dueño puede actualizar y no si está ocupado
  async update(id: string, updateDto: UpdateDisponibilidadDto, userId: string): Promise<Disponibilidad> {
    const disponibilidad = await this.findOne(id);

    // Verificar que el usuario sea el dueño
    if (disponibilidad.conductor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para actualizar esta disponibilidad');
    }

    // ✅ VALIDACIÓN 9: No se puede editar si está ocupado o en ruta
    if ([EstadoDisponibilidad.OCUPADO, EstadoDisponibilidad.EN_RUTA].includes(disponibilidad.estado)) {
      throw new BadRequestException('No se puede editar una disponibilidad que está ocupada o en ruta');
    }

    // Si se activa "todos", activar todos los días
    if (updateDto.todos) {
      updateDto.lunes = true;
      updateDto.martes = true;
      updateDto.miercoles = true;
      updateDto.jueves = true;
      updateDto.viernes = true;
      updateDto.sabado = true;
      updateDto.domingo = true;
    }

    Object.assign(disponibilidad, updateDto);

    return this.disponibilidadRepository.save(disponibilidad);
  }

  async cambiarEstado(id: string, nuevoEstado: EstadoDisponibilidad, userId: string): Promise<Disponibilidad> {
    const disponibilidad = await this.findOne(id);

    if (disponibilidad.conductor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para cambiar el estado');
    }

    disponibilidad.estado = nuevoEstado;

    return this.disponibilidadRepository.save(disponibilidad);
  }

  async desactivar(id: string, userId: string): Promise<Disponibilidad> {
    const disponibilidad = await this.findOne(id);

    if (disponibilidad.conductor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para desactivar esta disponibilidad');
    }

    disponibilidad.activo = false;
    disponibilidad.estado = EstadoDisponibilidad.INACTIVO;

    return this.disponibilidadRepository.save(disponibilidad);
  }

  async remove(id: string, userId: string): Promise<void> {
    const disponibilidad = await this.findOne(id);

    if (disponibilidad.conductor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para eliminar esta disponibilidad');
    }

    // Solo se puede eliminar si está inactiva o disponible
    if ([EstadoDisponibilidad.OCUPADO, EstadoDisponibilidad.EN_RUTA].includes(disponibilidad.estado)) {
      throw new BadRequestException('No se puede eliminar una disponibilidad que está ocupada o en ruta');
    }

    await this.disponibilidadRepository.remove(disponibilidad);
  }

  async getEstadisticas(userId: string) {
    const disponibilidades = await this.findByConductor(userId);

    return {
      total: disponibilidades.length,
      disponibles: disponibilidades.filter(d => d.estado === EstadoDisponibilidad.DISPONIBLE && d.activo).length,
      ocupados: disponibilidades.filter(d => d.estado === EstadoDisponibilidad.OCUPADO).length,
      enRuta: disponibilidades.filter(d => d.estado === EstadoDisponibilidad.EN_RUTA).length,
      inactivos: disponibilidades.filter(d => !d.activo).length,
    };
  }

  async getDiasDisponibles(id: string) {
    const disponibilidad = await this.findOne(id);

    return {
      lunes: disponibilidad.lunes,
      martes: disponibilidad.martes,
      miercoles: disponibilidad.miercoles,
      jueves: disponibilidad.jueves,
      viernes: disponibilidad.viernes,
      sabado: disponibilidad.sabado,
      domingo: disponibilidad.domingo,
      todos: disponibilidad.todos,
    };
  }
}