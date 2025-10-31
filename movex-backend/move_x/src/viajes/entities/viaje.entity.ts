import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { Carga } from '../../cargas/entities/carga.entity';
import { User } from '../../users/entities/user.entity';

export enum EstadoViaje {
  DISPONIBLE = 'disponible',
  SOLICITADO = 'solicitado',
  ASIGNADO = 'asignado',
  EN_PROGRESO = 'en_progreso',
  COMPLETADO = 'completado',
  CANCELADO = 'cancelado',
}

@Entity('viajes')
export class Viaje {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => Carga)
  @JoinColumn()
  carga: Carga;

  @ManyToOne(() => User)
  @JoinColumn()
  empresa: User;

  @Column()
  nombreEmpresa: string;

  @Column({ type: 'decimal', precision: 3, scale: 2, default: 0 })
  calificacionEmpresa: number;

  @Column({ type: 'int', default: 0 })
  totalViajesEmpresa: number;

  @ManyToOne(() => User, { nullable: true })
  @JoinColumn()
  conductor: User;

  @Column()
  origen: string;

  @Column()
  destino: string;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  peso: number;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  volumen: number;

  @Column()
  tipoVehiculo: string;

  @Column()
  tipoCarroceria: string;

  @Column()
  tipoMercancia: string;

  @Column({ type: 'decimal', precision: 15, scale: 2 })
  valorCarga: number;

  @Column({ type: 'datetime' })
  fechaSalida: Date;

  @Column({ type: 'time', nullable: true })
  horaSalida: string;

  @Column({ type: 'decimal', precision: 5, scale: 2, nullable: true })
  duracionEstimada: number;

  @Column({ nullable: true })
  telefonoContacto: string;

  @Column({ type: 'text', nullable: true })
  observaciones: string;

  // ✅ Campo para motivo de cancelación
  @Column({ type: 'text', nullable: true })
  motivoCancelacion: string;

  @Column({
    type: 'enum',
    enum: EstadoViaje,
    default: EstadoViaje.DISPONIBLE,
  })
  estado: EstadoViaje;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}