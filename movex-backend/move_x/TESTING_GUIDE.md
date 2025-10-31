# Guía Completa de Pruebas con Jest - Move X Backend

## Tabla de Contenidos

1. [Configuración de Jest](#1-configuración-de-jest)
2. [Estructura de Pruebas](#2-estructura-de-pruebas)
3. [Tipos de Pruebas](#3-tipos-de-pruebas)
4. [Pruebas Unitarias](#4-pruebas-unitarias)
5. [Pruebas de Integración](#5-pruebas-de-integración)
6. [Pruebas E2E](#6-pruebas-e2e)
7. [Mocking y Stubs](#7-mocking-y-stubs)
8. [Coverage y Reportes](#8-coverage-y-reportes)
9. [Mejores Prácticas](#9-mejores-prácticas)
10. [Comandos Útiles](#10-comandos-útiles)

---

## 1. Configuración de Jest

### 1.1 Configuración Actual (package.json)

```json
{
  "jest": {
    "moduleFileExtensions": ["js", "json", "ts"],
    "rootDir": "src",
    "testRegex": ".*\\.spec\\.ts$",
    "transform": {
      "^.+\\.(t|j)s$": "ts-jest"
    },
    "collectCoverageFrom": ["**/*.(t|j)s"],
    "coverageDirectory": "../coverage",
    "testEnvironment": "node"
  }
}
```

### 1.2 Configuración Mejorada (Recomendada)

Crea el archivo `jest.config.js` en la raíz del proyecto:

```javascript
module.exports = {
  moduleFileExtensions: ['js', 'json', 'ts'],
  rootDir: 'src',
  testRegex: '.*\\.spec\\.ts$',
  transform: {
    '^.+\\.(t|j)s$': 'ts-jest',
  },
  collectCoverageFrom: [
    '**/*.(t|j)s',
    '!**/*.module.ts',
    '!**/*.dto.ts',
    '!**/*.entity.ts',
    '!**/*.schema.ts',
    '!**/node_modules/**',
    '!**/dist/**',
    '!**/coverage/**',
    '!main.ts',
  ],
  coverageDirectory: '../coverage',
  testEnvironment: 'node',
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 75,
      lines: 80,
      statements: 80,
    },
  },
  moduleNameMapper: {
    '^src/(.*)$': '<rootDir>/$1',
  },
  setupFilesAfterEnv: ['<rootDir>/../test/setup.ts'],
  testTimeout: 10000,
  verbose: true,
};
```

### 1.3 Configuración E2E (test/jest-e2e.json)

```json
{
  "moduleFileExtensions": ["js", "json", "ts"],
  "rootDir": ".",
  "testEnvironment": "node",
  "testRegex": ".e2e-spec.ts$",
  "transform": {
    "^.+\\.(t|j)s$": "ts-jest"
  },
  "coverageDirectory": "./coverage-e2e",
  "testTimeout": 30000,
  "setupFilesAfterEnv": ["./setup-e2e.ts"]
}
```

### 1.4 Archivo de Setup Global (test/setup.ts)

```typescript
import { config } from 'dotenv';

// Cargar variables de entorno de prueba
config({ path: '.env.test' });

// Mock global de console para reducir ruido en tests
global.console = {
  ...console,
  log: jest.fn(),
  debug: jest.fn(),
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
};

// Aumentar timeout para tests largos
jest.setTimeout(10000);
```

### 1.5 Variables de Entorno de Prueba (.env.test)

```env
# Base de datos de prueba
DB_HOST=localhost
DB_PORT=3306
DB_USERNAME=test_user
DB_PASSWORD=test_password
DB_DATABASE=move_x_test
DB_SYNCHRONIZE=true

# MongoDB de prueba
MONGODB_URI=mongodb://localhost:27017/move_x_test

# JWT
JWT_SECRET=test_secret_key_for_testing_only
JWT_EXPIRATION=1h

# Puerto
PORT=3001
NODE_ENV=test
```

---

## 2. Estructura de Pruebas

### 2.1 Organización de Archivos

```
movex-backend/move_x/
├── src/
│   ├── auth/
│   │   ├── auth.service.ts
│   │   ├── auth.service.spec.ts          # Unit tests
│   │   ├── auth.controller.ts
│   │   └── auth.controller.spec.ts       # Unit tests
│   ├── users/
│   │   ├── users.service.ts
│   │   ├── users.service.spec.ts
│   │   ├── users.controller.ts
│   │   └── users.controller.spec.ts
│   └── ...
├── test/
│   ├── setup.ts                          # Setup global
│   ├── setup-e2e.ts                      # Setup E2E
│   ├── jest-e2e.json                     # Config E2E
│   ├── mocks/                            # Mocks compartidos
│   │   ├── repositories.mock.ts
│   │   ├── services.mock.ts
│   │   └── entities.mock.ts
│   ├── fixtures/                         # Datos de prueba
│   │   ├── users.fixture.ts
│   │   ├── cargas.fixture.ts
│   │   └── viajes.fixture.ts
│   └── e2e/                              # Pruebas E2E
│       ├── auth.e2e-spec.ts
│       ├── users.e2e-spec.ts
│       ├── cargas.e2e-spec.ts
│       └── viajes.e2e-spec.ts
└── coverage/                             # Reportes de cobertura
```

### 2.2 Patrón de Nomenclatura

- **Unit tests**: `*.spec.ts` (junto al archivo fuente)
- **Integration tests**: `*.integration.spec.ts`
- **E2E tests**: `*.e2e-spec.ts` (en carpeta `test/e2e/`)

---

## 3. Tipos de Pruebas

### 3.1 Pirámide de Pruebas

```
        /\
       /  \    E2E (10-20%)
      /    \   Pruebas de usuario final
     /------\
    /        \  Integration (20-30%)
   /          \ Pruebas de módulos
  /------------\
 /              \ Unit (50-70%)
/________________\ Pruebas de funciones/métodos
```

### 3.2 Cobertura Objetivo por Tipo

| Tipo | Cobertura | Velocidad | Costo |
|------|-----------|-----------|-------|
| **Unit** | 80%+ | Muy rápida | Bajo |
| **Integration** | 70%+ | Media | Medio |
| **E2E** | 50%+ | Lenta | Alto |

---

## 4. Pruebas Unitarias

### 4.1 Estructura Básica de Test

```typescript
import { Test, TestingModule } from '@nestjs/testing';

describe('NombreDelComponente', () => {
  let service: ServiceClass;
  let mockDependency: jest.Mocked<DependencyClass>;

  beforeAll(async () => {
    // Setup que se ejecuta una vez antes de todos los tests
  });

  beforeEach(async () => {
    // Setup que se ejecuta antes de cada test
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ServiceClass,
        {
          provide: DependencyClass,
          useValue: createMockDependency(),
        },
      ],
    }).compile();

    service = module.get<ServiceClass>(ServiceClass);
  });

  afterEach(() => {
    // Limpieza después de cada test
    jest.clearAllMocks();
  });

  afterAll(async () => {
    // Limpieza final después de todos los tests
  });

  describe('metodo1', () => {
    it('debe hacer X cuando Y', async () => {
      // Arrange (preparar)
      const input = { /* datos */ };

      // Act (actuar)
      const result = await service.metodo1(input);

      // Assert (verificar)
      expect(result).toBeDefined();
      expect(result).toEqual(expectedOutput);
    });

    it('debe lanzar error cuando input es inválido', async () => {
      // Arrange
      const invalidInput = null;

      // Act & Assert
      await expect(service.metodo1(invalidInput)).rejects.toThrow();
    });
  });
});
```

### 4.2 Ejemplo: AuthService Tests

Crea/actualiza `src/auth/auth.service.spec.ts`:

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { JwtService } from '@nestjs/jwt';
import { UnauthorizedException } from '@nestjs/common';
import * as bcrypt from 'bcrypt';
import { AuthService } from './auth.service';
import { UsersService } from '../users/users.service';
import { TokenBlacklistService } from './services/token-blacklist.service';
import { Role } from '../users/entities/user.entity';

// Mock de bcrypt
jest.mock('bcrypt');

describe('AuthService', () => {
  let service: AuthService;
  let usersService: jest.Mocked<UsersService>;
  let jwtService: jest.Mocked<JwtService>;
  let tokenBlacklistService: jest.Mocked<TokenBlacklistService>;

  const mockUser = {
    id: '123e4567-e89b-12d3-a456-426614174000',
    email: 'test@example.com',
    password: '$2b$10$hashedpassword',
    role: Role.CONDUCTOR,
    isActive: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  const mockUserWithoutPassword = {
    id: mockUser.id,
    email: mockUser.email,
    role: mockUser.role,
    isActive: mockUser.isActive,
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: UsersService,
          useValue: {
            findByEmail: jest.fn(),
            findById: jest.fn(),
            create: jest.fn(),
          },
        },
        {
          provide: JwtService,
          useValue: {
            sign: jest.fn(),
            verify: jest.fn(),
          },
        },
        {
          provide: TokenBlacklistService,
          useValue: {
            addToken: jest.fn(),
            isTokenBlacklisted: jest.fn(),
            getBlacklistStats: jest.fn(),
          },
        },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
    usersService = module.get(UsersService);
    jwtService = module.get(JwtService);
    tokenBlacklistService = module.get(TokenBlacklistService);

    // Reset mocks
    jest.clearAllMocks();
  });

  describe('validateUser', () => {
    it('debe validar usuario con credenciales correctas', async () => {
      // Arrange
      usersService.findByEmail.mockResolvedValue(mockUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(true);

      // Act
      const result = await service.validateUser('test@example.com', 'password123');

      // Assert
      expect(result).toEqual(mockUserWithoutPassword);
      expect(usersService.findByEmail).toHaveBeenCalledWith('test@example.com');
      expect(bcrypt.compare).toHaveBeenCalledWith('password123', mockUser.password);
    });

    it('debe retornar null si el usuario no existe', async () => {
      // Arrange
      usersService.findByEmail.mockResolvedValue(null);

      // Act
      const result = await service.validateUser('noexiste@example.com', 'password');

      // Assert
      expect(result).toBeNull();
      expect(usersService.findByEmail).toHaveBeenCalledWith('noexiste@example.com');
      expect(bcrypt.compare).not.toHaveBeenCalled();
    });

    it('debe retornar null si la contraseña es incorrecta', async () => {
      // Arrange
      usersService.findByEmail.mockResolvedValue(mockUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(false);

      // Act
      const result = await service.validateUser('test@example.com', 'wrongpassword');

      // Assert
      expect(result).toBeNull();
      expect(bcrypt.compare).toHaveBeenCalledWith('wrongpassword', mockUser.password);
    });

    it('debe retornar null si el usuario está inactivo', async () => {
      // Arrange
      const inactiveUser = { ...mockUser, isActive: false };
      usersService.findByEmail.mockResolvedValue(inactiveUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(true);

      // Act
      const result = await service.validateUser('test@example.com', 'password123');

      // Assert
      expect(result).toBeNull();
    });
  });

  describe('login', () => {
    it('debe generar un token JWT válido', async () => {
      // Arrange
      const mockToken = 'jwt.token.here';
      jwtService.sign.mockReturnValue(mockToken);

      // Act
      const result = await service.login(mockUser);

      // Assert
      expect(result).toEqual({ access_token: mockToken });
      expect(jwtService.sign).toHaveBeenCalledWith({
        email: mockUser.email,
        sub: mockUser.id,
        role: mockUser.role,
      });
    });

    it('debe incluir información correcta en el payload', async () => {
      // Arrange
      jwtService.sign.mockReturnValue('token');

      // Act
      await service.login(mockUser);

      // Assert
      const signCall = jwtService.sign.mock.calls[0][0];
      expect(signCall).toHaveProperty('email', mockUser.email);
      expect(signCall).toHaveProperty('sub', mockUser.id);
      expect(signCall).toHaveProperty('role', mockUser.role);
    });
  });

  describe('register', () => {
    const registerDto = {
      email: 'nuevo@example.com',
      password: 'Password123!',
      // ... otros campos según el role
    };

    it('debe registrar un nuevo conductor', async () => {
      // Arrange
      const hashedPassword = '$2b$10$newhashed';
      (bcrypt.hash as jest.Mock).mockResolvedValue(hashedPassword);
      usersService.create.mockResolvedValue({ ...mockUser, email: registerDto.email });

      // Act
      const result = await service.registerConductor(registerDto);

      // Assert
      expect(result).toBeDefined();
      expect(bcrypt.hash).toHaveBeenCalledWith(registerDto.password, 10);
      expect(usersService.create).toHaveBeenCalledWith(
        expect.objectContaining({
          email: registerDto.email,
          password: hashedPassword,
        })
      );
    });

    it('debe lanzar error si el email ya existe', async () => {
      // Arrange
      usersService.create.mockRejectedValue(new Error('Email already exists'));

      // Act & Assert
      await expect(service.registerConductor(registerDto)).rejects.toThrow();
    });
  });

  describe('logout', () => {
    it('debe agregar el token a la lista negra', async () => {
      // Arrange
      const token = 'jwt.token.to.revoke';
      tokenBlacklistService.addToken.mockResolvedValue(undefined);

      // Act
      await service.logout(token);

      // Assert
      expect(tokenBlacklistService.addToken).toHaveBeenCalledWith(token);
    });
  });

  describe('validateToken', () => {
    it('debe validar token válido no revocado', async () => {
      // Arrange
      const token = 'valid.jwt.token';
      const payload = { sub: mockUser.id, email: mockUser.email };
      jwtService.verify.mockReturnValue(payload);
      tokenBlacklistService.isTokenBlacklisted.mockResolvedValue(false);

      // Act
      const result = await service.validateToken(token);

      // Assert
      expect(result).toBeTruthy();
      expect(jwtService.verify).toHaveBeenCalledWith(token);
      expect(tokenBlacklistService.isTokenBlacklisted).toHaveBeenCalledWith(token);
    });

    it('debe rechazar token en lista negra', async () => {
      // Arrange
      const token = 'revoked.jwt.token';
      jwtService.verify.mockReturnValue({ sub: mockUser.id });
      tokenBlacklistService.isTokenBlacklisted.mockResolvedValue(true);

      // Act & Assert
      await expect(service.validateToken(token)).rejects.toThrow(UnauthorizedException);
    });

    it('debe rechazar token inválido', async () => {
      // Arrange
      const token = 'invalid.token';
      jwtService.verify.mockImplementation(() => {
        throw new Error('Invalid token');
      });

      // Act & Assert
      await expect(service.validateToken(token)).rejects.toThrow();
    });
  });
});
```

### 4.3 Ejemplo: UsersService Tests

Crea/actualiza `src/users/users.service.spec.ts`:

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { NotFoundException, BadRequestException } from '@nestjs/common';
import { UsersService } from './users.service';
import { User, Role } from './entities/user.entity';
import { Conductor } from './entities/conductor.entity';
import { Empresa } from './entities/empresa.entity';
import { Usuario } from './entities/usuario.entity';

describe('UsersService', () => {
  let service: UsersService;
  let userRepository: jest.Mocked<Repository<User>>;
  let conductorRepository: jest.Mocked<Repository<Conductor>>;
  let empresaRepository: jest.Mocked<Repository<Empresa>>;
  let usuarioRepository: jest.Mocked<Repository<Usuario>>;

  const mockUser: User = {
    id: 'uuid-123',
    email: 'test@example.com',
    password: 'hashed',
    role: Role.CONDUCTOR,
    isActive: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  const mockConductor: Conductor = {
    id: 'conductor-uuid',
    user: mockUser,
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
    totalViajes: 10,
    calificacion: 4.5,
    verificado: true,
    fotoPerfil: null,
    fotoVehiculo: null,
  };

  // Mock repository factory
  const createMockRepository = () => ({
    find: jest.fn(),
    findOne: jest.fn(),
    findOneBy: jest.fn(),
    create: jest.fn(),
    save: jest.fn(),
    update: jest.fn(),
    delete: jest.fn(),
    createQueryBuilder: jest.fn(),
  });

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UsersService,
        {
          provide: getRepositoryToken(User),
          useValue: createMockRepository(),
        },
        {
          provide: getRepositoryToken(Conductor),
          useValue: createMockRepository(),
        },
        {
          provide: getRepositoryToken(Empresa),
          useValue: createMockRepository(),
        },
        {
          provide: getRepositoryToken(Usuario),
          useValue: createMockRepository(),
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

  describe('findById', () => {
    it('debe encontrar un usuario por ID', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(mockUser);

      // Act
      const result = await service.findById('uuid-123');

      // Assert
      expect(result).toEqual(mockUser);
      expect(userRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'uuid-123' },
      });
    });

    it('debe lanzar NotFoundException si el usuario no existe', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(null);

      // Act & Assert
      await expect(service.findById('no-existe')).rejects.toThrow(NotFoundException);
    });
  });

  describe('findByEmail', () => {
    it('debe encontrar un usuario por email', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(mockUser);

      // Act
      const result = await service.findByEmail('test@example.com');

      // Assert
      expect(result).toEqual(mockUser);
      expect(userRepository.findOne).toHaveBeenCalledWith({
        where: { email: 'test@example.com' },
      });
    });

    it('debe retornar null si no encuentra el usuario', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(null);

      // Act
      const result = await service.findByEmail('noexiste@example.com');

      // Assert
      expect(result).toBeNull();
    });
  });

  describe('getConductorProfile', () => {
    it('debe obtener el perfil completo del conductor', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(mockUser);
      conductorRepository.findOne.mockResolvedValue(mockConductor);

      // Act
      const result = await service.getConductorProfile('uuid-123');

      // Assert
      expect(result).toEqual(mockConductor);
      expect(conductorRepository.findOne).toHaveBeenCalledWith({
        where: { user: { id: 'uuid-123' } },
        relations: ['user'],
      });
    });

    it('debe lanzar NotFoundException si el usuario no es conductor', async () => {
      // Arrange
      const nonConductorUser = { ...mockUser, role: Role.EMPRESA };
      userRepository.findOne.mockResolvedValue(nonConductorUser);

      // Act & Assert
      await expect(service.getConductorProfile('uuid-123')).rejects.toThrow(
        BadRequestException
      );
    });

    it('debe lanzar NotFoundException si el perfil no existe', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(mockUser);
      conductorRepository.findOne.mockResolvedValue(null);

      // Act & Assert
      await expect(service.getConductorProfile('uuid-123')).rejects.toThrow(
        NotFoundException
      );
    });
  });

  describe('updateConductorProfile', () => {
    const updateDto = {
      nombres: 'Juan Carlos',
      celular: '3009876543',
    };

    it('debe actualizar el perfil del conductor', async () => {
      // Arrange
      userRepository.findOne.mockResolvedValue(mockUser);
      conductorRepository.findOne.mockResolvedValue(mockConductor);
      const updatedConductor = { ...mockConductor, ...updateDto };
      conductorRepository.save.mockResolvedValue(updatedConductor);

      // Act
      const result = await service.updateConductorProfile('uuid-123', updateDto);

      // Assert
      expect(result).toEqual(updatedConductor);
      expect(conductorRepository.save).toHaveBeenCalledWith(
        expect.objectContaining(updateDto)
      );
    });

    it('debe validar que el usuario sea conductor antes de actualizar', async () => {
      // Arrange
      const empresaUser = { ...mockUser, role: Role.EMPRESA };
      userRepository.findOne.mockResolvedValue(empresaUser);

      // Act & Assert
      await expect(
        service.updateConductorProfile('uuid-123', updateDto)
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('toggleVerification', () => {
    it('debe verificar un conductor no verificado', async () => {
      // Arrange
      const unverifiedConductor = { ...mockConductor, verificado: false };
      conductorRepository.findOne.mockResolvedValue(unverifiedConductor);
      conductorRepository.save.mockResolvedValue({ ...unverifiedConductor, verificado: true });

      // Act
      const result = await service.toggleVerification('conductor-uuid', true);

      // Assert
      expect(result.verificado).toBe(true);
      expect(conductorRepository.save).toHaveBeenCalled();
    });

    it('debe desverificar un conductor verificado', async () => {
      // Arrange
      conductorRepository.findOne.mockResolvedValue(mockConductor);
      conductorRepository.save.mockResolvedValue({ ...mockConductor, verificado: false });

      // Act
      const result = await service.toggleVerification('conductor-uuid', false);

      // Assert
      expect(result.verificado).toBe(false);
    });
  });

  describe('incrementarTotalViajes', () => {
    it('debe incrementar el contador de viajes del conductor', async () => {
      // Arrange
      const conductorConViajes = { ...mockConductor, totalViajes: 10 };
      conductorRepository.findOne.mockResolvedValue(conductorConViajes);
      conductorRepository.save.mockResolvedValue({ ...conductorConViajes, totalViajes: 11 });

      // Act
      await service.incrementarTotalViajes('conductor-uuid');

      // Assert
      expect(conductorRepository.save).toHaveBeenCalledWith(
        expect.objectContaining({ totalViajes: 11 })
      );
    });
  });
});
```

### 4.4 Ejemplo: CargasService Tests

Crea/actualiza `src/cargas/cargas.service.spec.ts`:

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ForbiddenException, NotFoundException } from '@nestjs/common';
import { CargasService } from './cargas.service';
import { Carga, EstadoCarga, TipoCarga } from './entities/carga.entity';
import { Role } from '../users/entities/user.entity';

describe('CargasService', () => {
  let service: CargasService;
  let repository: jest.Mocked<Repository<Carga>>;

  const mockEmpresaUser = {
    id: 'empresa-uuid',
    email: 'empresa@example.com',
    role: Role.EMPRESA,
  };

  const mockConductorUser = {
    id: 'conductor-uuid',
    email: 'conductor@example.com',
    role: Role.CONDUCTOR,
  };

  const mockCarga: Carga = {
    id: 'carga-uuid',
    tipoCarga: TipoCarga.GENERAL,
    descripcion: 'Carga de prueba',
    ciudadOrigen: 'Bogotá',
    latitudOrigen: 4.7110,
    longitudOrigen: -74.0721,
    ciudadDestino: 'Medellín',
    latitudDestino: 6.2442,
    longitudDestino: -75.5812,
    distanciaKm: 415,
    tipoVehiculo: 'Camión',
    tipoCarroceria: 'Estacas',
    peso: 3.5,
    ancho: 2,
    alto: 2,
    largo: 5,
    valorEstimado: 800000,
    estado: EstadoCarga.PUBLICADA,
    publicadoPor: mockEmpresaUser as any,
    conductorAsignado: null,
    fechaPublicacion: new Date(),
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  const createMockRepository = () => ({
    create: jest.fn(),
    save: jest.fn(),
    find: jest.fn(),
    findOne: jest.fn(),
    findOneBy: jest.fn(),
    update: jest.fn(),
    delete: jest.fn(),
    createQueryBuilder: jest.fn(() => ({
      where: jest.fn().mockReturnThis(),
      andWhere: jest.fn().mockReturnThis(),
      leftJoinAndSelect: jest.fn().mockReturnThis(),
      orderBy: jest.fn().mockReturnThis(),
      skip: jest.fn().mockReturnThis(),
      take: jest.fn().mockReturnThis(),
      getMany: jest.fn(),
      getOne: jest.fn(),
      getCount: jest.fn(),
    })),
  });

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        CargasService,
        {
          provide: getRepositoryToken(Carga),
          useValue: createMockRepository(),
        },
      ],
    }).compile();

    service = module.get<CargasService>(CargasService);
    repository = module.get(getRepositoryToken(Carga));

    jest.clearAllMocks();
  });

  describe('create', () => {
    const createCargaDto = {
      tipoCarga: TipoCarga.GENERAL,
      descripcion: 'Nueva carga',
      ciudadOrigen: 'Bogotá',
      ciudadDestino: 'Cali',
      tipoVehiculo: 'Camión',
      peso: 2.5,
      valorEstimado: 500000,
    };

    it('debe crear una carga nueva para una empresa', async () => {
      // Arrange
      repository.create.mockReturnValue(mockCarga as any);
      repository.save.mockResolvedValue(mockCarga);

      // Act
      const result = await service.create(createCargaDto, mockEmpresaUser as any);

      // Assert
      expect(result).toEqual(mockCarga);
      expect(repository.create).toHaveBeenCalledWith(
        expect.objectContaining({
          ...createCargaDto,
          publicadoPor: mockEmpresaUser,
          estado: EstadoCarga.PUBLICADA,
        })
      );
      expect(repository.save).toHaveBeenCalled();
    });

    it('debe lanzar ForbiddenException si el usuario no es empresa', async () => {
      // Act & Assert
      await expect(
        service.create(createCargaDto, mockConductorUser as any)
      ).rejects.toThrow(ForbiddenException);

      expect(repository.create).not.toHaveBeenCalled();
    });

    it('debe establecer el estado inicial como PUBLICADA', async () => {
      // Arrange
      repository.create.mockReturnValue(mockCarga as any);
      repository.save.mockResolvedValue(mockCarga);

      // Act
      await service.create(createCargaDto, mockEmpresaUser as any);

      // Assert
      expect(repository.create).toHaveBeenCalledWith(
        expect.objectContaining({
          estado: EstadoCarga.PUBLICADA,
        })
      );
    });
  });

  describe('findAll', () => {
    it('debe retornar todas las cargas con filtros', async () => {
      // Arrange
      const cargas = [mockCarga];
      const qb = repository.createQueryBuilder();
      (qb.getMany as jest.Mock).mockResolvedValue(cargas);

      // Act
      const result = await service.findAll({ estado: EstadoCarga.PUBLICADA });

      // Assert
      expect(result).toEqual(cargas);
      expect(repository.createQueryBuilder).toHaveBeenCalled();
    });

    it('debe aplicar filtro de tipo de carga', async () => {
      // Arrange
      const qb = repository.createQueryBuilder();
      (qb.getMany as jest.Mock).mockResolvedValue([mockCarga]);

      // Act
      await service.findAll({ tipoCarga: TipoCarga.GENERAL });

      // Assert
      expect(qb.andWhere).toHaveBeenCalledWith(
        'carga.tipoCarga = :tipoCarga',
        { tipoCarga: TipoCarga.GENERAL }
      );
    });
  });

  describe('findOne', () => {
    it('debe encontrar una carga por ID', async () => {
      // Arrange
      repository.findOne.mockResolvedValue(mockCarga);

      // Act
      const result = await service.findOne('carga-uuid');

      // Assert
      expect(result).toEqual(mockCarga);
      expect(repository.findOne).toHaveBeenCalledWith({
        where: { id: 'carga-uuid' },
        relations: ['publicadoPor', 'conductorAsignado'],
      });
    });

    it('debe lanzar NotFoundException si la carga no existe', async () => {
      // Arrange
      repository.findOne.mockResolvedValue(null);

      // Act & Assert
      await expect(service.findOne('no-existe')).rejects.toThrow(NotFoundException);
    });
  });

  describe('asignarConductor', () => {
    it('debe asignar un conductor a una carga', async () => {
      // Arrange
      repository.findOne.mockResolvedValue(mockCarga);
      const cargaAsignada = {
        ...mockCarga,
        conductorAsignado: mockConductorUser as any,
        estado: EstadoCarga.ASIGNADA,
      };
      repository.save.mockResolvedValue(cargaAsignada);

      // Act
      const result = await service.asignarConductor(
        'carga-uuid',
        'conductor-uuid',
        mockEmpresaUser as any
      );

      // Assert
      expect(result.estado).toBe(EstadoCarga.ASIGNADA);
      expect(result.conductorAsignado).toBeDefined();
      expect(repository.save).toHaveBeenCalled();
    });

    it('debe validar que solo el publicador puede asignar conductor', async () => {
      // Arrange
      repository.findOne.mockResolvedValue(mockCarga);
      const otroUsuario = { ...mockEmpresaUser, id: 'otro-uuid' };

      // Act & Assert
      await expect(
        service.asignarConductor('carga-uuid', 'conductor-uuid', otroUsuario as any)
      ).rejects.toThrow(ForbiddenException);
    });

    it('debe validar que la carga esté en estado PUBLICADA', async () => {
      // Arrange
      const cargaEnTransito = { ...mockCarga, estado: EstadoCarga.EN_TRANSITO };
      repository.findOne.mockResolvedValue(cargaEnTransito);

      // Act & Assert
      await expect(
        service.asignarConductor('carga-uuid', 'conductor-uuid', mockEmpresaUser as any)
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('cambiarEstado', () => {
    it('debe cambiar el estado de la carga', async () => {
      // Arrange
      repository.findOne.mockResolvedValue(mockCarga);
      const cargaActualizada = { ...mockCarga, estado: EstadoCarga.EN_TRANSITO };
      repository.save.mockResolvedValue(cargaActualizada);

      // Act
      const result = await service.cambiarEstado(
        'carga-uuid',
        EstadoCarga.EN_TRANSITO,
        mockEmpresaUser as any
      );

      // Assert
      expect(result.estado).toBe(EstadoCarga.EN_TRANSITO);
      expect(repository.save).toHaveBeenCalled();
    });

    it('debe validar transiciones de estado válidas', async () => {
      // Arrange
      const cargaEntregada = { ...mockCarga, estado: EstadoCarga.ENTREGADA };
      repository.findOne.mockResolvedValue(cargaEntregada);

      // Act & Assert
      await expect(
        service.cambiarEstado('carga-uuid', EstadoCarga.PUBLICADA, mockEmpresaUser as any)
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('cancelar', () => {
    it('debe cancelar una carga publicada', async () => {
      // Arrange
      repository.findOne.mockResolvedValue(mockCarga);
      const cargaCancelada = { ...mockCarga, estado: EstadoCarga.CANCELADA };
      repository.save.mockResolvedValue(cargaCancelada);

      // Act
      const result = await service.cancelar('carga-uuid', mockEmpresaUser as any);

      // Assert
      expect(result.estado).toBe(EstadoCarga.CANCELADA);
    });

    it('no debe permitir cancelar carga ya entregada', async () => {
      // Arrange
      const cargaEntregada = { ...mockCarga, estado: EstadoCarga.ENTREGADA };
      repository.findOne.mockResolvedValue(cargaEntregada);

      // Act & Assert
      await expect(
        service.cancelar('carga-uuid', mockEmpresaUser as any)
      ).rejects.toThrow(BadRequestException);
    });
  });

  describe('getEstadisticas', () => {
    it('debe retornar estadísticas de cargas', async () => {
      // Arrange
      const qb = repository.createQueryBuilder();
      (qb.getCount as jest.Mock)
        .mockResolvedValueOnce(50) // total
        .mockResolvedValueOnce(20) // publicadas
        .mockResolvedValueOnce(15) // asignadas
        .mockResolvedValueOnce(10) // en transito
        .mockResolvedValueOnce(5); // entregadas

      // Act
      const result = await service.getEstadisticas(mockEmpresaUser as any);

      // Assert
      expect(result).toEqual({
        total: 50,
        publicadas: 20,
        asignadas: 15,
        enTransito: 10,
        entregadas: 5,
      });
    });
  });
});
```

---

## 5. Pruebas de Integración

### 5.1 Estructura de Test de Integración

Las pruebas de integración verifican que múltiples componentes trabajen juntos correctamente.

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigModule } from '@nestjs/config';

describe('AuthModule Integration Tests', () => {
  let module: TestingModule;
  let authService: AuthService;
  let usersService: UsersService;

  beforeAll(async () => {
    module = await Test.createTestingModule({
      imports: [
        ConfigModule.forRoot({
          envFilePath: '.env.test',
        }),
        TypeOrmModule.forRoot({
          type: 'mysql',
          host: process.env.DB_HOST,
          port: parseInt(process.env.DB_PORT),
          username: process.env.DB_USERNAME,
          password: process.env.DB_PASSWORD,
          database: process.env.DB_DATABASE,
          entities: [User, Conductor, Empresa, Usuario, RevokedToken],
          synchronize: true,
          dropSchema: true, // Limpiar DB antes de tests
        }),
        AuthModule,
        UsersModule,
      ],
    }).compile();

    authService = module.get<AuthService>(AuthService);
    usersService = module.get<UsersService>(UsersService);
  });

  afterAll(async () => {
    await module.close();
  });

  describe('User Registration and Login Flow', () => {
    it('debe registrar un nuevo conductor, hacer login y obtener token', async () => {
      // Arrange
      const registerDto = {
        email: 'test.conductor@example.com',
        password: 'Password123!',
        nombres: 'Test',
        apellidos: 'Conductor',
        documento: '12345678',
        celular: '3001234567',
        // ... otros campos
      };

      // Act - Registro
      const registered = await authService.registerConductor(registerDto);
      expect(registered).toBeDefined();
      expect(registered.email).toBe(registerDto.email);

      // Act - Login
      const loginResult = await authService.login(registered);
      expect(loginResult.access_token).toBeDefined();

      // Act - Validar token
      const isValid = await authService.validateToken(loginResult.access_token);
      expect(isValid).toBeTruthy();

      // Act - Obtener perfil
      const profile = await usersService.getConductorProfile(registered.id);
      expect(profile.nombres).toBe(registerDto.nombres);
    });
  });
});
```

### 5.2 Ejemplo: Cargas Integration Test

```typescript
// src/cargas/cargas.integration.spec.ts
import { Test, TestingModule } from '@nestjs/testing';
import { TypeOrmModule } from '@nestjs/typeorm';
import { CargasModule } from './cargas.module';
import { UsersModule } from '../users/users.module';
import { CargasService } from './cargas.service';
import { UsersService } from '../users/users.service';
import { Carga, EstadoCarga } from './entities/carga.entity';

describe('CargasModule Integration', () => {
  let module: TestingModule;
  let cargasService: CargasService;
  let usersService: UsersService;
  let empresaUser: any;
  let conductorUser: any;

  beforeAll(async () => {
    module = await Test.createTestingModule({
      imports: [
        TypeOrmModule.forRoot({
          type: 'mysql',
          host: process.env.DB_HOST,
          port: parseInt(process.env.DB_PORT),
          username: process.env.DB_USERNAME,
          password: process.env.DB_PASSWORD,
          database: process.env.DB_DATABASE,
          autoLoadEntities: true,
          synchronize: true,
          dropSchema: true,
        }),
        CargasModule,
        UsersModule,
      ],
    }).compile();

    cargasService = module.get<CargasService>(CargasService);
    usersService = module.get<UsersService>(UsersService);

    // Crear usuarios de prueba
    empresaUser = await usersService.create({
      email: 'empresa@test.com',
      password: 'password',
      role: Role.EMPRESA,
    });

    conductorUser = await usersService.create({
      email: 'conductor@test.com',
      password: 'password',
      role: Role.CONDUCTOR,
    });
  });

  afterAll(async () => {
    await module.close();
  });

  describe('Flujo completo de carga', () => {
    it('debe crear, asignar, iniciar y completar una carga', async () => {
      // 1. Empresa crea una carga
      const carga = await cargasService.create({
        tipoCarga: TipoCarga.GENERAL,
        descripcion: 'Test carga',
        ciudadOrigen: 'Bogotá',
        ciudadDestino: 'Medellín',
        peso: 3,
        valorEstimado: 500000,
      }, empresaUser);

      expect(carga.estado).toBe(EstadoCarga.PUBLICADA);
      expect(carga.id).toBeDefined();

      // 2. Empresa asigna conductor
      const cargaAsignada = await cargasService.asignarConductor(
        carga.id,
        conductorUser.id,
        empresaUser
      );

      expect(cargaAsignada.estado).toBe(EstadoCarga.ASIGNADA);
      expect(cargaAsignada.conductorAsignado.id).toBe(conductorUser.id);

      // 3. Cambiar a en tránsito
      const cargaEnTransito = await cargasService.cambiarEstado(
        carga.id,
        EstadoCarga.EN_TRANSITO,
        empresaUser
      );

      expect(cargaEnTransito.estado).toBe(EstadoCarga.EN_TRANSITO);

      // 4. Completar carga
      const cargaEntregada = await cargasService.cambiarEstado(
        carga.id,
        EstadoCarga.ENTREGADA,
        empresaUser
      );

      expect(cargaEntregada.estado).toBe(EstadoCarga.ENTREGADA);
    });
  });
});
```

---

## 6. Pruebas E2E

### 6.1 Setup E2E

Crea `test/setup-e2e.ts`:

```typescript
import { config } from 'dotenv';

// Cargar variables de entorno de prueba
config({ path: '.env.test' });

// Timeout para pruebas E2E
jest.setTimeout(30000);
```

### 6.2 Ejemplo: Auth E2E Tests

Crea `test/e2e/auth.e2e-spec.ts`:

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../../src/app.module';
import { getConnection } from 'typeorm';

describe('Auth E2E Tests', () => {
  let app: INestApplication;
  let accessToken: string;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();

    // Configurar la app igual que en main.ts
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        transform: true,
      })
    );
    app.setGlobalPrefix('api');
    app.enableCors();

    await app.init();

    // Limpiar base de datos
    const connection = getConnection();
    await connection.synchronize(true);
  });

  afterAll(async () => {
    await app.close();
  });

  describe('/api/auth/register/conductor (POST)', () => {
    it('debe registrar un nuevo conductor con datos válidos', () => {
      return request(app.getHttpServer())
        .post('/api/auth/register/conductor')
        .send({
          email: 'conductor.test@example.com',
          password: 'Password123!',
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
        })
        .expect(201)
        .expect((res) => {
          expect(res.body).toHaveProperty('id');
          expect(res.body).toHaveProperty('email', 'conductor.test@example.com');
          expect(res.body).not.toHaveProperty('password');
        });
    });

    it('debe rechazar registro con email duplicado', async () => {
      // Registrar primer usuario
      await request(app.getHttpServer())
        .post('/api/auth/register/conductor')
        .send({
          email: 'duplicado@example.com',
          password: 'Password123!',
          nombres: 'Test',
          apellidos: 'User',
          documento: '11111111',
          celular: '3001111111',
          // ... otros campos
        })
        .expect(201);

      // Intentar registrar con mismo email
      return request(app.getHttpServer())
        .post('/api/auth/register/conductor')
        .send({
          email: 'duplicado@example.com',
          password: 'Password456!',
          nombres: 'Test2',
          apellidos: 'User2',
          documento: '22222222',
          celular: '3002222222',
          // ... otros campos
        })
        .expect(400);
    });

    it('debe rechazar registro con datos inválidos', () => {
      return request(app.getHttpServer())
        .post('/api/auth/register/conductor')
        .send({
          email: 'invalido',
          password: '123', // muy corta
          // faltan campos requeridos
        })
        .expect(400)
        .expect((res) => {
          expect(res.body.message).toBeDefined();
        });
    });
  });

  describe('/api/auth/login (POST)', () => {
    beforeAll(async () => {
      // Registrar usuario para login
      await request(app.getHttpServer())
        .post('/api/auth/register/empresa')
        .send({
          email: 'empresa.login@example.com',
          password: 'Password123!',
          nombreEmpresa: 'Test Company',
          NIT: '900123456',
          // ... otros campos
        });
    });

    it('debe hacer login con credenciales válidas', () => {
      return request(app.getHttpServer())
        .post('/api/auth/login')
        .send({
          email: 'empresa.login@example.com',
          password: 'Password123!',
        })
        .expect(200)
        .expect((res) => {
          expect(res.body).toHaveProperty('access_token');
          expect(typeof res.body.access_token).toBe('string');
          accessToken = res.body.access_token; // Guardar para otros tests
        });
    });

    it('debe rechazar login con contraseña incorrecta', () => {
      return request(app.getHttpServer())
        .post('/api/auth/login')
        .send({
          email: 'empresa.login@example.com',
          password: 'WrongPassword!',
        })
        .expect(401);
    });

    it('debe rechazar login con email no existente', () => {
      return request(app.getHttpServer())
        .post('/api/auth/login')
        .send({
          email: 'noexiste@example.com',
          password: 'Password123!',
        })
        .expect(401);
    });
  });

  describe('/api/auth/profile (GET)', () => {
    let token: string;

    beforeAll(async () => {
      // Crear y hacer login con un usuario
      await request(app.getHttpServer())
        .post('/api/auth/register/conductor')
        .send({
          email: 'profile.test@example.com',
          password: 'Password123!',
          nombres: 'Profile',
          apellidos: 'Test',
          documento: '99999999',
          celular: '3009999999',
          // ... otros campos
        });

      const loginResponse = await request(app.getHttpServer())
        .post('/api/auth/login')
        .send({
          email: 'profile.test@example.com',
          password: 'Password123!',
        });

      token = loginResponse.body.access_token;
    });

    it('debe obtener perfil con token válido', () => {
      return request(app.getHttpServer())
        .get('/api/auth/profile')
        .set('Authorization', `Bearer ${token}`)
        .expect(200)
        .expect((res) => {
          expect(res.body).toHaveProperty('email', 'profile.test@example.com');
          expect(res.body).toHaveProperty('role');
          expect(res.body).not.toHaveProperty('password');
        });
    });

    it('debe rechazar acceso sin token', () => {
      return request(app.getHttpServer())
        .get('/api/auth/profile')
        .expect(401);
    });

    it('debe rechazar token inválido', () => {
      return request(app.getHttpServer())
        .get('/api/auth/profile')
        .set('Authorization', 'Bearer token.invalido.aqui')
        .expect(401);
    });
  });

  describe('/api/auth/logout (POST)', () => {
    let token: string;

    beforeAll(async () => {
      // Crear y hacer login
      await request(app.getHttpServer())
        .post('/api/auth/register/usuario')
        .send({
          email: 'logout.test@example.com',
          password: 'Password123!',
          nombres: 'Logout',
          apellidos: 'Test',
          numeroDocumento: '88888888',
          celular: '3008888888',
          // ... otros campos
        });

      const loginResponse = await request(app.getHttpServer())
        .post('/api/auth/login')
        .send({
          email: 'logout.test@example.com',
          password: 'Password123!',
        });

      token = loginResponse.body.access_token;
    });

    it('debe hacer logout exitosamente', async () => {
      // Hacer logout
      await request(app.getHttpServer())
        .post('/api/auth/logout')
        .set('Authorization', `Bearer ${token}`)
        .expect(200);

      // Intentar usar el token revocado
      return request(app.getHttpServer())
        .get('/api/auth/profile')
        .set('Authorization', `Bearer ${token}`)
        .expect(401);
    });
  });
});
```

### 6.3 Ejemplo: Cargas E2E Tests

Crea `test/e2e/cargas.e2e-spec.ts`:

```typescript
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication, ValidationPipe } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../../src/app.module';
import { getConnection } from 'typeorm';

describe('Cargas E2E Tests', () => {
  let app: INestApplication;
  let empresaToken: string;
  let empresaId: string;
  let conductorToken: string;
  let conductorId: string;
  let cargaId: string;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
    app.setGlobalPrefix('api');
    app.enableCors();
    await app.init();

    // Limpiar DB
    const connection = getConnection();
    await connection.synchronize(true);

    // Crear empresa
    const empresaRes = await request(app.getHttpServer())
      .post('/api/auth/register/empresa')
      .send({
        email: 'empresa.cargas@example.com',
        password: 'Password123!',
        nombreEmpresa: 'Test Logistics',
        NIT: '900111222',
        razonSocial: 'Test Logistics SAS',
        direccion: 'Calle 123',
        celular: '3001112222',
        nombreRepresentanteLegal: 'John Doe',
        cedulaRepresentanteLegal: '10203040',
        tipoSociedad: 'SAS',
      });

    empresaId = empresaRes.body.id;

    const empresaLogin = await request(app.getHttpServer())
      .post('/api/auth/login')
      .send({
        email: 'empresa.cargas@example.com',
        password: 'Password123!',
      });

    empresaToken = empresaLogin.body.access_token;

    // Crear conductor
    const conductorRes = await request(app.getHttpServer())
      .post('/api/auth/register/conductor')
      .send({
        email: 'conductor.cargas@example.com',
        password: 'Password123!',
        nombres: 'Carlos',
        apellidos: 'Conductor',
        documento: '33344455',
        celular: '3003334444',
        lugarResidencia: 'Medellín',
        tipoVehiculo: 'Camión',
        tipoCarroceria: 'Estacas',
        peso: 5,
        volumen: 20,
        dimensiones: '6x2.5x2.5',
      });

    conductorId = conductorRes.body.id;

    const conductorLogin = await request(app.getHttpServer())
      .post('/api/auth/login')
      .send({
        email: 'conductor.cargas@example.com',
        password: 'Password123!',
      });

    conductorToken = conductorLogin.body.access_token;
  });

  afterAll(async () => {
    await app.close();
  });

  describe('POST /api/cargas', () => {
    it('debe permitir a una empresa crear una carga', () => {
      return request(app.getHttpServer())
        .post('/api/cargas')
        .set('Authorization', `Bearer ${empresaToken}`)
        .send({
          tipoCarga: 'general',
          descripcion: 'Carga de prueba E2E',
          ciudadOrigen: 'Bogotá',
          latitudOrigen: 4.7110,
          longitudOrigen: -74.0721,
          ciudadDestino: 'Medellín',
          latitudDestino: 6.2442,
          longitudDestino: -75.5812,
          distanciaKm: 415,
          tipoVehiculo: 'Camión',
          tipoCarroceria: 'Estacas',
          peso: 3.5,
          ancho: 2,
          alto: 2,
          largo: 5,
          valorEstimado: 800000,
        })
        .expect(201)
        .expect((res) => {
          expect(res.body).toHaveProperty('id');
          expect(res.body.estado).toBe('publicada');
          cargaId = res.body.id; // Guardar para otros tests
        });
    });

    it('debe rechazar creación de carga por un conductor', () => {
      return request(app.getHttpServer())
        .post('/api/cargas')
        .set('Authorization', `Bearer ${conductorToken}`)
        .send({
          tipoCarga: 'general',
          descripcion: 'Intento de conductor',
          ciudadOrigen: 'Bogotá',
          ciudadDestino: 'Cali',
          peso: 2,
          valorEstimado: 500000,
        })
        .expect(403);
    });

    it('debe rechazar creación sin autenticación', () => {
      return request(app.getHttpServer())
        .post('/api/cargas')
        .send({
          tipoCarga: 'general',
          descripcion: 'Sin auth',
        })
        .expect(401);
    });
  });

  describe('GET /api/cargas', () => {
    it('debe listar todas las cargas (público)', () => {
      return request(app.getHttpServer())
        .get('/api/cargas')
        .expect(200)
        .expect((res) => {
          expect(Array.isArray(res.body)).toBe(true);
          expect(res.body.length).toBeGreaterThan(0);
        });
    });

    it('debe filtrar cargas por estado', () => {
      return request(app.getHttpServer())
        .get('/api/cargas?estado=publicada')
        .expect(200)
        .expect((res) => {
          expect(Array.isArray(res.body)).toBe(true);
          if (res.body.length > 0) {
            expect(res.body[0].estado).toBe('publicada');
          }
        });
    });
  });

  describe('GET /api/cargas/:id', () => {
    it('debe obtener detalles de una carga específica', () => {
      return request(app.getHttpServer())
        .get(`/api/cargas/${cargaId}`)
        .expect(200)
        .expect((res) => {
          expect(res.body.id).toBe(cargaId);
          expect(res.body).toHaveProperty('descripcion');
          expect(res.body).toHaveProperty('publicadoPor');
        });
    });

    it('debe retornar 404 para carga no existente', () => {
      return request(app.getHttpServer())
        .get('/api/cargas/00000000-0000-0000-0000-000000000000')
        .expect(404);
    });
  });

  describe('PATCH /api/cargas/:id/asignar/:conductorId', () => {
    it('debe permitir a la empresa asignar un conductor', () => {
      return request(app.getHttpServer())
        .patch(`/api/cargas/${cargaId}/asignar/${conductorId}`)
        .set('Authorization', `Bearer ${empresaToken}`)
        .expect(200)
        .expect((res) => {
          expect(res.body.estado).toBe('asignada');
          expect(res.body.conductorAsignado).toHaveProperty('id', conductorId);
        });
    });

    it('debe rechazar asignación por usuario no autorizado', () => {
      return request(app.getHttpServer())
        .patch(`/api/cargas/${cargaId}/asignar/${conductorId}`)
        .set('Authorization', `Bearer ${conductorToken}`)
        .expect(403);
    });
  });

  describe('PATCH /api/cargas/:id/estado', () => {
    it('debe cambiar el estado de la carga a en_transito', () => {
      return request(app.getHttpServer())
        .patch(`/api/cargas/${cargaId}/estado`)
        .set('Authorization', `Bearer ${empresaToken}`)
        .send({ estado: 'en_transito' })
        .expect(200)
        .expect((res) => {
          expect(res.body.estado).toBe('en_transito');
        });
    });

    it('debe cambiar el estado a entregada', () => {
      return request(app.getHttpServer())
        .patch(`/api/cargas/${cargaId}/estado`)
        .set('Authorization', `Bearer ${empresaToken}`)
        .send({ estado: 'entregada' })
        .expect(200)
        .expect((res) => {
          expect(res.body.estado).toBe('entregada');
        });
    });

    it('debe rechazar transición de estado inválida', () => {
      return request(app.getHttpServer())
        .patch(`/api/cargas/${cargaId}/estado`)
        .set('Authorization', `Bearer ${empresaToken}`)
        .send({ estado: 'publicada' }) // No se puede volver a publicada
        .expect(400);
    });
  });

  describe('GET /api/cargas/mis-cargas', () => {
    it('debe retornar solo las cargas de la empresa autenticada', () => {
      return request(app.getHttpServer())
        .get('/api/cargas/mis-cargas')
        .set('Authorization', `Bearer ${empresaToken}`)
        .expect(200)
        .expect((res) => {
          expect(Array.isArray(res.body)).toBe(true);
          res.body.forEach((carga: any) => {
            expect(carga.publicadoPor.id).toBe(empresaId);
          });
        });
    });
  });

  describe('DELETE /api/cargas/:id', () => {
    it('debe eliminar una carga por el publicador', async () => {
      // Crear una carga nueva para eliminar
      const nuevaCarga = await request(app.getHttpServer())
        .post('/api/cargas')
        .set('Authorization', `Bearer ${empresaToken}`)
        .send({
          tipoCarga: 'general',
          descripcion: 'Para eliminar',
          ciudadOrigen: 'Bogotá',
          ciudadDestino: 'Cali',
          peso: 2,
          valorEstimado: 300000,
        });

      // Eliminar
      await request(app.getHttpServer())
        .delete(`/api/cargas/${nuevaCarga.body.id}`)
        .set('Authorization', `Bearer ${empresaToken}`)
        .expect(200);

      // Verificar que no existe
      return request(app.getHttpServer())
        .get(`/api/cargas/${nuevaCarga.body.id}`)
        .expect(404);
    });

    it('debe rechazar eliminación por usuario no autorizado', () => {
      return request(app.getHttpServer())
        .delete(`/api/cargas/${cargaId}`)
        .set('Authorization', `Bearer ${conductorToken}`)
        .expect(403);
    });
  });
});
```

---

## 7. Mocking y Stubs

### 7.1 Mocks Compartidos

Crea `test/mocks/repositories.mock.ts`:

```typescript
import { Repository } from 'typeorm';

export type MockType<T> = {
  [P in keyof T]?: jest.Mock<any>;
};

export const repositoryMockFactory: () => MockType<Repository<any>> = jest.fn(() => ({
  find: jest.fn(),
  findOne: jest.fn(),
  findOneBy: jest.fn(),
  create: jest.fn(),
  save: jest.fn(),
  update: jest.fn(),
  delete: jest.fn(),
  createQueryBuilder: jest.fn(() => ({
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    orWhere: jest.fn().mockReturnThis(),
    leftJoinAndSelect: jest.fn().mockReturnThis(),
    orderBy: jest.fn().mockReturnThis(),
    skip: jest.fn().mockReturnThis(),
    take: jest.fn().mockReturnThis(),
    getMany: jest.fn(),
    getOne: jest.fn(),
    getCount: jest.fn(),
    execute: jest.fn(),
  })),
}));

// Mock específico para UserRepository
export const mockUserRepository = (): MockType<Repository<User>> => ({
  ...repositoryMockFactory(),
  findByEmail: jest.fn(),
  findByRole: jest.fn(),
});
```

### 7.2 Fixtures de Datos

Crea `test/fixtures/users.fixture.ts`:

```typescript
import { Role, User } from '../../src/users/entities/user.entity';
import { Conductor } from '../../src/users/entities/conductor.entity';
import { Empresa } from '../../src/users/entities/empresa.entity';

export const mockBaseUser = (overrides?: Partial<User>): User => ({
  id: 'uuid-123',
  email: 'test@example.com',
  password: '$2b$10$hashedpassword',
  role: Role.CONDUCTOR,
  isActive: true,
  createdAt: new Date('2025-01-01'),
  updatedAt: new Date('2025-01-01'),
  ...overrides,
});

export const mockConductor = (overrides?: Partial<Conductor>): Conductor => ({
  id: 'conductor-uuid',
  user: mockBaseUser({ role: Role.CONDUCTOR }),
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
  totalViajes: 0,
  calificacion: 5.0,
  verificado: false,
  fotoPerfil: null,
  fotoVehiculo: null,
  ...overrides,
});

export const mockEmpresa = (overrides?: Partial<Empresa>): Empresa => ({
  id: 'empresa-uuid',
  user: mockBaseUser({ role: Role.EMPRESA }),
  nombreEmpresa: 'Test Logistics',
  razonSocial: 'Test Logistics SAS',
  NIT: '900123456',
  fechaMatricula: new Date('2020-01-01'),
  direccion: 'Calle 123',
  celular: '3001112222',
  nombreRepresentanteLegal: 'John Doe',
  cedulaRepresentanteLegal: '10203040',
  tipoSociedad: 'SAS',
  verificado: false,
  calificacion: 5.0,
  totalViajes: 0,
  logo: null,
  ...overrides,
});

export const createMockUsers = () => ({
  conductor: mockConductor(),
  empresa: mockEmpresa(),
  conductorVerificado: mockConductor({ verificado: true, calificacion: 4.8, totalViajes: 50 }),
});
```

Crea `test/fixtures/cargas.fixture.ts`:

```typescript
import { Carga, EstadoCarga, TipoCarga } from '../../src/cargas/entities/carga.entity';
import { mockEmpresa, mockConductor } from './users.fixture';

export const mockCarga = (overrides?: Partial<Carga>): Carga => ({
  id: 'carga-uuid',
  tipoCarga: TipoCarga.GENERAL,
  descripcion: 'Carga de prueba',
  ciudadOrigen: 'Bogotá',
  latitudOrigen: 4.7110,
  longitudOrigen: -74.0721,
  ciudadDestino: 'Medellín',
  latitudDestino: 6.2442,
  longitudDestino: -75.5812,
  distanciaKm: 415,
  tipoVehiculo: 'Camión',
  tipoCarroceria: 'Estacas',
  peso: 3.5,
  ancho: 2,
  alto: 2,
  largo: 5,
  valorEstimado: 800000,
  estado: EstadoCarga.PUBLICADA,
  publicadoPor: mockEmpresa().user,
  conductorAsignado: null,
  fechaPublicacion: new Date(),
  createdAt: new Date(),
  updatedAt: new Date(),
  ...overrides,
});

export const mockCargaAsignada = (): Carga =>
  mockCarga({
    estado: EstadoCarga.ASIGNADA,
    conductorAsignado: mockConductor().user,
  });

export const mockCargaEnTransito = (): Carga =>
  mockCarga({
    estado: EstadoCarga.EN_TRANSITO,
    conductorAsignado: mockConductor().user,
  });
```

### 7.3 Helpers de Testing

Crea `test/helpers/test.helpers.ts`:

```typescript
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';

/**
 * Helper para crear y autenticar un usuario de prueba
 */
export async function createAuthenticatedUser(
  app: INestApplication,
  role: 'conductor' | 'empresa' | 'usuario',
  userData: any
): Promise<{ user: any; token: string }> {
  // Registrar usuario
  const registerResponse = await request(app.getHttpServer())
    .post(`/api/auth/register/${role}`)
    .send(userData);

  // Login
  const loginResponse = await request(app.getHttpServer())
    .post('/api/auth/login')
    .send({
      email: userData.email,
      password: userData.password,
    });

  return {
    user: registerResponse.body,
    token: loginResponse.body.access_token,
  };
}

/**
 * Helper para crear headers de autorización
 */
export function authHeader(token: string) {
  return { Authorization: `Bearer ${token}` };
}

/**
 * Helper para esperar un tiempo específico
 */
export const sleep = (ms: number) => new Promise(resolve => setTimeout(resolve, ms));

/**
 * Helper para limpiar base de datos
 */
export async function cleanDatabase(app: INestApplication) {
  // Implementar lógica de limpieza según necesidad
}
```

---

## 8. Coverage y Reportes

### 8.1 Configuración de Coverage

Ya está configurado en `jest.config.js`:

```javascript
{
  collectCoverageFrom: [
    '**/*.(t|j)s',
    '!**/*.module.ts',
    '!**/*.dto.ts',
    '!**/*.entity.ts',
    '!**/*.schema.ts',
    '!**/node_modules/**',
    '!**/dist/**',
    '!main.ts',
  ],
  coverageDirectory: '../coverage',
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 75,
      lines: 80,
      statements: 80,
    },
  },
}
```

### 8.2 Comandos de Coverage

```bash
# Generar reporte de cobertura
npm run test:cov

# Ver reporte HTML
open coverage/lcov-report/index.html

# Generar reporte con formato específico
npm run test:cov -- --coverageReporters=text --coverageReporters=html
```

### 8.3 Integración con CI/CD

Ejemplo de `.github/workflows/test.yml`:

```yaml
name: Tests

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    runs-on: ubuntu-latest

    services:
      mysql:
        image: mysql:8.0
        env:
          MYSQL_ROOT_PASSWORD: test_password
          MYSQL_DATABASE: move_x_test
        ports:
          - 3306:3306
        options: >-
          --health-cmd="mysqladmin ping"
          --health-interval=10s
          --health-timeout=5s
          --health-retries=3

      mongodb:
        image: mongo:6.0
        ports:
          - 27017:27017

    steps:
      - uses: actions/checkout@v3

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Run unit tests
        run: npm run test:cov
        env:
          DB_HOST: localhost
          DB_PORT: 3306
          DB_USERNAME: root
          DB_PASSWORD: test_password
          DB_DATABASE: move_x_test
          MONGODB_URI: mongodb://localhost:27017/move_x_test
          JWT_SECRET: test_secret

      - name: Run E2E tests
        run: npm run test:e2e
        env:
          DB_HOST: localhost
          DB_PORT: 3306
          DB_USERNAME: root
          DB_PASSWORD: test_password
          DB_DATABASE: move_x_test
          MONGODB_URI: mongodb://localhost:27017/move_x_test
          JWT_SECRET: test_secret

      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage/lcov.info
          flags: unittests
          name: codecov-umbrella
```

---

## 9. Mejores Prácticas

### 9.1 Principios FIRST

- **Fast**: Tests deben ejecutarse rápido
- **Independent**: Tests no deben depender unos de otros
- **Repeatable**: Mismo resultado en cualquier entorno
- **Self-Validating**: Pass o fail automático
- **Timely**: Escribir tests junto con el código

### 9.2 Patrón AAA

```typescript
it('descripción del test', () => {
  // Arrange (preparar)
  const input = setupTestData();

  // Act (actuar)
  const result = functionUnderTest(input);

  // Assert (verificar)
  expect(result).toBe(expectedOutput);
});
```

### 9.3 Nombres Descriptivos

✅ **Buenos nombres:**
```typescript
it('debe retornar 404 cuando la carga no existe')
it('debe permitir asignación solo al propietario de la carga')
it('debe incrementar totalViajes después de completar un viaje')
```

❌ **Malos nombres:**
```typescript
it('test 1')
it('should work')
it('carga test')
```

### 9.4 Un Assert por Test (cuando sea posible)

```typescript
// Preferir esto:
describe('validateUser', () => {
  it('debe retornar usuario cuando credenciales son válidas', async () => {
    const result = await service.validateUser('email', 'password');
    expect(result).toBeDefined();
  });

  it('debe excluir password del resultado', async () => {
    const result = await service.validateUser('email', 'password');
    expect(result).not.toHaveProperty('password');
  });
});

// En lugar de:
it('debe validar usuario correctamente', async () => {
  const result = await service.validateUser('email', 'password');
  expect(result).toBeDefined();
  expect(result).not.toHaveProperty('password');
  expect(result.email).toBe('email');
  // ... muchos asserts más
});
```

### 9.5 Tests Independientes

```typescript
// ❌ Malo: Tests dependen de orden
describe('CargasService', () => {
  let cargaId: string;

  it('debe crear carga', async () => {
    const carga = await service.create(dto);
    cargaId = carga.id; // Dependencia entre tests
  });

  it('debe actualizar carga', async () => {
    await service.update(cargaId, updateDto); // Depende del test anterior
  });
});

// ✅ Bueno: Tests independientes
describe('CargasService', () => {
  it('debe crear carga', async () => {
    const carga = await service.create(dto);
    expect(carga).toBeDefined();
  });

  it('debe actualizar carga', async () => {
    // Crear carga específica para este test
    const carga = await service.create(dto);
    const updated = await service.update(carga.id, updateDto);
    expect(updated).toBeDefined();
  });
});
```

### 9.6 Mock solo lo Necesario

```typescript
// ❌ Malo: Mock innecesario
it('debe sumar dos números', () => {
  const mockMath = { add: jest.fn((a, b) => a + b) };
  expect(mockMath.add(2, 3)).toBe(5);
});

// ✅ Bueno: Test directo sin mock
it('debe sumar dos números', () => {
  expect(add(2, 3)).toBe(5);
});

// ✅ Bueno: Mock de dependencias externas
it('debe enviar email al crear usuario', async () => {
  const mockEmailService = { send: jest.fn() };
  await service.createUser(dto, mockEmailService);
  expect(mockEmailService.send).toHaveBeenCalled();
});
```

### 9.7 Cleanup Después de Tests

```typescript
describe('Service', () => {
  afterEach(() => {
    jest.clearAllMocks(); // Limpiar todos los mocks
  });

  afterAll(async () => {
    await closeDbConnection(); // Cerrar conexiones
  });
});
```

---

## 10. Comandos Útiles

### 10.1 Comandos Básicos

```bash
# Ejecutar todos los tests
npm run test

# Modo watch (re-ejecuta al cambiar archivos)
npm run test:watch

# Tests con cobertura
npm run test:cov

# Tests E2E
npm run test:e2e

# Tests en modo debug
npm run test:debug

# Ejecutar test específico
npm run test -- auth.service.spec.ts

# Ejecutar tests que coincidan con patrón
npm run test -- --testNamePattern="debe validar"

# Ver solo tests fallidos
npm run test -- --onlyFailures
```

### 10.2 Comandos Avanzados

```bash
# Tests con verbose output
npm run test -- --verbose

# Tests con coverage mínimo
npm run test:cov -- --coverageThreshold='{"global":{"lines":80}}'

# Ejecutar en paralelo (más rápido)
npm run test -- --maxWorkers=4

# Tests sin caché
npm run test -- --no-cache

# Actualizar snapshots
npm run test -- -u

# Tests con reporte JSON
npm run test -- --json --outputFile=test-results.json
```

### 10.3 Scripts Personalizados

Añade a `package.json`:

```json
{
  "scripts": {
    "test": "jest",
    "test:watch": "jest --watch",
    "test:cov": "jest --coverage",
    "test:debug": "node --inspect-brk -r tsconfig-paths/register -r ts-node/register node_modules/.bin/jest --runInBand",
    "test:e2e": "jest --config ./test/jest-e2e.json",
    "test:unit": "jest --testPathIgnorePatterns='.e2e-spec.ts'",
    "test:integration": "jest --testRegex='.integration.spec.ts$'",
    "test:ci": "jest --ci --coverage --maxWorkers=2",
    "test:changed": "jest --onlyChanged",
    "test:related": "jest --findRelatedTests",
    "test:clear": "jest --clearCache"
  }
}
```

---

## Checklist de Implementación

### Fase 1: Setup Básico
- [ ] Crear `jest.config.js` mejorado
- [ ] Crear `test/setup.ts`
- [ ] Crear `.env.test`
- [ ] Configurar scripts de prueba en `package.json`

### Fase 2: Mocks y Fixtures
- [ ] Crear `test/mocks/repositories.mock.ts`
- [ ] Crear `test/fixtures/users.fixture.ts`
- [ ] Crear `test/fixtures/cargas.fixture.ts`
- [ ] Crear `test/fixtures/viajes.fixture.ts`
- [ ] Crear `test/helpers/test.helpers.ts`

### Fase 3: Tests Unitarios
- [ ] AuthService tests completos
- [ ] UsersService tests completos
- [ ] CargasService tests completos
- [ ] ViajesService tests completos
- [ ] DisponibilidadService tests completos
- [ ] ChatService tests completos
- [ ] Controllers tests

### Fase 4: Tests de Integración
- [ ] Auth module integration tests
- [ ] Users module integration tests
- [ ] Cargas module integration tests
- [ ] Viajes module integration tests

### Fase 5: Tests E2E
- [ ] Auth E2E tests
- [ ] Cargas E2E tests
- [ ] Viajes E2E tests
- [ ] Chat E2E tests

### Fase 6: CI/CD
- [ ] Configurar GitHub Actions
- [ ] Integrar Codecov o similar
- [ ] Configurar pre-commit hooks con tests
- [ ] Documentar proceso de testing

---

## Recursos Adicionales

### Documentación
- [Jest Documentation](https://jestjs.io/docs/getting-started)
- [NestJS Testing](https://docs.nestjs.com/fundamentals/testing)
- [Testing Best Practices](https://github.com/goldbergyoni/javascript-testing-best-practices)

### Herramientas
- [Jest Runner VSCode Extension](https://marketplace.visualstudio.com/items?itemName=firsttris.vscode-jest-runner)
- [Coverage Gutters](https://marketplace.visualstudio.com/items?itemName=ryanluker.vscode-coverage-gutters)
- [Wallaby.js](https://wallabyjs.com/) (premium)

---

**Última actualización:** Octubre 2025
**Versión:** 1.0.0
**Mantenedor:** Move X Development Team
