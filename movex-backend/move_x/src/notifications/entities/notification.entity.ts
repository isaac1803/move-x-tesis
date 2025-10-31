import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, ManyToOne, JoinColumn } from 'typeorm';
import { User } from '../../users/entities/user.entity';

export enum NotificationType {
  NEW_MESSAGE = 'new_message',
  TRIP_UPDATE = 'trip_update',
  TRIP_REQUEST = 'trip_request',
  TRIP_CONFIRMATION = 'trip_confirmation',
  TRIP_CANCELLATION = 'trip_cancellation',
  RATING_REQUEST = 'rating_request',
  GENERAL = 'general',
}

@Entity('notifications')
export class Notification {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn()
  user: User;

  @Column()
  title: string;

  @Column('text')
  body: string;

  @Column({
    type: 'enum',
    enum: NotificationType,
    default: NotificationType.GENERAL,
  })
  type: NotificationType;

  @Column({ type: 'json', nullable: true })
  data: any; // Datos adicionales en formato JSON

  @Column({ default: false })
  read: boolean;

  @Column({ default: false })
  sent: boolean; // Indica si la notificación push fue enviada

  @Column({ nullable: true })
  sentAt: Date;

  @Column({ nullable: true })
  readAt: Date;

  @CreateDateColumn()
  createdAt: Date;
}
