import { User, UserRole } from '../../src/users/entities/user.entity';
import { Conductor } from '../../src/users/entities/conductor.entity';
import { Empresa } from '../../src/users/entities/empresa.entity';
import { Usuario } from '../../src/users/entities/usuario.entity';

export const mockBaseUser = (overrides?: Partial<User>): User => {
  const user = new User();
  user.id = 'uuid-123';
  user.email = 'test@example.com';
  user.password = '$2b$10$hashedpassword';
  user.role = UserRole.CONDUCTOR;
  user.isActive = true;
  user.createdAt = new Date('2025-01-01');
  user.updatedAt = new Date('2025-01-01');

  return Object.assign(user, overrides || {});
};

export const mockConductor = (overrides?: Partial<Conductor>): Conductor => {
  const conductor = new Conductor();
  conductor.id = 'conductor-uuid';
  conductor.user = mockBaseUser({ role: UserRole.CONDUCTOR });
  conductor.nombres = 'Juan';
  conductor.apellidos = 'Pérez';
  conductor.documento = '12345678';
  conductor.celular = '3001234567';
  conductor.lugarResidencia = 'Bogotá';
  conductor.tipoVehiculo = 'Camión';
  conductor.tipoCarroceria = 'Estacas';
  conductor.peso = 5;
  conductor.volumen = 20;
  conductor.dimensiones = '6x2.5x2.5';
  conductor.totalViajes = 0;
  conductor.calificacion = 5.0;
  conductor.verificado = false;
  conductor.fotoPerfil = null;
  conductor.fotoVehiculo = null;

  return Object.assign(conductor, overrides || {});
};

export const mockEmpresa = (overrides?: Partial<Empresa>): Empresa => {
  const empresa = new Empresa();
  empresa.id = 'empresa-uuid';
  empresa.user = mockBaseUser({ role: UserRole.EMPRESA, email: 'empresa@example.com' });
  empresa.nombreEmpresa = 'Test Logistics';
  empresa.razonSocial = 'Test Logistics SAS';
  empresa.NIT = '900123456';
  empresa.fechaMatricula = new Date('2020-01-01');
  empresa.direccion = 'Calle 123';
  empresa.celular = '3001112222';
  empresa.nombreRepresentanteLegal = 'John Doe';
  empresa.cedulaRepresentanteLegal = '10203040';
  empresa.tipoSociedad = 'SAS';
  empresa.verificado = false;
  empresa.calificacion = 5.0;
  empresa.totalViajes = 0;
  empresa.logo = null;

  return Object.assign(empresa, overrides || {});
};

export const mockUsuario = (overrides?: Partial<Usuario>): Usuario => {
  const usuario = new Usuario();
  usuario.id = 'usuario-uuid';
  usuario.user = mockBaseUser({ role: UserRole.USUARIO, email: 'usuario@example.com' });
  usuario.nombres = 'Maria';
  usuario.apellidos = 'González';
  usuario.numeroDocumento = '87654321';
  usuario.fechaNacimiento = new Date('1990-01-01');
  usuario.direccion = 'Carrera 45 #67-89';
  usuario.celular = '3009876543';
  usuario.verificado = false;
  usuario.calificacion = 5.0;
  usuario.totalViajes = 0;
  usuario.fotoPerfil = null;

  return Object.assign(usuario, overrides || {});
};
