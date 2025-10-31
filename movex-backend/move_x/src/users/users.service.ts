import { Injectable, ConflictException, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User, UserRole } from './entities/user.entity';
import { Conductor } from './entities/conductor.entity';
import { Empresa } from './entities/empresa.entity';
import { Usuario } from './entities/usuario.entity';
import { Administrador } from './entities/administrador.entity';
import { UpdateConductorProfileDto } from './dto/update-conductor-profile.dto';
import { UpdateUsuarioProfileDto } from './dto/update-usuario-profile.dto';
import { UpdateAdministradorProfileDto } from './dto/update-administrador-profile.dto';
import * as bcrypt from 'bcrypt';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private userRepository: Repository<User>,
    @InjectRepository(Conductor)
    private conductorRepository: Repository<Conductor>,
    @InjectRepository(Empresa)
    private empresaRepository: Repository<Empresa>,
    @InjectRepository(Usuario)
    private usuarioRepository: Repository<Usuario>,
    @InjectRepository(Administrador)
    private administradorRepository: Repository<Administrador>,
  ) {}

  async findByEmail(email: string): Promise<User | null> {
    return this.userRepository.findOne({ where: { email } });
  }

  async findById(id: string): Promise<User | null> {
    return this.userRepository.findOne({ where: { id } });
  }

  async createConductor(conductorData: any): Promise<User> {
    // Verificar si el email ya existe
    const existingUser = await this.findByEmail(conductorData.email);
    if (existingUser) {
      throw new ConflictException('El correo electrónico ya está registrado');
    }

    // Verificar si el número de documento ya existe
    const existingConductor = await this.conductorRepository.findOne({
      where: { numeroDocumento: conductorData.numeroDocumento },
    });
    if (existingConductor) {
      throw new ConflictException('El número de documento ya está registrado');
    }

    // Hash de la contraseña
    const hashedPassword = await bcrypt.hash(conductorData.password, 10);

    // Crear usuario
    const user = this.userRepository.create({
      email: conductorData.email,
      password: hashedPassword,
      role: UserRole.CONDUCTOR,
    });

    const savedUser = await this.userRepository.save(user);

    // Crear conductor con valores por defecto para campos opcionales
    const conductor = this.conductorRepository.create({
      user: savedUser,
      nombres: conductorData.nombres,
      apellidos: conductorData.apellidos,
      fechaNacimiento: new Date(conductorData.fechaNacimiento),
      numeroDocumento: conductorData.numeroDocumento,
      lugarResidencia: conductorData.lugarResidencia,
      celular: conductorData.celular,
      tipoVehiculo: conductorData.tipoVehiculo || 'Turbo',
      tipoCarroceria: conductorData.tipoCarroceria || 'Contenedor',
      peso: conductorData.peso || 10,
      volumen: conductorData.volumen || 97,
      dimensiones: conductorData.dimensiones || '6.1m x 2.44m x 2.59m',
      totalViajes: 0,
      calificacion: 0,
      verificado: false,
      fotoPerfil: undefined,
      fotoVehiculo: undefined,
    } as any);

    await this.conductorRepository.save(conductor);

    return savedUser;
  }

  async createEmpresa(empresaData: any): Promise<User> {
    // Verificar si el email ya existe
    const existingUser = await this.findByEmail(empresaData.email);
    if (existingUser) {
      throw new ConflictException('El correo electrónico ya está registrado');
    }

    // Verificar si el NIT ya existe
    const existingEmpresa = await this.empresaRepository.findOne({
      where: { nit: empresaData.nit },
    });
    if (existingEmpresa) {
      throw new ConflictException('El NIT ya está registrado');
    }

    // Hash de la contraseña
    const hashedPassword = await bcrypt.hash(empresaData.password, 10);

    // Crear usuario
    const user = this.userRepository.create({
      email: empresaData.email,
      password: hashedPassword,
      role: UserRole.EMPRESA,
    });

    const savedUser = await this.userRepository.save(user);

    // Crear empresa
    const empresa = this.empresaRepository.create({
      user: savedUser,
      nombreEmpresa: empresaData.nombreEmpresa,
      razonSocial: empresaData.razonSocial,
      nit: empresaData.nit,
      fechaMatricula: new Date(empresaData.fechaMatricula),
      direccion: empresaData.direccion,
      celular: empresaData.celular,
      tipoSociedad: empresaData.tipoSociedad,
      nombreRepresentanteLegal: empresaData.nombreRepresentanteLegal,
      cedulaRepresentanteLegal: empresaData.cedulaRepresentanteLegal,
    });

    await this.empresaRepository.save(empresa);

    return savedUser;
  }

  // Método para obtener perfil del conductor (uso público - lanza excepciones)
  async getConductorProfilePublic(userId: string, requestUserId?: string) {
    const profile = await this.getConductorProfile(userId, requestUserId);
    if (!profile) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }
    return profile;
  }

  // ✅ VALIDACIÓN 16: Solo puede ver su propio perfil completo (uso interno - retorna null)
  async getConductorProfile(userId: string, requestUserId?: string) {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!conductor) {
      return null; // Retornar null en lugar de lanzar excepción para uso interno
    }

    // Si el que consulta no es el dueño, ocultar info sensible
    const esDueno = !requestUserId || requestUserId === userId;

    // ✅ Fotos por defecto si no tiene
    const fotoPerfilUrl = conductor.fotoPerfil || this.getDefaultConductorFotoPerfil();
    const fotoVehiculoUrl = conductor.fotoVehiculo || this.getDefaultConductorFotoVehiculo();

    const profile = {
      id: conductor.id,
      nombreCompleto: `${conductor.nombres} ${conductor.apellidos}`,
      nombres: conductor.nombres,
      apellidos: conductor.apellidos,
      numeroDocumento: esDueno ? conductor.numeroDocumento : '***',
      email: esDueno ? conductor.user.email : '***',
      telefono: esDueno ? conductor.celular : conductor.celular.substring(0, 6) + '****',
      ciudadResidencia: conductor.lugarResidencia,
      totalViajes: conductor.totalViajes,
      calificacion: conductor.calificacion,
      verificado: conductor.verificado,
      fotoPerfil: fotoPerfilUrl,
      fotoVehiculo: fotoVehiculoUrl,
      informacionPersonal: esDueno ? {
        numeroDocumento: conductor.numeroDocumento,
        correoElectronico: conductor.user.email,
        numeroTelefono: conductor.celular,
        ciudadResidencia: conductor.lugarResidencia,
      } : null,
      informacionVehiculo: {
        tipoVehiculo: conductor.tipoVehiculo,
        tipoCarroceria: conductor.tipoCarroceria || 'No especificado',
        peso: `${conductor.peso} Toneladas`,
        volumen: `${conductor.volumen} m³`,
        dimensiones: conductor.dimensiones,
      },
      createdAt: conductor.createdAt,
      updatedAt: conductor.updatedAt,
    };

    return profile;
  }

  // Método para obtener perfil de empresa (uso público - lanza excepciones)
  async getEmpresaProfilePublic(userId: string, requestUserId?: string) {
    const profile = await this.getEmpresaProfile(userId, requestUserId);
    if (!profile) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }
    return profile;
  }

  // ✅ VALIDACIÓN 16: Solo puede ver su propio perfil completo (uso interno - retorna null)
  async getEmpresaProfile(userId: string, requestUserId?: string) {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!empresa) {
      return null; // Retornar null en lugar de lanzar excepción para uso interno
    }

    const esDueno = !requestUserId || requestUserId === userId;

    // ✅ Logo por defecto si no tiene
    const logoUrl = empresa.logo || this.getDefaultEmpresaLogo();

    return {
      id: empresa.id,
      nombreEmpresa: empresa.nombreEmpresa,
      razonSocial: empresa.razonSocial,
      nit: esDueno ? empresa.nit : empresa.nit.substring(0, 6) + '***',
      fechaMatricula: empresa.fechaMatricula,
      email: esDueno ? empresa.user.email : '***',
      direccion: esDueno ? empresa.direccion : 'Información privada',
      celular: esDueno ? empresa.celular : empresa.celular.substring(0, 6) + '****',
      tipoSociedad: empresa.tipoSociedad,
      // ✅ VERIFICADO siempre visible (público)
      verificado: empresa.verificado,
      // ✅ NUEVOS CAMPOS
      calificacion: empresa.calificacion,
      totalViajes: empresa.totalViajes,
      logo: logoUrl,
      representanteLegal: esDueno ? {
        nombre: empresa.nombreRepresentanteLegal,
        cedula: empresa.cedulaRepresentanteLegal,
      } : null,
      createdAt: empresa.createdAt,
      updatedAt: empresa.updatedAt,
    };
  }

  // ✅ VALIDACIÓN 17: Solo puede editar su propio perfil
  async updateConductorProfile(userId: string, updateDto: UpdateConductorProfileDto, requestUserId: string) {
    if (userId !== requestUserId) {
      throw new ForbiddenException('No tienes permiso para editar este perfil');
    }

    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    // Actualizar los campos que vienen en el DTO
    Object.assign(conductor, updateDto);

    await this.conductorRepository.save(conductor);

    return this.getConductorProfilePublic(userId, requestUserId);
  }

  async incrementarViajes(userId: string) {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    conductor.totalViajes += 1;
    await this.conductorRepository.save(conductor);

    return conductor;
  }

  async actualizarCalificacion(userId: string, nuevaCalificacion: number) {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    // Calcular promedio de calificación
    // Si ya tiene calificaciones, calcular promedio
    if (conductor.totalViajes > 0) {
      const totalCalificacion = conductor.calificacion * conductor.totalViajes;
      const nuevaCalificacionTotal = totalCalificacion + nuevaCalificacion;
      conductor.calificacion = parseFloat((nuevaCalificacionTotal / (conductor.totalViajes + 1)).toFixed(2));
    } else {
      conductor.calificacion = nuevaCalificacion;
    }

    await this.conductorRepository.save(conductor);

    return conductor;
  }

  // ✅ Método para verificar conductor
  async verificarConductor(userId: string): Promise<Conductor> {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    conductor.verificado = true;
    await this.conductorRepository.save(conductor);

    return conductor;
  }

  // ✅ NUEVO: Desverificar conductor
  async desverificarConductor(userId: string): Promise<Conductor> {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    conductor.verificado = false;
    await this.conductorRepository.save(conductor);

    return conductor;
  }

  // ✅ NUEVO: Cambiar estado de verificación del conductor
  async cambiarEstadoVerificacionConductor(userId: string, verificado: boolean): Promise<Conductor> {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    conductor.verificado = verificado;
    await this.conductorRepository.save(conductor);

    return conductor;
  }

  // ✅ NUEVO: Verificar empresa
  async verificarEmpresa(userId: string): Promise<Empresa> {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    empresa.verificado = true;
    await this.empresaRepository.save(empresa);

    return empresa;
  }

  // ✅ NUEVO: Desverificar empresa
  async desverificarEmpresa(userId: string): Promise<Empresa> {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    empresa.verificado = false;
    await this.empresaRepository.save(empresa);

    return empresa;
  }

  // ✅ NUEVO: Cambiar estado de verificación de la empresa
  async cambiarEstadoVerificacionEmpresa(userId: string, verificado: boolean): Promise<Empresa> {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    empresa.verificado = verificado;
    await this.empresaRepository.save(empresa);

    return empresa;
  }

  // ✅ NUEVO: Obtener estadísticas de verificación
  async getEstadisticasVerificacion() {
    const totalConductores = await this.conductorRepository.count();
    const conductoresVerificados = await this.conductorRepository.count({
      where: { verificado: true },
    });

    const totalEmpresas = await this.empresaRepository.count();
    const empresasVerificadas = await this.empresaRepository.count({
      where: { verificado: true },
    });

    return {
      conductores: {
        total: totalConductores,
        verificados: conductoresVerificados,
        noVerificados: totalConductores - conductoresVerificados,
        porcentajeVerificados: totalConductores > 0
          ? ((conductoresVerificados / totalConductores) * 100).toFixed(2)
          : '0.00',
      },
      empresas: {
        total: totalEmpresas,
        verificadas: empresasVerificadas,
        noVerificadas: totalEmpresas - empresasVerificadas,
        porcentajeVerificadas: totalEmpresas > 0
          ? ((empresasVerificadas / totalEmpresas) * 100).toFixed(2)
          : '0.00',
      },
    };
  }

  // ✅ NUEVO: Listar conductores por estado de verificación
  async getConductoresByVerificacion(verificado: boolean): Promise<Conductor[]> {
    return this.conductorRepository.find({
      where: { verificado },
      relations: ['user'],
      select: {
        id: true,
        nombres: true,
        apellidos: true,
        lugarResidencia: true,
        tipoVehiculo: true,
        totalViajes: true,
        calificacion: true,
        verificado: true,
        fotoPerfil: true,
        user: {
          id: true,
          email: true,
        },
      },
      order: {
        createdAt: 'DESC',
      },
    });
  }

  // ✅ NUEVO: Listar empresas por estado de verificación
  async getEmpresasByVerificacion(verificado: boolean): Promise<Empresa[]> {
    return this.empresaRepository.find({
      where: { verificado },
      relations: ['user'],
      select: {
        id: true,
        nombreEmpresa: true,
        razonSocial: true,
        tipoSociedad: true,
        verificado: true,
        user: {
          id: true,
          email: true,
        },
      },
      order: {
        createdAt: 'DESC',
      },
    });
  }

  async actualizarFotoPerfil(userId: string, fotoUrl: string): Promise<Conductor> {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    conductor.fotoPerfil = fotoUrl;
    await this.conductorRepository.save(conductor);

    return conductor;
  }

  async actualizarFotoVehiculo(userId: string, fotoUrl: string): Promise<Conductor> {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    conductor.fotoVehiculo = fotoUrl;
    await this.conductorRepository.save(conductor);

    return conductor;
  }

  // ✅ NUEVO: Actualizar logo de empresa
  async actualizarLogoEmpresa(userId: string, logoPath: string): Promise<Empresa> {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    empresa.logo = logoPath;
    await this.empresaRepository.save(empresa);

    return empresa;
  }

  // ✅ NUEVO: Actualizar calificación de empresa
  async actualizarCalificacionEmpresa(userId: string, nuevaCalificacion: number): Promise<Empresa> {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    // Calcular promedio de calificación
    if (empresa.totalViajes > 0) {
      const totalCalificacion = empresa.calificacion * empresa.totalViajes;
      const nuevaCalificacionTotal = totalCalificacion + nuevaCalificacion;
      empresa.calificacion = parseFloat((nuevaCalificacionTotal / (empresa.totalViajes + 1)).toFixed(2));
    } else {
      empresa.calificacion = nuevaCalificacion;
    }

    await this.empresaRepository.save(empresa);

    return empresa;
  }

  // ✅ NUEVO: Incrementar viajes de empresa
  async incrementarViajesEmpresa(userId: string): Promise<Empresa> {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    empresa.totalViajes += 1;
    await this.empresaRepository.save(empresa);

    return empresa;
  }

  // ✅ NUEVO: Método para logo por defecto de empresa
  private getDefaultEmpresaLogo(): string {
    return '/uploads/default/empresa-default.png';
  }

  // ✅ NUEVO: Métodos para fotos por defecto de conductor
  private getDefaultConductorFotoPerfil(): string {
    return '/uploads/default/conductor-default.png';
  }

  private getDefaultConductorFotoVehiculo(): string {
    return '/uploads/default/vehiculo-default.png';
  }

  // Método para buscar conductores (uso interno o admin)
  async findAllConductores(): Promise<Conductor[]> {
    return this.conductorRepository.find({
      relations: ['user'],
      select: {
        id: true,
        nombres: true,
        apellidos: true,
        lugarResidencia: true,
        tipoVehiculo: true,
        totalViajes: true,
        calificacion: true,
        verificado: true,
        fotoPerfil: true,
        // Ocultar información sensible
        user: {
          id: true,
        },
      },
      order: {
        calificacion: 'DESC',
        totalViajes: 'DESC',
      },
    });
  }

  // Método para buscar empresas (uso interno o admin)
  async findAllEmpresas(): Promise<Empresa[]> {
    return this.empresaRepository.find({
      relations: ['user'],
      select: {
        id: true,
        nombreEmpresa: true,
        razonSocial: true,
        tipoSociedad: true,
        // Ocultar información sensible
        user: {
          id: true,
        },
      },
      order: {
        nombreEmpresa: 'ASC',
      },
    });
  }

  // Método para obtener estadísticas del conductor
  async getEstadisticasConductor(userId: string, requestUserId: string) {
    if (userId !== requestUserId) {
      throw new ForbiddenException('No tienes permiso para ver estas estadísticas');
    }

    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    return {
      totalViajes: conductor.totalViajes,
      calificacion: conductor.calificacion,
      verificado: conductor.verificado,
      viajesCompletados: conductor.totalViajes,
      calificacionPromedio: conductor.calificacion,
      tieneVehiculo: !!conductor.tipoVehiculo,
      tieneDocumentacion: conductor.verificado,
    };
  }

  // Método para buscar conductores disponibles cerca de una ubicación
  async findConductoresDisponibles(ciudad?: string): Promise<any[]> {
    const query = this.conductorRepository.createQueryBuilder('conductor')
      .leftJoinAndSelect('conductor.user', 'user')
      .select([
        'conductor.id',
        'conductor.nombres',
        'conductor.apellidos',
        'conductor.lugarResidencia',
        'conductor.tipoVehiculo',
        'conductor.tipoCarroceria',
        'conductor.calificacion',
        'conductor.totalViajes',
        'conductor.verificado',
        'conductor.fotoPerfil',
        'user.id',
      ])
      .where('user.isActive = :isActive', { isActive: true });

    if (ciudad) {
      query.andWhere('conductor.lugarResidencia LIKE :ciudad', { ciudad: `%${ciudad}%` });
    }

    query.orderBy('conductor.calificacion', 'DESC')
         .addOrderBy('conductor.totalViajes', 'DESC');

    return query.getMany();
  }

  // Método para actualizar el estado de un usuario
  async toggleUserStatus(userId: string): Promise<User> {
    const user = await this.findById(userId);

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    user.isActive = !user.isActive;
    await this.userRepository.save(user);

    return user;
  }

  // Método para obtener perfil completo con todos los datos (solo para el dueño)
  async getFullProfile(userId: string) {
    const user = await this.userRepository.findOne({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    if (user.role === UserRole.CONDUCTOR) {
      const conductor = await this.conductorRepository.findOne({
        where: { user: { id: userId } },
        relations: ['user'],
      });

      return {
        tipo: 'conductor',
        user: {
          id: user.id,
          email: user.email,
          role: user.role,
          isActive: user.isActive,
          createdAt: user.createdAt,
        },
        perfil: conductor,
      };
    } else if (user.role === UserRole.EMPRESA) {
      const empresa = await this.empresaRepository.findOne({
        where: { user: { id: userId } },
        relations: ['user'],
      });

      return {
        tipo: 'empresa',
        user: {
          id: user.id,
          email: user.email,
          role: user.role,
          isActive: user.isActive,
          createdAt: user.createdAt,
        },
        perfil: empresa,
      };
    }

    throw new NotFoundException('Perfil no encontrado');
  }

  // Método para cambiar contraseña
  async cambiarContrasena(userId: string, contrasenaActual: string, contrasenaNueva: string): Promise<void> {
    const user = await this.userRepository.findOne({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    // Verificar contraseña actual
    const isPasswordValid = await bcrypt.compare(contrasenaActual, user.password);
    if (!isPasswordValid) {
      throw new ForbiddenException('La contraseña actual es incorrecta');
    }

    // Hash de la nueva contraseña
    const hashedPassword = await bcrypt.hash(contrasenaNueva, 10);
    user.password = hashedPassword;

    await this.userRepository.save(user);
  }

  // Método para validar disponibilidad de email
  async isEmailAvailable(email: string): Promise<boolean> {
    const user = await this.findByEmail(email);
    return !user;
  }

  // Método para validar disponibilidad de documento
  async isDocumentoAvailable(numeroDocumento: string): Promise<boolean> {
    const conductor = await this.conductorRepository.findOne({
      where: { numeroDocumento },
    });
    return !conductor;
  }

  // Método para validar disponibilidad de NIT
  async isNitAvailable(nit: string): Promise<boolean> {
    const empresa = await this.empresaRepository.findOne({
      where: { nit },
    });
    return !empresa;
  }

  // ====================================
  // MÉTODOS PARA USUARIO (PERSONA NATURAL)
  // ====================================

  async createUsuario(usuarioData: any): Promise<User> {
    // Verificar si el email ya existe
    const existingUser = await this.findByEmail(usuarioData.email);
    if (existingUser) {
      throw new ConflictException('El correo electrónico ya está registrado');
    }

    // Verificar si el número de documento ya existe
    const existingUsuario = await this.usuarioRepository.findOne({
      where: { numeroDocumento: usuarioData.numeroDocumento },
    });
    if (existingUsuario) {
      throw new ConflictException('El número de documento ya está registrado');
    }

    // Hash de la contraseña
    const hashedPassword = await bcrypt.hash(usuarioData.password, 10);

    // Crear usuario
    const user = this.userRepository.create({
      email: usuarioData.email,
      password: hashedPassword,
      role: UserRole.USUARIO,
    });

    const savedUser = await this.userRepository.save(user);

    // Crear usuario (persona natural)
    const usuario = this.usuarioRepository.create({
      user: savedUser,
      nombres: usuarioData.nombres,
      apellidos: usuarioData.apellidos,
      numeroDocumento: usuarioData.numeroDocumento,
      fechaNacimiento: new Date(usuarioData.fechaNacimiento),
      direccion: usuarioData.direccion,
      celular: usuarioData.celular,
    });

    await this.usuarioRepository.save(usuario);

    return savedUser;
  }

  // Método para obtener perfil de usuario (uso público - lanza excepciones)
  async getUsuarioProfilePublic(userId: string, requestUserId?: string) {
    const profile = await this.getUsuarioProfile(userId, requestUserId);
    if (!profile) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }
    return profile;
  }

  // Método para obtener perfil de usuario (uso interno - retorna null)
  async getUsuarioProfile(userId: string, requestUserId?: string) {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!usuario) {
      return null;
    }

    const esDueno = !requestUserId || requestUserId === userId;

    // Foto por defecto si no tiene
    const fotoPerfilUrl = usuario.fotoPerfil || this.getDefaultUsuarioFotoPerfil();

    return {
      id: usuario.id,
      nombreCompleto: `${usuario.nombres} ${usuario.apellidos}`,
      nombres: usuario.nombres,
      apellidos: usuario.apellidos,
      numeroDocumento: esDueno ? usuario.numeroDocumento : '***',
      email: esDueno ? usuario.user.email : '***',
      direccion: esDueno ? usuario.direccion : 'Información privada',
      celular: esDueno ? usuario.celular : usuario.celular.substring(0, 6) + '****',
      totalViajes: usuario.totalViajes,
      calificacion: usuario.calificacion,
      verificado: usuario.verificado,
      fotoPerfil: fotoPerfilUrl,
      informacionPersonal: esDueno ? {
        numeroDocumento: usuario.numeroDocumento,
        correoElectronico: usuario.user.email,
        direccion: usuario.direccion,
        numeroTelefono: usuario.celular,
      } : null,
      createdAt: usuario.createdAt,
      updatedAt: usuario.updatedAt,
    };
  }

  // Actualizar perfil de usuario
  async updateUsuarioProfile(userId: string, updateDto: UpdateUsuarioProfileDto, requestUserId: string) {
    if (userId !== requestUserId) {
      throw new ForbiddenException('No tienes permiso para editar este perfil');
    }

    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    // Actualizar los campos que vienen en el DTO
    Object.assign(usuario, updateDto);

    await this.usuarioRepository.save(usuario);

    return this.getUsuarioProfilePublic(userId, requestUserId);
  }

  // Verificar usuario
  async verificarUsuario(userId: string): Promise<Usuario> {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    usuario.verificado = true;
    await this.usuarioRepository.save(usuario);

    return usuario;
  }

  // Desverificar usuario
  async desverificarUsuario(userId: string): Promise<Usuario> {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    usuario.verificado = false;
    await this.usuarioRepository.save(usuario);

    return usuario;
  }

  // Cambiar estado de verificación del usuario
  async cambiarEstadoVerificacionUsuario(userId: string, verificado: boolean): Promise<Usuario> {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    usuario.verificado = verificado;
    await this.usuarioRepository.save(usuario);

    return usuario;
  }

  // Actualizar foto de perfil de usuario
  async actualizarFotoPerfilUsuario(userId: string, fotoUrl: string): Promise<Usuario> {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    usuario.fotoPerfil = fotoUrl;
    await this.usuarioRepository.save(usuario);

    return usuario;
  }

  // Actualizar calificación de usuario
  async actualizarCalificacionUsuario(userId: string, nuevaCalificacion: number): Promise<Usuario> {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    // Calcular promedio de calificación
    if (usuario.totalViajes > 0) {
      const totalCalificacion = usuario.calificacion * usuario.totalViajes;
      const nuevaCalificacionTotal = totalCalificacion + nuevaCalificacion;
      usuario.calificacion = parseFloat((nuevaCalificacionTotal / (usuario.totalViajes + 1)).toFixed(2));
    } else {
      usuario.calificacion = nuevaCalificacion;
    }

    await this.usuarioRepository.save(usuario);

    return usuario;
  }

  // Incrementar viajes de usuario
  async incrementarViajesUsuario(userId: string): Promise<Usuario> {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    usuario.totalViajes += 1;
    await this.usuarioRepository.save(usuario);

    return usuario;
  }

  // Listar usuarios por estado de verificación
  async getUsuariosByVerificacion(verificado: boolean): Promise<Usuario[]> {
    return this.usuarioRepository.find({
      where: { verificado },
      relations: ['user'],
      select: {
        id: true,
        nombres: true,
        apellidos: true,
        totalViajes: true,
        calificacion: true,
        verificado: true,
        fotoPerfil: true,
        user: {
          id: true,
          email: true,
        },
      },
      order: {
        createdAt: 'DESC',
      },
    });
  }

  // Método para foto por defecto de usuario
  private getDefaultUsuarioFotoPerfil(): string {
    return '/uploads/default/usuario-default.png';
  }

  // Método para buscar usuarios (uso interno o admin)
  async findAllUsuarios(): Promise<Usuario[]> {
    return this.usuarioRepository.find({
      relations: ['user'],
      select: {
        id: true,
        nombres: true,
        apellidos: true,
        totalViajes: true,
        calificacion: true,
        verificado: true,
        fotoPerfil: true,
        user: {
          id: true,
        },
      },
      order: {
        calificacion: 'DESC',
        totalViajes: 'DESC',
      },
    });
  }

  // ====================================
  // MÉTODOS PARA INFORMACIÓN RESUMIDA
  // ====================================

  // Información resumida del conductor
  async getConductorInfoResumida(userId: string) {
    const conductor = await this.conductorRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!conductor) {
      throw new NotFoundException('Perfil de conductor no encontrado');
    }

    const fotoPerfilUrl = conductor.fotoPerfil || this.getDefaultConductorFotoPerfil();

    return {
      id: conductor.id,
      userId: conductor.user.id,
      tipo: 'conductor',
      nombreCompleto: `${conductor.nombres} ${conductor.apellidos}`,
      nombres: conductor.nombres,
      apellidos: conductor.apellidos,
      fotoPerfil: fotoPerfilUrl,
      calificacion: conductor.calificacion,
      totalViajes: conductor.totalViajes,
      verificado: conductor.verificado,
    };
  }

  // Información resumida de la empresa
  async getEmpresaInfoResumida(userId: string) {
    const empresa = await this.empresaRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!empresa) {
      throw new NotFoundException('Perfil de empresa no encontrado');
    }

    const logoUrl = empresa.logo || this.getDefaultEmpresaLogo();

    return {
      id: empresa.id,
      userId: empresa.user.id,
      tipo: 'empresa',
      nombreCompleto: empresa.nombreEmpresa,
      nombreEmpresa: empresa.nombreEmpresa,
      razonSocial: empresa.razonSocial,
      nit: empresa.nit,
      logo: logoUrl,
      calificacion: empresa.calificacion,
      totalViajes: empresa.totalViajes,
      verificado: empresa.verificado,
      // Información de contacto
      contacto: {
        celular: empresa.celular,
        email: empresa.user.email,
        direccion: empresa.direccion,
        nombreRepresentanteLegal: empresa.nombreRepresentanteLegal,
        cedulaRepresentanteLegal: empresa.cedulaRepresentanteLegal,
      },
      tipoSociedad: empresa.tipoSociedad,
      fechaMatricula: empresa.fechaMatricula,
    };
  }

  // Información resumida del usuario (persona natural)
  async getUsuarioInfoResumida(userId: string) {
    const usuario = await this.usuarioRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!usuario) {
      throw new NotFoundException('Perfil de usuario no encontrado');
    }

    const fotoPerfilUrl = usuario.fotoPerfil || this.getDefaultUsuarioFotoPerfil();

    return {
      id: usuario.id,
      userId: usuario.user.id,
      tipo: 'usuario',
      nombreCompleto: `${usuario.nombres} ${usuario.apellidos}`,
      nombres: usuario.nombres,
      apellidos: usuario.apellidos,
      fotoPerfil: fotoPerfilUrl,
      calificacion: usuario.calificacion,
      totalViajes: usuario.totalViajes,
      verificado: usuario.verificado,
    };
  }

  // Información resumida desde la tabla User (detecta automáticamente el tipo)
  async getUserInfoResumida(userId: string) {
    const user = await this.userRepository.findOne({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('Usuario no encontrado');
    }

    // Detectar el tipo de usuario y obtener la información correspondiente
    if (user.role === UserRole.CONDUCTOR) {
      return this.getConductorInfoResumida(userId);
    } else if (user.role === UserRole.EMPRESA) {
      return this.getEmpresaInfoResumida(userId);
    } else if (user.role === UserRole.USUARIO) {
      return this.getUsuarioInfoResumida(userId);
    } else if (user.role === UserRole.ADMINISTRADOR) {
      return this.getAdministradorInfoResumida(userId);
    }

    // Si no tiene rol específico, retornar solo la info básica de user
    return {
      id: user.id,
      userId: user.id,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      createdAt: user.createdAt,
    };
  }

  // ====================================
  // MÉTODOS PARA ADMINISTRADOR
  // ====================================

  async createAdministrador(administradorData: any): Promise<User> {
    // Verificar si el email ya existe
    const existingUser = await this.findByEmail(administradorData.email);
    if (existingUser) {
      throw new ConflictException('El correo electrónico ya está registrado');
    }

    // Verificar si el número de documento ya existe
    const existingAdministrador = await this.administradorRepository.findOne({
      where: { numeroDocumento: administradorData.numeroDocumento },
    });
    if (existingAdministrador) {
      throw new ConflictException('El número de documento ya está registrado');
    }

    // Hash de la contraseña
    const hashedPassword = await bcrypt.hash(administradorData.password, 10);

    // Crear usuario
    const user = this.userRepository.create({
      email: administradorData.email,
      password: hashedPassword,
      role: UserRole.ADMINISTRADOR,
    });

    const savedUser = await this.userRepository.save(user);

    // Crear administrador
    const administrador = this.administradorRepository.create({
      user: savedUser,
      nombres: administradorData.nombres,
      apellidos: administradorData.apellidos,
      numeroDocumento: administradorData.numeroDocumento,
      fechaNacimiento: new Date(administradorData.fechaNacimiento),
      direccion: administradorData.direccion,
      celular: administradorData.celular,
      cargo: administradorData.cargo || null,
      departamento: administradorData.departamento || null,
      verificado: true, // Los administradores están verificados por defecto
      activo: true,
    });

    await this.administradorRepository.save(administrador);

    return savedUser;
  }

  // Método para obtener perfil de administrador (uso público - lanza excepciones)
  async getAdministradorProfilePublic(userId: string, requestUserId?: string) {
    const profile = await this.getAdministradorProfile(userId, requestUserId);
    if (!profile) {
      throw new NotFoundException('Perfil de administrador no encontrado');
    }
    return profile;
  }

  // Método para obtener perfil de administrador (uso interno - retorna null)
  async getAdministradorProfile(userId: string, requestUserId?: string) {
    const administrador = await this.administradorRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!administrador) {
      return null;
    }

    const esDueno = !requestUserId || requestUserId === userId;

    // Foto por defecto si no tiene
    const fotoPerfilUrl = administrador.fotoPerfil || this.getDefaultAdministradorFotoPerfil();

    return {
      id: administrador.id,
      nombreCompleto: `${administrador.nombres} ${administrador.apellidos}`,
      nombres: administrador.nombres,
      apellidos: administrador.apellidos,
      numeroDocumento: esDueno ? administrador.numeroDocumento : '***',
      email: esDueno ? administrador.user.email : '***',
      direccion: esDueno ? administrador.direccion : 'Información privada',
      celular: esDueno ? administrador.celular : administrador.celular.substring(0, 6) + '****',
      cargo: administrador.cargo,
      departamento: administrador.departamento,
      verificado: administrador.verificado,
      activo: administrador.activo,
      fotoPerfil: fotoPerfilUrl,
      informacionPersonal: esDueno ? {
        numeroDocumento: administrador.numeroDocumento,
        correoElectronico: administrador.user.email,
        direccion: administrador.direccion,
        numeroTelefono: administrador.celular,
      } : null,
      createdAt: administrador.createdAt,
      updatedAt: administrador.updatedAt,
    };
  }

  // Actualizar perfil de administrador
  async updateAdministradorProfile(userId: string, updateDto: UpdateAdministradorProfileDto, requestUserId: string) {
    if (userId !== requestUserId) {
      throw new ForbiddenException('No tienes permiso para editar este perfil');
    }

    const administrador = await this.administradorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!administrador) {
      throw new NotFoundException('Perfil de administrador no encontrado');
    }

    // Actualizar los campos que vienen en el DTO
    Object.assign(administrador, updateDto);

    await this.administradorRepository.save(administrador);

    return this.getAdministradorProfilePublic(userId, requestUserId);
  }

  // Actualizar foto de perfil de administrador
  async actualizarFotoPerfilAdministrador(userId: string, fotoUrl: string): Promise<Administrador> {
    const administrador = await this.administradorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!administrador) {
      throw new NotFoundException('Perfil de administrador no encontrado');
    }

    administrador.fotoPerfil = fotoUrl;
    await this.administradorRepository.save(administrador);

    return administrador;
  }

  // Cambiar estado activo/inactivo de administrador
  async cambiarEstadoAdministrador(userId: string, activo: boolean): Promise<Administrador> {
    const administrador = await this.administradorRepository.findOne({
      where: { user: { id: userId } },
    });

    if (!administrador) {
      throw new NotFoundException('Perfil de administrador no encontrado');
    }

    administrador.activo = activo;
    await this.administradorRepository.save(administrador);

    return administrador;
  }

  // Listar todos los administradores
  async findAllAdministradores(): Promise<Administrador[]> {
    return this.administradorRepository.find({
      relations: ['user'],
      select: {
        id: true,
        nombres: true,
        apellidos: true,
        cargo: true,
        departamento: true,
        verificado: true,
        activo: true,
        fotoPerfil: true,
        user: {
          id: true,
          email: true,
        },
      },
      order: {
        createdAt: 'DESC',
      },
    });
  }

  // Método para foto por defecto de administrador
  private getDefaultAdministradorFotoPerfil(): string {
    return '/uploads/default/administrador-default.png';
  }

  // Información resumida del administrador
  async getAdministradorInfoResumida(userId: string) {
    const administrador = await this.administradorRepository.findOne({
      where: { user: { id: userId } },
      relations: ['user'],
    });

    if (!administrador) {
      throw new NotFoundException('Perfil de administrador no encontrado');
    }

    const fotoPerfilUrl = administrador.fotoPerfil || this.getDefaultAdministradorFotoPerfil();

    return {
      id: administrador.id,
      userId: administrador.user.id,
      tipo: 'administrador',
      nombreCompleto: `${administrador.nombres} ${administrador.apellidos}`,
      nombres: administrador.nombres,
      apellidos: administrador.apellidos,
      fotoPerfil: fotoPerfilUrl,
      cargo: administrador.cargo,
      departamento: administrador.departamento,
      verificado: administrador.verificado,
      activo: administrador.activo,
    };
  }
}