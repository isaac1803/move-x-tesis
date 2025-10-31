import { Injectable, NotFoundException, BadRequestException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Like, MoreThanOrEqual, LessThanOrEqual } from 'typeorm';
import { Viaje, EstadoViaje } from './entities/viaje.entity';
import { Carga, EstadoCarga } from '../cargas/entities/carga.entity';
import { SearchViajesDto } from './dto/search-viajes.dto';
import { UsersService } from '../users/users.service';

@Injectable()
export class ViajesService {
  constructor(
    @InjectRepository(Viaje)
    private viajeRepository: Repository<Viaje>,
    @InjectRepository(Carga)
    private cargaRepository: Repository<Carga>,
    private usersService: UsersService,
  ) {}

  async syncViajesFromCargas(): Promise<void> {
    // Sincronizar cargas publicadas con viajes disponibles
    const cargasPublicadas = await this.cargaRepository.find({
      where: { estado: EstadoCarga.PUBLICADA },
      relations: ['publicadoPor'],
    });

    for (const carga of cargasPublicadas) {
      // Verificar si ya existe un viaje para esta carga
      const viajeExistente = await this.viajeRepository.findOne({
        where: { carga: { id: carga.id } },
      });

      if (!viajeExistente) {
        // Obtener información de la empresa
        const empresaProfile = await this.usersService.getEmpresaProfile(carga.publicadoPor.id);

        // Crear nuevo viaje
        const viaje = this.viajeRepository.create({
          carga,
          empresa: carga.publicadoPor,
          nombreEmpresa: empresaProfile?.nombreEmpresa || 'Empresa',
          calificacionEmpresa: 4.8, // Valor por defecto o calculado
          totalViajesEmpresa: 123, // Valor por defecto o calculado
          origen: carga.ciudadOrigen,
          destino: carga.ciudadDestino,
          peso: carga.peso / 1000, // Convertir kg a toneladas
          volumen: carga.ancho && carga.alto && carga.largo
            ? (carga.ancho * carga.alto * carga.largo)
            : 20, // Valor por defecto
          tipoVehiculo: carga.tipoVehiculo,
          tipoCarroceria: carga.tipoCarroceria,
          tipoMercancia: carga.tipoCarga,
          valorCarga: carga.valorEstimado,
          fechaSalida: carga.fechaViaje,
          horaSalida: '08:00', // Valor por defecto
          duracionEstimada: carga.distanciaKm ? (carga.distanciaKm / 80) : 8, // Estimación
          telefonoContacto: empresaProfile?.celular || '',
          observaciones: carga.observaciones,
          estado: EstadoViaje.DISPONIBLE,
        });

        await this.viajeRepository.save(viaje);
      }
    }

    // Actualizar estados de viajes según el estado de sus cargas
    const cargasEnProceso = await this.cargaRepository.find({
      where: { estado: EstadoCarga.EN_PROCESO },
      relations: ['publicadoPor', 'conductorAsignado'],
    });

    for (const carga of cargasEnProceso) {
      const viaje = await this.viajeRepository.findOne({
        where: { carga: { id: carga.id } },
        relations: ['conductor'],
      });

      if (viaje && viaje.estado === EstadoViaje.DISPONIBLE) {
        viaje.conductor = carga.conductorAsignado;
        viaje.estado = EstadoViaje.SOLICITADO;
        await this.viajeRepository.save(viaje);
      }
    }

    // Sincronizar cargas asignadas con viajes asignados
    const cargasAsignadas = await this.cargaRepository.find({
      where: { estado: EstadoCarga.ASIGNADA },
      relations: ['publicadoPor', 'conductorAsignado'],
    });

    for (const carga of cargasAsignadas) {
      // Verificar si ya existe un viaje para esta carga
      const viajeExistente = await this.viajeRepository.findOne({
        where: { carga: { id: carga.id } },
      });

      if (!viajeExistente) {
        // Obtener información de la empresa
        const empresaProfile = await this.usersService.getEmpresaProfile(carga.publicadoPor.id);

        // Crear nuevo viaje asignado
        const viaje = this.viajeRepository.create({
          carga,
          empresa: carga.publicadoPor,
          conductor: carga.conductorAsignado,
          nombreEmpresa: empresaProfile?.nombreEmpresa || 'Empresa',
          calificacionEmpresa: empresaProfile?.calificacion || 4.8,
          totalViajesEmpresa: empresaProfile?.totalViajes || 123,
          origen: carga.ciudadOrigen,
          destino: carga.ciudadDestino,
          peso: carga.peso / 1000, // Convertir kg a toneladas
          volumen: carga.ancho && carga.alto && carga.largo
            ? (carga.ancho * carga.alto * carga.largo)
            : 20, // Valor por defecto
          tipoVehiculo: carga.tipoVehiculo,
          tipoCarroceria: carga.tipoCarroceria,
          tipoMercancia: carga.tipoCarga,
          valorCarga: carga.valorEstimado,
          fechaSalida: carga.fechaViaje,
          horaSalida: '08:00', // Valor por defecto
          duracionEstimada: carga.distanciaKm ? (carga.distanciaKm / 80) : 8, // Estimación
          telefonoContacto: empresaProfile?.celular || '',
          observaciones: carga.observaciones,
          estado: EstadoViaje.ASIGNADO, // Viaje asignado = asignado
        });

        await this.viajeRepository.save(viaje);
      } else if (viajeExistente.estado !== EstadoViaje.ASIGNADO) {
        // Si ya existe pero no está asignado, actualizar estado
        viajeExistente.conductor = carga.conductorAsignado;
        viajeExistente.estado = EstadoViaje.ASIGNADO;
        await this.viajeRepository.save(viajeExistente);
      }
    }
  }

