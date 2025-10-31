import { Injectable, NotFoundException, ForbiddenException, BadRequestException, UnauthorizedException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Carga, EstadoCarga } from './entities/carga.entity';
import { CreateCargaDto } from './dto/create-carga.dto';
import { UpdateCargaDto } from './dto/update-carga.dto';
import { FilterCargasDto } from './dto/filter-cargas.dto';
import { UsersService } from '../users/users.service';
import { ViajesService } from '../viajes/viajes.service';

@Injectable()
export class CargasService {
  constructor(
    @InjectRepository(Carga)
    private cargaRepository: Repository<Carga>,
    private usersService: UsersService,
    private viajesService: ViajesService,
  ) {}

  // ✅ VALIDACIÓN 3: Solo empresas pueden crear cargas
  async create(createCargaDto: CreateCargaDto, userId: string): Promise<Carga> {
    const user = await this.usersService.findById(userId);

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Usuario inactivo');
    }

    // Verificar que sea una empresa
    if (user.role !== 'empresa') {
      throw new ForbiddenException('Solo las empresas pueden publicar cargas');
    }

    const carga = this.cargaRepository.create({
      ...createCargaDto,
      publicadoPor: user,
      fechaViaje: new Date(createCargaDto.fechaViaje),
      estado: EstadoCarga.PUBLICADA,
    });

