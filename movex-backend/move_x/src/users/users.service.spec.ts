import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, BadRequestException } from '@nestjs/common';
import { UsersService } from './users.service';
import { User, UserRole } from './entities/user.entity';
import { Conductor } from './entities/conductor.entity';
import { Empresa } from './entities/empresa.entity';
import { Usuario } from './entities/usuario.entity';
import { repositoryMockFactory } from '../../test/mocks/repositories.mock';
import { mockBaseUser, mockConductor, mockEmpresa, mockUsuario } from '../../test/fixtures/users.fixture';

describe('UsersService', () => {
  let service: UsersService;
  let userRepository: any;
  let conductorRepository: any;
  let empresaRepository: any;
  let usuarioRepository: any;

  const mockUser = mockBaseUser();
  const mockCond = mockConductor();
  const mockEmp = mockEmpresa();
  const mockUsu = mockUsuario();

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UsersService,
        {
          provide: getRepositoryToken(User),
          useFactory: repositoryMockFactory,
        },
        {
          provide: getRepositoryToken(Conductor),
          useFactory: repositoryMockFactory,
        },
        {
          provide: getRepositoryToken(Empresa),
          useFactory: repositoryMockFactory,
        },
        {
          provide: getRepositoryToken(Usuario),
          useFactory: repositoryMockFactory,
        },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
    userRepository = module.get(getRepositoryToken(User));
    conductorRepository = module.get(getRepositoryToken(Conductor));
    empresaRepository = module.get(getRepositoryToken(Empresa));
    usuarioRepository = module.get(getRepositoryToken(Usuario));

    jest.clearAllMocks();
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('findById', () => {
    it('should find a user by ID', async () => {
      userRepository.findOne.mockResolvedValue(mockUser);

      const result = await service.findById('uuid-123');

      expect(result).toEqual(mockUser);
      expect(userRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'uuid-123' },
      });
    });

    it('should return null if user does not exist', async () => {
      userRepository.findOne.mockResolvedValue(null);

      const result = await service.findById('no-existe');

      expect(result).toBeNull();
    });
  });

  describe('findByEmail', () => {
    it('should find a user by email', async () => {
      userRepository.findOne.mockResolvedValue(mockUser);

      const result = await service.findByEmail('test@example.com');

      expect(result).toEqual(mockUser);
      expect(userRepository.findOne).toHaveBeenCalledWith({
        where: { email: 'test@example.com' },
      });
    });

    it('should return null if user not found', async () => {
      userRepository.findOne.mockResolvedValue(null);

      const result = await service.findByEmail('noexiste@example.com');

      expect(result).toBeNull();
    });
  });

  describe('getConductorProfile', () => {
    it('should get conductor profile with transformed data', async () => {
      conductorRepository.findOne.mockResolvedValue(mockCond);

      const result = await service.getConductorProfile('uuid-123', 'uuid-123');

      expect(result).toBeDefined();
      expect(result).toHaveProperty('nombreCompleto');
      expect(result).toHaveProperty('nombres', 'Juan');
      expect(result).toHaveProperty('apellidos', 'Pérez');
      expect(conductorRepository.findOne).toHaveBeenCalledWith({
        where: { user: { id: 'uuid-123' } },
        relations: ['user'],
      });
    });

    it('should return null if conductor does not exist', async () => {
      conductorRepository.findOne.mockResolvedValue(null);

      const result = await service.getConductorProfile('uuid-123');

      expect(result).toBeNull();
    });

    it('should hide sensitive data when requestUserId is different', async () => {
      conductorRepository.findOne.mockResolvedValue(mockCond);

      const result = await service.getConductorProfile('uuid-123', 'other-user-id');

      expect(result).toBeDefined();
      expect(result.numeroDocumento).toBe('***');
      expect(result.email).toBe('***');
    });
  });

  describe('createConductor', () => {
    it('should create a conductor', async () => {
      const createDto = {
        email: 'conductor@example.com',
        password: 'hashedpassword',
        nombres: 'Juan',
        apellidos: 'Pérez',
        documento: '12345678',
        celular: '3001234567',
        lugarResidencia: 'Bogotá',
        tipoVehiculo: 'Camión',
        tipoCarroceria: 'Estacas',
        peso: 5,
        volumen: 20,
        dimensiones: '6x2.5x2.5',
      };

      userRepository.create.mockReturnValue(mockUser);
      userRepository.save.mockResolvedValue(mockUser);
      conductorRepository.create.mockReturnValue(mockCond);
      conductorRepository.save.mockResolvedValue(mockCond);

      const result = await service.createConductor(createDto);

      expect(result).toBeDefined();
      expect(userRepository.create).toHaveBeenCalled();
      expect(conductorRepository.create).toHaveBeenCalled();
    });
  });

  describe('updateConductorProfile', () => {
    it('should update conductor profile when requestUserId matches', async () => {
      const updateDto = {
        nombres: 'Juan Carlos',
        celular: '3009876543',
      };

      conductorRepository.findOne.mockResolvedValue(mockCond);
      const updatedConductor = { ...mockCond, ...updateDto };
      conductorRepository.save.mockResolvedValue(updatedConductor);

      const result = await service.updateConductorProfile('uuid-123', updateDto, 'uuid-123');

      expect(result).toBeDefined();
      expect(result).toHaveProperty('nombreCompleto');
      expect(conductorRepository.save).toHaveBeenCalled();
    });

    it('should throw ForbiddenException when requestUserId does not match', async () => {
      const updateDto = {
        nombres: 'Test',
      };

      let error: any;
      try {
        await service.updateConductorProfile('uuid-123', updateDto, 'other-user-id');
      } catch (e) {
        error = e;
      }

      expect(error).toBeDefined();
      expect(error.name).toBe('ForbiddenException');
    });

    it('should throw NotFoundException if conductor does not exist', async () => {
      const updateDto = {
        nombres: 'Test',
      };

      conductorRepository.findOne.mockResolvedValue(null);

      let error: any;
      try {
        await service.updateConductorProfile('uuid-123', updateDto, 'uuid-123');
      } catch (e) {
        error = e;
      }

      expect(error).toBeDefined();
      expect(error.name).toBe('NotFoundException');
    });
  });
});
