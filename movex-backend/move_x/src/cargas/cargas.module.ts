import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { CargasService } from './cargas.service';
import { CargasController } from './cargas.controller';
import { Carga } from './entities/carga.entity';
import { UsersModule } from '../users/users.module';
import { ViajesModule } from '../viajes/viajes.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([Carga]),
    UsersModule,
    ViajesModule,
  ],
  controllers: [CargasController],
  providers: [CargasService],
  exports: [CargasService],
})
export class CargasModule {}