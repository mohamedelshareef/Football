import {
  Entity,
  Column,
  PrimaryGeneratedColumn,
  CreateDateColumn,
  UpdateDateColumn,
  OneToMany,
} from 'typeorm';
import { Payout } from '../../payouts/entities/payout.entity';
import { SquadMember } from '../../squads/entities/squad-member.entity';

export enum UserRole {
  ADMIN = 'ADMIN',
  USER = 'USER',
}

@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ unique: true })
  phone: string;

  @Column({ nullable: true })
  displayName: string;

  @Column({ nullable: true })
  avatarUrl: string;

  @Column({ default: 0 })
  totalPoints: number;

  @Column({ default: 'USER' })
  role: string;

  @OneToMany(() => Payout, (payout) => payout.user)
  payouts: Payout[];

  @OneToMany('SquadMember', 'user')
  squadMemberships: SquadMember[];

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
