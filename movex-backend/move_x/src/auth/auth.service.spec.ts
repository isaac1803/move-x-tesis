import { Test, TestingModule } from '@nestjs/testing';
import { JwtService } from '@nestjs/jwt';
import { UnauthorizedException } from '@nestjs/common';
import * as bcrypt from 'bcrypt';
import { AuthService } from './auth.service';
import { UsersService } from '../users/users.service';
import { TokenBlacklistService } from './services/token-blacklist.service';
import { UserRole } from '../users/entities/user.entity';
import { mockBaseUser, mockConductor } from '../../test/fixtures/users.fixture';

jest.mock('bcrypt');

describe('AuthService', () => {
  let service: AuthService;
  let usersService: jest.Mocked<UsersService>;
  let jwtService: jest.Mocked<JwtService>;
  let tokenBlacklistService: jest.Mocked<TokenBlacklistService>;

  const mockUser = mockBaseUser();

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: UsersService,
          useValue: {
            findByEmail: jest.fn(),
            findById: jest.fn(),
            createConductor: jest.fn(),
            createEmpresa: jest.fn(),
            createUsuario: jest.fn(),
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
            revokeToken: jest.fn(),
            revokeAllUserTokens: jest.fn(),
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

    jest.clearAllMocks();
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('validateUser', () => {
    it('should validate user with correct credentials', async () => {
      usersService.findByEmail.mockResolvedValue(mockUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(true);

      const result = await service.validateUser('test@example.com', 'password123');

      expect(result).toBeDefined();
      expect(result).not.toHaveProperty('password');
      expect(usersService.findByEmail).toHaveBeenCalledWith('test@example.com');
    });

    it('should throw UnauthorizedException if user does not exist', async () => {
      usersService.findByEmail.mockResolvedValue(null);

      await expect(
        service.validateUser('noexiste@example.com', 'password')
      ).rejects.toThrow(UnauthorizedException);
    });

    it('should throw UnauthorizedException if password is incorrect', async () => {
      usersService.findByEmail.mockResolvedValue(mockUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(false);

      await expect(
        service.validateUser('test@example.com', 'wrongpassword')
      ).rejects.toThrow(UnauthorizedException);
    });

    it('should throw UnauthorizedException if user is inactive', async () => {
      const inactiveUser = mockBaseUser({ isActive: false });
      usersService.findByEmail.mockResolvedValue(inactiveUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(true);

      await expect(
        service.validateUser('test@example.com', 'password123')
      ).rejects.toThrow(UnauthorizedException);
    });
  });

  describe('login', () => {
    it('should generate a valid JWT token and return user info', async () => {
      const loginDto = { email: 'test@example.com', password: 'password123' };
      const mockToken = 'jwt.token.here';

      usersService.findByEmail.mockResolvedValue(mockUser);
      (bcrypt.compare as jest.Mock).mockResolvedValue(true);
      jwtService.sign.mockReturnValue(mockToken);

      const result = await service.login(loginDto);

      expect(result).toEqual({
        access_token: mockToken,
        user: {
          id: mockUser.id,
          email: mockUser.email,
          role: mockUser.role,
        },
      });
    });
  });

  describe('register', () => {
    const registerConductorDto = {
      email: 'nuevo@example.com',
      password: 'Password123!',
      confirmarPassword: 'Password123!',
      nombres: 'Test',
      apellidos: 'User',
      numeroDocumento: '12345678',
      celular: '3001234567',
      lugarResidencia: 'Bogotá',
      tipoVehiculo: 'Camión',
      tipoCarroceria: 'Estacas',
      peso: 5,
      volumen: 20,
      dimensiones: '6x2.5x2.5',
    };

    it('should register a new conductor', async () => {
      const newUser = mockBaseUser({ email: 'nuevo@example.com' });
      usersService.createConductor.mockResolvedValue(newUser);

      const result = await service.registerConductor(registerConductorDto);

      expect(result).toBeDefined();
      expect(usersService.createConductor).toHaveBeenCalled();
    });

    it('should throw error if passwords do not match', async () => {
      const invalidDto = {
        ...registerConductorDto,
        confirmarPassword: 'DifferentPassword!',
      };

      await expect(service.registerConductor(invalidDto)).rejects.toThrow('Las contraseñas no coinciden');
    });
  });

  describe('logout', () => {
    it('should revoke token successfully', async () => {
      const token = 'jwt.token.to.revoke';
      const userId = 'user-123';
      tokenBlacklistService.revokeToken.mockResolvedValue(undefined);

      const result = await service.logout(token, userId);

      expect(result).toEqual({ message: 'Sesión cerrada exitosamente' });
      expect(tokenBlacklistService.revokeToken).toHaveBeenCalledWith(token, userId);
    });
  });

  describe('logoutAll', () => {
    it('should revoke all user tokens', async () => {
      const userId = 'user-123';
      tokenBlacklistService.revokeAllUserTokens.mockResolvedValue(undefined);

      const result = await service.logoutAll(userId);

      expect(result).toEqual({ message: 'Todas las sesiones cerradas exitosamente' });
      expect(tokenBlacklistService.revokeAllUserTokens).toHaveBeenCalledWith(userId);
    });
  });
});
