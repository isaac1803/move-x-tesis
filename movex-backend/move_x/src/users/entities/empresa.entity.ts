import { Entity, PrimaryGeneratedColumn, Column, OneToOne, JoinColumn, CreateDateColumn, UpdateDateColumn } from 'typeorm';
import { User } from './user.entity';

@Entity('empresas')
export class Empresa {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @OneToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn()
  user: User;

  @Column()
  nombreEmpresa: string;

  @Column()
  razonSocial: string;

  @Column({ unique: true })
  nit: string;

  @Column({ type: 'date' })
  fechaMatricula: Date;

  @Column()
  direccion: string;

  @Column()
  celular: string;

  @Column()
  tipoSociedad: string;

  @Column()
  nombreRepresentanteLegal: string;

  @Column()
  cedulaRepresentanteLegal: string;

  // ✅ NUEVOS CAMPOS
  @Column({ default: false })
  verificado: boolean;

  @Column({ type: 'decimal', precision: 3, scale: 2, default: 0 })
  calificacion: number;

  @Column({ type: 'int', default: 0 })
  totalViajes: number;

  @Column({ nullable: true })
  logo: string;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}