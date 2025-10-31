import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { User } from '../../users/entities/user.entity';

export enum EstadoCarga {
  PUBLICADA = 'publicada',
  EN_PROCESO = 'en_proceso',
  ASIGNADA = 'asignada',
  EN_TRANSITO = 'en_transito',
  ENTREGADA = 'entregada',
  CANCELADA = 'cancelada',
}

export enum TipoCarga {
  GENERAL = 'general',
  A_GRANEL = 'a_granel',
  ALIMENTOS = 'alimentos',
  CONSTRUCCION = 'construccion',
  ELECTRONICA = 'electronica',
  FARMACEUTICA = 'farmaceutica',
  FRAGIL = 'fragil',
  MAQUINARIA = 'maquinaria',
  TEXTILES = 'textiles',
  QUIMICOS = 'quimicos',
  PELIGROSA = 'peligrosa',
  PERECEDEROS = 'perecederos',
  REFRIGERADA = 'refrigerada',
  LICHIGO = 'lichigo',
  OTRO = 'otro',
}

@Entity('cargas')
export class Carga {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  // Relación con el usuario que publica (Empresa)
  @ManyToOne(() => User)
  @JoinColumn()
  publicadoPor: User;

  // Relación con el conductor asignado (opcional)
  @ManyToOne(() => User, { nullable: true })
  @JoinColumn()
  conductorAsignado: User;

  // Ubicaciones
  @Column()
  ciudadOrigen: string;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  latitudOrigen: number;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  longitudOrigen: number;

  @Column()
  ciudadDestino: string;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  latitudDestino: number;

  @Column({ type: 'decimal', precision: 10, scale: 7, nullable: true })
  longitudDestino: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  distanciaKm: number;

  // Detalles del vehículo requerido
  @Column()
  tipoVehiculo: string;

  @Column()
  tipoCarroceria: string;

  @Column({
    type: 'enum',
    enum: TipoCarga,
    default: TipoCarga.GENERAL,
  })
  tipoCarga: TipoCarga;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  peso: number; // En kg

  // Dimensiones
  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  ancho: number; // En metros

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  alto: number; // En metros

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  largo: number; // En metros

  // Fecha y valor
  @Column({ type: 'date' })
  fechaViaje: Date;

  @Column({ type: 'decimal', precision: 15, scale: 2 })
  valorEstimado: number; // En COP

  // Observaciones
  @Column({ type: 'text', nullable: true })
  observaciones: string;

  // Estado
  @Column({
    type: 'enum',
    enum: EstadoCarga,
    default: EstadoCarga.PUBLICADA,
  })
  estado: EstadoCarga;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}