import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { ViajesService } from './viajes.service';
import { Viaje } from './entities/viaje.entity';
import { Carga } from '../cargas/entities/carga.entity';
import { UsersService } from '../users/users.service';
import { repositoryMockFactory } from '../../test/mocks/repositories.mock';

describe('ViajesService', () => {
  let service: ViajesService;
  let viajeRepository: any;
  let cargaRepository: any;
  let usersService: jest.Mocked<UsersService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ViajesService,
        {
          provide: getRepositoryToken(Viaje),
          useFactory: repositoryMockFactory,
        },
        {
          provide: getRepositoryToken(Carga),
          useFactory: repositoryMockFactory,
        },
        {
          provide: UsersService,
          useValue: {
            findById: jest.fn(),
            getConductorProfile: jest.fn(),
            getEmpresaProfile: jest.fn(),
          },
        },
      ],
    }).compile();

    service = module.get<ViajesService>(ViajesService);
    viajeRepository = module.get(getRepositoryToken(Viaje));
    cargaRepository = module.get(getRepositoryToken(Carga));
    usersService = module.get(UsersService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
