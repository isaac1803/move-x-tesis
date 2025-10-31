import { Entity, PrimaryGeneratedColumn, Column, OneToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { User } from './user.entity';

@Entity('usuarios')
export class Usuario {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @OneToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn()
  user: User;

  @Column()
  nombres: string;

  @Column()
  apellidos: string;

  @Column({ unique: true })
  numeroDocumento: string;

  @Column({ type: 'date' })
  fechaNacimiento: Date;

  @Column()
  direccion: string;

  @Column()
  celular: string;

  // Campos adicionales similares a Empresa
  @Column({ default: false })
  verificado: boolean;

  @Column({ type: 'decimal', precision: 3, scale: 2, default: 0 })
  calificacion: number;

  @Column({ type: 'int', default: 0 })
  totalViajes: number;

  @Column({ nullable: true })
  fotoPerfil: string;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