  async findAll(searchDto?: SearchViajesDto): Promise<Viaje[]> {
    // Sincronizar primero
    await this.syncViajesFromCargas();

    const query = this.viajeRepository.createQueryBuilder('viaje')
      .leftJoinAndSelect('viaje.empresa', 'empresa')
      .leftJoinAndSelect('viaje.carga', 'carga')
      .where('viaje.estado = :estado', { estado: EstadoViaje.DISPONIBLE });

    // Aplicar filtros
    if (searchDto?.buscar) {
      query.andWhere(
        '(viaje.origen LIKE :buscar OR viaje.destino LIKE :buscar OR viaje.nombreEmpresa LIKE :buscar)',
        { buscar: `%${searchDto.buscar}%` }
      );
    }

    if (searchDto?.origen) {
      query.andWhere('viaje.origen LIKE :origen', { origen: `%${searchDto.origen}%` });
    }

    if (searchDto?.destino) {
      query.andWhere('viaje.destino LIKE :destino', { destino: `%${searchDto.destino}%` });
    }

    if (searchDto?.peso) {
      query.andWhere('viaje.peso >= :peso', { peso: searchDto.peso });
    }

    if (searchDto?.volumen) {
      query.andWhere('viaje.volumen >= :volumen', { volumen: searchDto.volumen });
    }

    if (searchDto?.tipoVehiculo) {
      query.andWhere('viaje.tipoVehiculo = :tipoVehiculo', { tipoVehiculo: searchDto.tipoVehiculo });
    }

    if (searchDto?.tipoCarroceria) {
      query.andWhere('viaje.tipoCarroceria = :tipoCarroceria', { tipoCarroceria: searchDto.tipoCarroceria });
    }

    if (searchDto?.calificaciones) {
      if (searchDto.calificaciones === 'alta') {
        query.andWhere('viaje.calificacionEmpresa >= :calif', { calif: 4.5 });
      } else if (searchDto.calificaciones === 'media') {
        query.andWhere('viaje.calificacionEmpresa >= :califMin AND viaje.calificacionEmpresa < :califMax', 
          { califMin: 3.5, califMax: 4.5 });
      } else if (searchDto.calificaciones === 'baja') {
        query.andWhere('viaje.calificacionEmpresa < :calif', { calif: 3.5 });
      }
    }

    if (searchDto?.tipoMercancia) {
      query.andWhere('viaje.tipoMercancia = :tipoMercancia', { tipoMercancia: searchDto.tipoMercancia });
    }

    query.orderBy('viaje.createdAt', 'DESC');

    return query.getMany();
  }

