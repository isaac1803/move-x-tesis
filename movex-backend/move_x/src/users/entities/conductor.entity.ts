import { Entity, PrimaryGeneratedColumn, Column, OneToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { User } from './user.entity';

@Entity('conductores')
export class Conductor {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @OneToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn()
  user: User;

  @Column()
  nombres: string;

  @Column()
  apellidos: string;

  @Column({ type: 'date' })
  fechaNacimiento: Date;

  @Column()
  numeroDocumento: string;

  @Column()
  lugarResidencia: string;

  @Column()
  celular: string;

  // Información del vehículo
  @Column({ nullable: true })
  tipoVehiculo: string;

  @Column({ nullable: true })
  tipoCarroceria: string;

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  peso: number; // En toneladas

  @Column({ type: 'decimal', precision: 10, scale: 2, nullable: true })
  volumen: number; // En m³

  @Column({ nullable: true })
  dimensiones: string; // Formato: "6.1m x 2.44m x 2.59m"

  // Estadísticas del conductor
  @Column({ type: 'int', default: 0 })
  totalViajes: number;

  @Column({ type: 'decimal', precision: 3, scale: 2, default: 0 })
  calificacion: number;

  @Column({ default: false })
  verificado: boolean;

  // Foto de perfil (URL o path)
  @Column({ nullable: true })
  fotoPerfil: string;

  // Foto de portada del vehículo (URL o path)
  @Column({ nullable: true })
  fotoVehiculo: string;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}