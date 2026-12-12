import {
  Entity,
  Column,
  PrimaryGeneratedColumn,
  CreateDateColumn,
  ManyToOne,
} from 'typeorm';
import { User } from '../../users/entities/user.entity';

export enum NotificationStatus {
  PENDING = 'pending',
  ACCEPTED = 'accepted',
  DECLINED = 'declined',
}

// Every event that reaches a user. The app picks the card and the screen a tap opens from this.
export enum NotificationType {
  // Customer ↔ store match (has accept / decline)
  MATCH_REQUEST = 'match_request',
  MATCH_ACCEPTED = 'match_accepted',
  MATCH_DECLINED = 'match_declined',
  // Request lifecycle
  REQUEST_SENT = 'request_sent', // customer: request sent to N stores
  NEW_REQUEST = 'new_request', // store: a request matching it
  AGENT_NEW_REQUEST = 'agent_new_request', // agent: a request to follow
  REQUEST_NUDGE = 'request_nudge', // store: another store already answered
  REQUEST_UPDATE = 'request_update', // customer: agent progress note
  REQUEST_CANCELLED = 'request_cancelled', // customer + stores
  REQUEST_CLOSED = 'request_closed', // other stores: the customer bought elsewhere
  ALL_STORES_DECLINED = 'all_stores_declined', // agent: no store can serve it
  // Offers, sale, rating
  NEW_OFFER = 'new_offer', // customer
  OFFER_UNLOCKED = 'offer_unlocked', // store: a customer opened its details
  SALE_CONFIRMED = 'sale_confirmed', // store (and customer when an agent confirms)
  RATE_REQUEST = 'rate_request', // customer
  NEW_RATING = 'new_rating', // store
  // Account, payments, broadcast
  STORE_VERIFIED = 'store_verified',
  STORE_NOT_VERIFIED = 'store_not_verified',
  PAYMENT_SUCCESS = 'payment_success',
  BROADCAST = 'broadcast',
  MARKETPLACE_PRODUCT = 'marketplace_product',
  SYSTEM = 'system',
}

@Entity('notifications')
export class Notification {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => User, { eager: true })
  sender: User;

  @ManyToOne(() => User, { eager: true })
  receiver: User;

  @ManyToOne(() => User, { eager: true, nullable: true })
  assignedMod: User | null;

  @Column({ nullable: true })
  requestId: string; // The request this match is related to

  @Column({ nullable: true })
  offerId: string; // The offer this match is related to

  @Column({
    type: 'simple-enum',
    enum: NotificationType,
    default: NotificationType.MATCH_REQUEST,
  })
  type: NotificationType;

  @Column({
    type: 'simple-enum',
    enum: NotificationStatus,
    default: NotificationStatus.PENDING,
  })
  status: NotificationStatus;

  // Short heading of the notice; the body is `message`. Older rows have no title (title was in message).
  @Column({ nullable: true })
  title?: string;

  @Column({ nullable: true })
  message: string;

  @CreateDateColumn()
  createdAt: Date;
}
