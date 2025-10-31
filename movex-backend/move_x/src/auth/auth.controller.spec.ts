import { Test, TestingModule } from '@nestjs/testing';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { mockBaseUser, mockConductor } from '../../test/fixtures/users.fixture';

describe('AuthController', () => {
  let controller: AuthController;
  let authService: jest.Mocked<AuthService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AuthController],
      providers: [
        {
          provide: AuthService,
          useValue: {
            login: jest.fn(),
            registerConductor: jest.fn(),
            registerEmpresa: jest.fn(),
            registerUsuario: jest.fn(),
            logout: jest.fn(),
            logoutAll: jest.fn(),
            validateToken: jest.fn(),
            getBlacklistStats: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<AuthController>(AuthController);
    authService = module.get(AuthService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('login', () => {
    it('should return access token', async () => {
      const loginDto = { email: 'test@example.com', password: 'password123' };
      const expectedResult = { access_token: 'jwt.token.here' };

      authService.login.mockResolvedValue(expectedResult);

      const result = await controller.login(loginDto);

      expect(result).toEqual(expectedResult);
      expect(authService.login).toHaveBeenCalledWith(loginDto);
    });
  });

  describe('registerConductor', () => {
    it('should register a new conductor', async () => {
      const registerDto = {
        email: 'conductor@example.com',
        password: 'password123',
        nombres: 'Test',
        apellidos: 'Conductor',
        documento: '12345678',
        celular: '3001234567',
        lugarResidencia: 'Bogotá',
        tipoVehiculo: 'Camión',
        tipoCarroceria: 'Estacas',
        peso: 5,
        volumen: 20,
        dimensiones: '6x2.5x2.5',
      };

      const mockResult = mockConductor();
      authService.registerConductor.mockResolvedValue(mockResult);

      const result = await controller.registerConductor(registerDto);

      expect(result).toEqual(mockResult);
      expect(authService.registerConductor).toHaveBeenCalledWith(registerDto);
    });
  });

  describe('logout', () => {
    it('should logout user', async () => {
      const authHeader = 'Bearer jwt.token.here';
      const mockUser = { userId: 'user-123' };
      authService.logout.mockResolvedValue({ message: 'Logout exitoso' } as any);

      const result = await controller.logout(authHeader, mockUser);

      expect(authService.logout).toHaveBeenCalledWith('jwt.token.here', 'user-123');
    });
  });
});
