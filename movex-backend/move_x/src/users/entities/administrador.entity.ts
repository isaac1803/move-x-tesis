import { Entity, PrimaryGeneratedColumn, Column, OneToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { User } from './user.entity';

@Entity('administradores')
export class Administrador {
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

  // Campos específicos de administrador
  @Column({ default: true })
  verificado: boolean; // Los administradores están verificados por defecto

  @Column({ nullable: true })
  cargo: string; // Ejemplo: "Administrador General", "Supervisor"

  @Column({ nullable: true })
  departamento: string; // Ejemplo: "Operaciones", "TI", "Finanzas"

  @Column({ nullable: true })
  fotoPerfil: string;

  @Column({ default: true })
  activo: boolean; // Estado activo/inactivo del administrador

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