  async findOne(id: string, userId?: string): Promise<any> {
    const viaje = await this.viajeRepository.findOne({
      where: { id },
      relations: ['empresa', 'carga', 'conductor'],
    });

    if (!viaje) {
      throw new NotFoundException('Viaje no encontrado');
    }

    // Verificar permisos de acceso (opcional, según tus necesidades)
    if (userId) {
      const esEmpresa = viaje.empresa.id === userId;
      const esConductor = viaje.conductor?.id === userId;
      const esDisponible = viaje.estado === EstadoViaje.DISPONIBLE;

      // Si no es el dueño ni el conductor asignado, solo puede ver si está disponible
      if (!esEmpresa && !esConductor && !esDisponible) {
        throw new ForbiddenException('No tienes permiso para ver este viaje');
      }
    }

    // Obtener información completa de la empresa
    let empresaProfile: any;
    try {
      empresaProfile = await this.usersService.getEmpresaProfile(viaje.empresa.id);
    } catch (error) {
      // Si no se puede obtener el perfil, usar datos básicos
      empresaProfile = {
        nombreEmpresa: viaje.nombreEmpresa,
        verificado: false,
        calificacion: 0,
        totalViajes: 0,
        logo: '/uploads/default/empresa-default.png',
      };
    }

    // Calcular volumen si existen dimensiones en la carga
    let volumenCalculado = viaje.volumen;
    if (viaje.carga && viaje.carga.ancho && viaje.carga.alto && viaje.carga.largo) {
      const ancho = Number(viaje.carga.ancho);
      const alto = Number(viaje.carga.alto);
      const largo = Number(viaje.carga.largo);
      volumenCalculado = ancho * alto * largo;
    }

    // Formatear dimensiones
    let dimensionesFormateadas = 'No especificadas';
    if (viaje.carga && viaje.carga.ancho && viaje.carga.alto && viaje.carga.largo) {
      dimensionesFormateadas = `${viaje.carga.ancho} x ${viaje.carga.alto} x ${viaje.carga.largo} m`;
    }

    return {
      id: viaje.id,

      // INFORMACIÓN DE LA EMPRESA (completa)
      empresa: {
        id: viaje.empresa.id,
        nombre: empresaProfile?.nombreEmpresa || viaje.nombreEmpresa,
        logo: empresaProfile?.logo || '/uploads/default/empresa-default.png', // ✅ Logo incluido
        calificacion: empresaProfile?.calificacion || viaje.calificacionEmpresa,
        totalViajes: empresaProfile?.totalViajes || viaje.totalViajesEmpresa,
        verificado: empresaProfile?.verificado || false,
        razonSocial: empresaProfile?.razonSocial || null,
        nit: empresaProfile?.nit || null,
        tipoSociedad: empresaProfile?.tipoSociedad || null,
      },

      // DESCRIPCIÓN DEL VIAJE
      descripcion: {
        origen: viaje.origen,
        destino: viaje.destino,
        peso: viaje.peso, // En toneladas
        pesoFormateado: `${viaje.peso} Toneladas`,
        volumen: volumenCalculado,
        volumenFormateado: dimensionesFormateadas,
        tipoMercancia: viaje.tipoMercancia,
        tipoMercanciaFormateado: this.formatTipoMercancia(viaje.tipoMercancia),
      },

      // REQUISITOS DEL VEHÍCULO
      requisitosVehiculo: {
        tipoVehiculo: viaje.tipoVehiculo,
        carroceria: viaje.tipoCarroceria,
      },

      // INFORMACIÓN ADICIONAL
      informacionAdicional: {
        valorCarga: viaje.valorCarga,
        valorCargaFormateado: `COP ${viaje.valorCarga.toLocaleString('es-CO')}`,
        fechaSalida: viaje.fechaSalida,
        horaSalida: viaje.horaSalida,
        duracionEstimada: viaje.duracionEstimada,
        duracionEstimadaFormateada: `${viaje.duracionEstimada} horas`,
        telefonoContacto: viaje.telefonoContacto,
        estadoViaje: viaje.estado,
        estadoViajeFormateado: this.formatEstadoViaje(viaje.estado),
        observaciones: viaje.observaciones || 'Sin observaciones adicionales',
      },

      // INFORMACIÓN DEL CONDUCTOR (si está asignado)
      conductor: viaje.conductor ? {
        id: viaje.conductor.id,
        email: viaje.conductor.email,
        // Puedes agregar más datos del conductor si lo necesitas
      } : null,

      // INFORMACIÓN DE LA CARGA ORIGINAL
      carga: viaje.carga ? {
        id: viaje.carga.id,
        ciudadOrigen: viaje.carga.ciudadOrigen,
        ciudadDestino: viaje.carga.ciudadDestino,
        distanciaKm: viaje.carga.distanciaKm,
        ancho: viaje.carga.ancho,
        alto: viaje.carga.alto,
        largo: viaje.carga.largo,
      } : null,

      // ESTADO Y FECHAS
      estado: viaje.estado,
      createdAt: viaje.createdAt,
      updatedAt: viaje.updatedAt,
    };
  }

