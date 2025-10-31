import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { CargasService } from './cargas.service';
import { Carga } from './entities/carga.entity';
import { UsersService } from '../users/users.service';
import { ViajesService } from '../viajes/viajes.service';
import { repositoryMockFactory } from '../../test/mocks/repositories.mock';

describe('CargasService', () => {
  let service: CargasService;
  let repository: any;
  let usersService: jest.Mocked<UsersService>;
  let viajesService: jest.Mocked<ViajesService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        CargasService,
        {
          provide: getRepositoryToken(Carga),
          useFactory: repositoryMockFactory,
        },
        {
          provide: UsersService,
          useValue: {
            findById: jest.fn(),
            getConductorProfile: jest.fn(),
          },
        },
        {
          provide: ViajesService,
          useValue: {
            create: jest.fn(),
            findAll: jest.fn(),
          },
        },
      ],
    }).compile();

    service = module.get<CargasService>(CargasService);
    repository = module.get(getRepositoryToken(Carga));
    usersService = module.get(UsersService);
    viajesService = module.get(ViajesService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
