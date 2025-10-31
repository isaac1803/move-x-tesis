import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { DisponibilidadService } from './disponibilidad.service';
import { Disponibilidad } from './entities/disponibilidad.entity';
import { UsersService } from '../users/users.service';
import { repositoryMockFactory } from '../../test/mocks/repositories.mock';

describe('DisponibilidadService', () => {
  let service: DisponibilidadService;
  let repository: any;
  let usersService: jest.Mocked<UsersService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        DisponibilidadService,
        {
          provide: getRepositoryToken(Disponibilidad),
          useFactory: repositoryMockFactory,
        },
        {
          provide: UsersService,
          useValue: {
            findById: jest.fn(),
            getConductorProfile: jest.fn(),
          },
        },
      ],
    }).compile();

    service = module.get<DisponibilidadService>(DisponibilidadService);
    repository = module.get(getRepositoryToken(Disponibilidad));
    usersService = module.get(UsersService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
