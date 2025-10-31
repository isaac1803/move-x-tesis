import { Test, TestingModule } from '@nestjs/testing';
import { CargasController } from './cargas.controller';
import { CargasService } from './cargas.service';

describe('CargasController', () => {
  let controller: CargasController;
  let service: jest.Mocked<CargasService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [CargasController],
      providers: [
        {
          provide: CargasService,
          useValue: {
            create: jest.fn(),
            findAll: jest.fn(),
            findOne: jest.fn(),
            update: jest.fn(),
            remove: jest.fn(),
            asignarConductor: jest.fn(),
            cambiarEstado: jest.fn(),
          },
        },
      ],
    }).compile();

    controller = module.get<CargasController>(CargasController);
    service = module.get(CargasService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
