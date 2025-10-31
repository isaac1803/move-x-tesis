import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { User } from '../../users/entities/user.entity';
import { Conductor } from '../../users/entities/conductor.entity';

export enum EstadoDisponibilidad {
  DISPONIBLE = 'disponible',
  OCUPADO = 'ocupado',
  EN_RUTA = 'en_ruta',
  INACTIVO = 'inactivo',
}

@Entity('disponibilidades')
export class Disponibilidad {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  // Relación con el conductor
  @ManyToOne(() => User)
  @JoinColumn()
  conductor: User;

  // Ubicaciones
  @Column()
  puntoInicio: string;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  latitudInicio: number;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  longitudInicio: number;

  @Column()
  puntoFinal: string;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  latitudFinal: number;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  longitudFinal: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  distanciaKm: number;

  // Horarios
  @Column({ type: 'time', nullable: true })
  horarioDesde: string;

  @Column({ type: 'time', nullable: true })
  horarioHasta: string;

  // Días de disponibilidad
  @Column({ default: false })
  lunes: boolean;

  @Column({ default: false })
  martes: boolean;

  @Column({ default: false })
  miercoles: boolean;

  @Column({ default: false })
  jueves: boolean;

  @Column({ default: false })
  viernes: boolean;

  @Column({ default: false })
  sabado: boolean;

  @Column({ default: false })
  domingo: boolean;

  @Column({ default: false })
  todos: boolean;

  // Valor estimado del flete
  @Column({ type: 'decimal', precision: 15, scale: 2 })
  valorEstimadoFlete: number;

  // Características del vehículo (heredadas del conductor)
  @Column()
  tipoVehiculo: string;

  @Column({ nullable: true })
  caracteristicasVehiculo: string;

  // Observaciones
  @Column({ type: 'text', nullable: true })
  observaciones: string;

  // Estado
  @Column({
    type: 'enum',
    enum: EstadoDisponibilidad,
    default: EstadoDisponibilidad.DISPONIBLE,
  })
  estado: EstadoDisponibilidad;

  @Column({ default: true })
  activo: boolean;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}