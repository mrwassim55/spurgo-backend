import {
  Entity,
  Column,
  PrimaryGeneratedColumn,
  CreateDateColumn,
  Index,
} from 'typeorm';

@Entity('workshop_messages')
export class WorkshopMessage {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ type: 'varchar' })
  workshopId: string;

  @Column({ type: 'varchar' })
  senderName: string;

  @Column({ type: 'varchar', nullable: true })
  senderPhone: string | null;

  @Column({ type: 'text' })
  message: string;

  @Column({ type: 'text', nullable: true })
  reply: string | null;

  @Column({ type: 'text', nullable: true })
  repliedAt: string | null;

  @Column({ default: false })
  isRead: boolean;

  @CreateDateColumn()
  createdAt: Date;
}
