import {
  Entity,
  Column,
  PrimaryGeneratedColumn,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';
import { Exclude } from 'class-transformer';
import type { ScrapyardCar } from '../rules';

export enum UserRole {
  CUSTOMER = 'customer',
  SUPPLIER = 'supplier',
  ADMIN = 'admin',
  MODERATOR = 'moderator',
  STAFF = 'staff',
}


@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'varchar', unique: true, nullable: true })
  email: string | null;

  @Exclude()
  @Column()
  password: string;

  @Column()
  fullName: string;

  @Column({
    type: 'simple-enum',
    enum: UserRole,
    default: UserRole.CUSTOMER,
  })
  role: UserRole;

  // Custom per-user dashboard permissions. null = use role defaults; [] = no dashboard permissions.
  @Column({ type: 'simple-json', nullable: true })
  permissions: string[] | null;

  @Column({ nullable: true })
  phoneNumber: string;

  @Column({ nullable: true })
  whatsapp: string;

  @Column({ nullable: true })
  avatar: string;

  @Column({ nullable: true })
  fcmToken: string;

  // Supplier specific fields
  @Column({ nullable: true })
  supplierType: string; // 'shop' (محل) | 'workshop' (ورشة) | 'scrapyard' (ربش)

  @Column({ nullable: true })
  companyName: string;

  @Column({ nullable: true })
  companyLogo: string;

  @Column({ nullable: true })
  taxId: string;

  @Column({ nullable: true })
  specializations: string; // Stored as comma separated or JSON string

  @Column({ type: 'simple-array', nullable: true })
  scrapyardCarImages: string[]; // legacy flat list; replaced by scrapyardCars

  // ponytail: one post per scrapyard car, kept as JSON on the user. Move to its own table
  // when customers need to browse/search cars across yards.
  @Column({ type: 'simple-json', nullable: true })
  scrapyardCars: ScrapyardCar[];

  // Location fields
  @Column({ nullable: true })
  region: string;

  @Column({ nullable: true })
  city: string;

  @Column({ nullable: true })
  address: string;

  @Column({ type: 'float', nullable: true })
  latitude: number | null;

  @Column({ type: 'float', nullable: true })
  longitude: number | null;

  @Column({ default: 0 })
  points: number; // balance; movements live in points_entries

  // Free trial end (customers). Only usable during shop hours, see rules.isTrialActive.
  @Column({ nullable: true })
  trialEndsAt?: Date; // Date-typed so TypeORM picks datetime (sqlite) / timestamp (postgres)

  @Column({ nullable: true })
  activePlan?: string;

  @Column({ nullable: true })
  activePlanStatus?: string;

  @Column({ default: true })
  isActive: boolean;

  @Column({ default: true })
  isApproved: boolean;

  @Column({ type: 'simple-array', nullable: true })
  verificationDocuments: string[];

  @Column({ default: 'pending' })
  verificationStatus: string;

  @Column({ default: false })
  isEmailVerified: boolean;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
