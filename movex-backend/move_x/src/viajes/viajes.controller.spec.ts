import { Test, TestingModule } from '@nestjs/testing';
import { ViajesController } from './viajes.controller';
import { ViajesService } from './viajes.service';

describe('ViajesController', () => {
  let controller: ViajesController;
  let service: jest.Mocked<ViajesService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [ViajesController],
      providers: [
        {
          provide: ViajesService,
          useValue: {
            buscarViajes: jest.fn(),
            findOne: jest.fn(),
            solicitar: jest.fn(),
            confirmar: jest.fn(),
            asignar: jest.fn(),
            iniciar: jest.fn(),
            completar: jest.fn(),
            cancelar: jest.fn(),
            getMisViajes: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<ViajesController>(ViajesController);
    service = module.get(ViajesService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