  async solicitarViaje(viajeId: string, conductorId: string, mensaje?: string): Promise<Viaje> {
    const conductor = await this.usersService.findById(conductorId);

    if (!conductor) {
      throw new NotFoundException('Conductor no encontrado');
    }

    if (conductor.role !== 'conductor') {
      throw new BadRequestException('Solo los conductores pueden solicitar viajes');
    }

    const viajeEntity = await this.viajeRepository.findOne({
      where: { id: viajeId },
    });

    if (!viajeEntity) {
      throw new NotFoundException('Viaje no encontrado');
    }

    if (viajeEntity.estado !== EstadoViaje.DISPONIBLE) {
      throw new BadRequestException('Este viaje ya no está disponible');
    }

    viajeEntity.conductor = conductor;
    viajeEntity.estado = EstadoViaje.SOLICITADO;

    return this.viajeRepository.save(viajeEntity);
  }

  async confirmarViaje(viajeId: string, empresaId: string): Promise<Viaje> {
    const viaje = await this.viajeRepository.findOne({
      where: { id: viajeId },
      relations: ['empresa'],
    });

    if (!viaje) {
      throw new NotFoundException('Viaje no encontrado');
    }

    if (viaje.empresa.id !== empresaId) {
      throw new ForbiddenException('No tienes permiso para confirmar este viaje');
    }

    viaje.estado = EstadoViaje.ASIGNADO;

    return this.viajeRepository.save(viaje);
  }

  async iniciarViaje(viajeId: string, conductorId: string): Promise<Viaje> {
    const viaje = await this.viajeRepository.findOne({
      where: { id: viajeId },
      relations: ['conductor'],
    });

    if (!viaje) {
      throw new NotFoundException('Viaje no encontrado');
    }

    if (viaje.conductor.id !== conductorId) {
      throw new ForbiddenException('No tienes permiso para iniciar este viaje');
    }

    viaje.estado = EstadoViaje.EN_PROGRESO;

    return this.viajeRepository.save(viaje);
  }

  async completarViaje(viajeId: string, userId: string): Promise<Viaje> {
    const viaje = await this.viajeRepository.findOne({
      where: { id: viajeId },
      relations: ['conductor', 'empresa'],
    });

    if (!viaje) {
      throw new NotFoundException('Viaje no encontrado');
    }

    const esConductor = viaje.conductor?.id === userId;
    const esEmpresa = viaje.empresa.id === userId;

    if (!esConductor && !esEmpresa) {
      throw new ForbiddenException('No tienes permiso para completar este viaje');
    }

    viaje.estado = EstadoViaje.COMPLETADO;

    return this.viajeRepository.save(viaje);
  }

