import { Test, TestingModule } from '@nestjs/testing';
import { DisponibilidadController } from './disponibilidad.controller';
import { DisponibilidadService } from './disponibilidad.service';

describe('DisponibilidadController', () => {
  let controller: DisponibilidadController;
  let service: jest.Mocked<DisponibilidadService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [DisponibilidadController],
      providers: [
        {
          provide: DisponibilidadService,
          useValue: {
            create: jest.fn(),
            findAll: jest.fn(),
            findOne: jest.fn(),
            update: jest.fn(),
            remove: jest.fn(),
            cambiarEstado: jest.fn(),
            desactivar: jest.fn(),
            getMisDisponibilidades: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<DisponibilidadController>(DisponibilidadController);
    service = module.get(DisponibilidadService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