    return this.cargaRepository.save(carga);
  }

  // Búsqueda pública - sin información sensible
  async findAll(filterDto?: FilterCargasDto): Promise<Carga[]> {
    const query = this.cargaRepository.createQueryBuilder('carga')
      .leftJoinAndSelect('carga.publicadoPor', 'publicadoPor')
      .select([
        'carga.id',
        'carga.ciudadOrigen',
        'carga.ciudadDestino',
        'carga.tipoVehiculo',
        'carga.tipoCarroceria',
        'carga.tipoCarga',
        'carga.peso',
        'carga.fechaViaje',
        'carga.valorEstimado',
        'carga.estado',
        'carga.createdAt',
        // ✅ VALIDACIÓN 18: Información sensible oculta
        'publicadoPor.id', // Solo ID de la empresa, no email ni otros datos
      ]);

    // Aplicar filtros...
    if (filterDto?.ciudadOrigen) {
      query.andWhere('carga.ciudadOrigen LIKE :origen', { origen: `%${filterDto.ciudadOrigen}%` });
    }

    if (filterDto?.ciudadDestino) {
      query.andWhere('carga.ciudadDestino LIKE :destino', { destino: `%${filterDto.ciudadDestino}%` });
    }

    if (filterDto?.tipoVehiculo) {
      query.andWhere('carga.tipoVehiculo = :tipoVehiculo', { tipoVehiculo: filterDto.tipoVehiculo });
    }

    if (filterDto?.tipoCarroceria) {
      query.andWhere('carga.tipoCarroceria = :tipoCarroceria', { tipoCarroceria: filterDto.tipoCarroceria });
    }

    if (filterDto?.tipoCarga) {
      query.andWhere('carga.tipoCarga = :tipoCarga', { tipoCarga: filterDto.tipoCarga });
    }

    if (filterDto?.estado) {
      query.andWhere('carga.estado = :estado', { estado: filterDto.estado });
    }

    if (filterDto?.fechaDesde && filterDto?.fechaHasta) {
      query.andWhere('carga.fechaViaje BETWEEN :desde AND :hasta', {
        desde: filterDto.fechaDesde,
        hasta: filterDto.fechaHasta,
      });
    }

    query.orderBy('carga.createdAt', 'DESC');

    return query.getMany();
  }

  async findOne(id: string, userId?: string): Promise<Carga> {
    const carga = await this.cargaRepository.findOne({
      where: { id },
      relations: ['publicadoPor', 'conductorAsignado'],
    });

    if (!carga) {
      throw new NotFoundException('Carga no encontrada');
    }

    // ✅ VALIDACIÓN: Solo el dueño o conductor asignado pueden ver todos los detalles
    if (userId) {
      const esDueno = carga.publicadoPor.id === userId;
      const esConductorAsignado = carga.conductorAsignado?.id === userId;

      if (!esDueno && !esConductorAsignado) {
        // Ocultar información sensible para usuarios no autorizados
        const { password, email, ...publicadoPorSeguro } = carga.publicadoPor;
        carga.publicadoPor = publicadoPorSeguro as any;

        if (carga.conductorAsignado) {
          const { password: pwd, email: mail, ...conductorSeguro } = carga.conductorAsignado;
          carga.conductorAsignado = conductorSeguro as any;
        }
      }
    }

    return carga;
  }

  // ✅ VALIDACIÓN 1: Empresas solo ven sus propias cargas
  async findByEmpresa(userId: string): Promise<Carga[]> {
    const user = await this.usersService.findById(userId);

    if (!user || user.role !== 'empresa') {
      throw new ForbiddenException('Acceso denegado');
    }

    return this.cargaRepository.find({
      where: { publicadoPor: { id: userId } },
      relations: ['conductorAsignado'],
      order: { createdAt: 'DESC' },
    });
  }

  // ✅ VALIDACIÓN 2: Conductores solo ven cargas asignadas a ellos
  async findByConductor(userId: string): Promise<Carga[]> {
    const user = await this.usersService.findById(userId);

    if (!user || user.role !== 'conductor') {
      throw new ForbiddenException('Acceso denegado');
    }

    // Solo cargas en proceso, asignadas, en tránsito o entregadas
    return this.cargaRepository.find({
      where: [
        { conductorAsignado: { id: userId }, estado: EstadoCarga.EN_PROCESO },
        { conductorAsignado: { id: userId }, estado: EstadoCarga.ASIGNADA },
        { conductorAsignado: { id: userId }, estado: EstadoCarga.EN_TRANSITO },
        { conductorAsignado: { id: userId }, estado: EstadoCarga.ENTREGADA },
      ],
      relations: ['publicadoPor'],
      order: { createdAt: 'DESC' },
    });
  }

  async findDisponibles(): Promise<Carga[]> {
    return this.cargaRepository.find({
      where: { estado: EstadoCarga.PUBLICADA },
      relations: ['publicadoPor'],
      select: {
        id: true,
        ciudadOrigen: true,
        ciudadDestino: true,
        tipoVehiculo: true,
        tipoCarroceria: true,
        tipoCarga: true,
        peso: true,
        ancho: true,
        alto: true,
        largo: true,
        fechaViaje: true,
        valorEstimado: true,
        observaciones: true,
        estado: true,
        // ✅ VALIDACIÓN 18: Ocultar info sensible
        publicadoPor: {
          id: true,
        },
      },
      order: { createdAt: 'DESC' },
    });
  }

  // ✅ VALIDACIÓN 4: Solo el dueño puede actualizar
  async update(id: string, updateCargaDto: UpdateCargaDto, userId: string): Promise<Carga> {
    const carga = await this.findOne(id);

    // Verificar que el usuario sea el dueño de la carga
    if (carga.publicadoPor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para actualizar esta carga');
    }

    // No permitir actualizar si ya está en proceso, asignada o finalizada
    if ([EstadoCarga.EN_PROCESO, EstadoCarga.ASIGNADA, EstadoCarga.EN_TRANSITO, EstadoCarga.ENTREGADA].includes(carga.estado)) {
      throw new BadRequestException('No se puede actualizar una carga que ya está en proceso o finalizada');
    }

    Object.assign(carga, updateCargaDto);

    if (updateCargaDto.fechaViaje) {
      carga.fechaViaje = new Date(updateCargaDto.fechaViaje);
    }

    return this.cargaRepository.save(carga);
  }

  // ✅ VALIDACIÓN 5: Solo se puede asignar si está disponible
  async asignarConductor(cargaId: string, conductorId: string, userId: string): Promise<Carga> {
    const carga = await this.findOne(cargaId);
    const conductor = await this.usersService.findById(conductorId);

    // Verificar que quien asigna sea el dueño de la carga
    if (carga.publicadoPor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para asignar conductor a esta carga');
    }

    if (!conductor) {
      throw new NotFoundException('Conductor no encontrado');
    }

    if (!conductor.isActive) {
      throw new BadRequestException('El conductor no está activo');
    }

    if (conductor.role !== 'conductor') {
      throw new BadRequestException('El usuario no es un conductor');
    }

    // Solo se puede asignar si está PUBLICADA o EN_PROCESO
    if (![EstadoCarga.PUBLICADA, EstadoCarga.EN_PROCESO].includes(carga.estado)) {
      throw new BadRequestException('La carga no está disponible para asignar');
    }

    carga.conductorAsignado = conductor;
    carga.estado = EstadoCarga.ASIGNADA;

    const savedCarga = await this.cargaRepository.save(carga);

    // Sincronizar viaje automáticamente
    try {
      await this.viajesService.syncViajesFromCargas();
    } catch (error) {
      // Log error but don't fail the operation
      console.error('Error sincronizando viaje:', error);
    }

    return savedCarga;
  }

  // ✅ VALIDACIÓN: Conductor solicita/acepta la carga (marca como EN_PROCESO)
  async solicitarCarga(cargaId: string, conductorId: string): Promise<Carga> {
    const carga = await this.findOne(cargaId);
    const conductor = await this.usersService.findById(conductorId);

    if (!conductor) {
      throw new NotFoundException('Conductor no encontrado');
    }

    if (!conductor.isActive) {
      throw new BadRequestException('El conductor no está activo');
    }

    if (conductor.role !== 'conductor') {
      throw new BadRequestException('El usuario no es un conductor');
    }

    if (carga.estado !== EstadoCarga.PUBLICADA) {
      throw new BadRequestException('La carga no está disponible');
    }

    // Marcar como EN_PROCESO y asignar conductor temporalmente
    carga.conductorAsignado = conductor;
    carga.estado = EstadoCarga.EN_PROCESO;

    return this.cargaRepository.save(carga);
  }

  // ✅ VALIDACIÓN 6: Control de estados según rol
  async cambiarEstado(cargaId: string, nuevoEstado: EstadoCarga, userId: string): Promise<Carga> {
    const carga = await this.findOne(cargaId);

    const esEmpresa = carga.publicadoPor.id === userId;
    const esConductor = carga.conductorAsignado?.id === userId;

    if (!esEmpresa && !esConductor) {
      throw new ForbiddenException('No tienes permiso para cambiar el estado de esta carga');
    }

    // Validar transiciones de estado según rol
    const user = await this.usersService.findById(userId);

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    if (user.role === 'conductor') {
      // Conductores pueden cambiar a EN_TRANSITO o ENTREGADA
      // Para EN_PROCESO deben usar el endpoint /solicitar
      if (![EstadoCarga.EN_TRANSITO, EstadoCarga.ENTREGADA].includes(nuevoEstado)) {
        throw new ForbiddenException('No tienes permiso para cambiar a este estado');
      }

      // Solo puede cambiar a EN_TRANSITO si está ASIGNADA
      if (nuevoEstado === EstadoCarga.EN_TRANSITO && carga.estado !== EstadoCarga.ASIGNADA) {
        throw new BadRequestException('La carga debe estar asignada para iniciar el tránsito');
      }

      // Solo puede cambiar a ENTREGADA si está EN_TRANSITO
      if (nuevoEstado === EstadoCarga.ENTREGADA && carga.estado !== EstadoCarga.EN_TRANSITO) {
        throw new BadRequestException('La carga debe estar en tránsito para marcarla como entregada');
      }
    }

    if (user.role === 'empresa') {
      // Empresas pueden cancelar o confirmar entrega
      if (nuevoEstado === EstadoCarga.CANCELADA) {
        // Solo si no está entregada
        if (carga.estado === EstadoCarga.ENTREGADA) {
          throw new BadRequestException('No se puede cancelar una carga ya entregada');
        }
      }
    }

    carga.estado = nuevoEstado;

    return this.cargaRepository.save(carga);
  }

  // ✅ VALIDACIÓN 4: Solo el dueño puede eliminar
  async remove(id: string, userId: string): Promise<void> {
    const carga = await this.findOne(id);

    if (carga.publicadoPor.id !== userId) {
      throw new ForbiddenException('No tienes permiso para eliminar esta carga');
    }

    if (![EstadoCarga.PUBLICADA, EstadoCarga.CANCELADA].includes(carga.estado)) {
      throw new BadRequestException('No se puede eliminar una carga que ya está en proceso o finalizada');
    }

    await this.cargaRepository.remove(carga);
  }

  async getEstadisticas(userId: string, role: string) {
    let cargas: Carga[];

    if (role === 'empresa') {
      cargas = await this.findByEmpresa(userId);
    } else if (role === 'conductor') {
      cargas = await this.findByConductor(userId);
    } else {
      throw new BadRequestException('Rol inválido');
    }

    return {
      total: cargas.length,
      publicadas: cargas.filter(c => c.estado === EstadoCarga.PUBLICADA).length,
      enProceso: cargas.filter(c => c.estado === EstadoCarga.EN_PROCESO).length,
      asignadas: cargas.filter(c => c.estado === EstadoCarga.ASIGNADA).length,
      enTransito: cargas.filter(c => c.estado === EstadoCarga.EN_TRANSITO).length,
      entregadas: cargas.filter(c => c.estado === EstadoCarga.ENTREGADA).length,
      canceladas: cargas.filter(c => c.estado === EstadoCarga.CANCELADA).length,
    };
  }
}