  async getMisViajes(userId: string, role: string): Promise<Viaje[]> {
    if (role === 'conductor') {
      return this.viajeRepository.find({
        where: { conductor: { id: userId } },
        relations: ['empresa', 'carga'],
        order: { createdAt: 'DESC' },
      });
    } else if (role === 'empresa') {
      return this.viajeRepository.find({
        where: { empresa: { id: userId } },
        relations: ['conductor', 'carga'],
        order: { createdAt: 'DESC' },
      });
    }

    return [];
  }

  async getEstadisticas(userId: string, role: string) {
    let viajes: Viaje[];

    if (role === 'conductor') {
      viajes = await this.viajeRepository.find({
        where: { conductor: { id: userId } },
      });
    } else if (role === 'empresa') {
      viajes = await this.viajeRepository.find({
        where: { empresa: { id: userId } },
      });
    } else {
      return {
        total: 0,
        disponibles: 0,
        solicitados: 0,
        asignados: 0,
        enProgreso: 0,
        completados: 0,
        cancelados: 0,
      };
    }

    return {
      total: viajes.length,
      disponibles: viajes.filter(v => v.estado === EstadoViaje.DISPONIBLE).length,
      solicitados: viajes.filter(v => v.estado === EstadoViaje.SOLICITADO).length,
      asignados: viajes.filter(v => v.estado === EstadoViaje.ASIGNADO).length,
      enProgreso: viajes.filter(v => v.estado === EstadoViaje.EN_PROGRESO).length,
      completados: viajes.filter(v => v.estado === EstadoViaje.COMPLETADO).length,
      cancelados: viajes.filter(v => v.estado === EstadoViaje.CANCELADO).length,
    };
  }

  async cancelarViaje(viajeId: string, userId: string, motivo?: string): Promise<Viaje> {
    const viaje = await this.viajeRepository.findOne({
      where: { id: viajeId },
      relations: ['conductor', 'empresa', 'carga'],
    });

    if (!viaje) {
      throw new NotFoundException('Viaje no encontrado');
    }

    const esConductor = viaje.conductor?.id === userId;
    const esEmpresa = viaje.empresa.id === userId;

    if (!esConductor && !esEmpresa) {
      throw new ForbiddenException('No tienes permiso para cancelar este viaje');
    }

    // No se puede cancelar un viaje ya completado
    if (viaje.estado === EstadoViaje.COMPLETADO) {
      throw new BadRequestException('No se puede cancelar un viaje completado');
    }

    viaje.estado = EstadoViaje.CANCELADO;
    viaje.motivoCancelacion = motivo || 'Sin motivo especificado';

    // Actualizar también el estado de la carga asociada
    if (viaje.carga) {
      viaje.carga.estado = EstadoCarga.CANCELADA;
      await this.cargaRepository.save(viaje.carga);
    }

    return this.viajeRepository.save(viaje);
  }

  private formatTipoMercancia(tipo: string): string {
    const tipos = {
      'general': 'Mercancía general',
      'fragil': 'Carga frágil',
      'refrigerada': 'Carga refrigerada',
      'peligrosa': 'Carga peligrosa',
      'a_granel': 'Carga a granel',
      'lichigo': 'Carga Lichigo',
      'perecedera': 'Carga perecedera',
      'otro': 'Otro tipo de carga',
    };
    return tipos[tipo] || tipo;
  }

  private formatEstadoViaje(estado: EstadoViaje): string {
    const estados = {
      [EstadoViaje.DISPONIBLE]: 'Disponible',
      [EstadoViaje.SOLICITADO]: 'Solicitado',
      [EstadoViaje.ASIGNADO]: 'Asignado',
      [EstadoViaje.EN_PROGRESO]: 'En progreso',
      [EstadoViaje.COMPLETADO]: 'Completado',
      [EstadoViaje.CANCELADO]: 'Cancelado',
    };
    return estados[estado] || estado;
  }
}