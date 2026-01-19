import {
    Entity,
    Column,
    PrimaryGeneratedColumn,
    ManyToOne,
    CreateDateColumn,
    UpdateDateColumn,
    JoinColumn,
    Unique,
} from 'typeorm';
import { User } from '../../users/entities/user.entity';
import { Squad } from './squad.entity';

export enum SquadRole {
    CAPTAIN = 'CAPTAIN',
    MEMBER = 'MEMBER',
}

@Entity('squad_members')
@Unique(['userId', 'squadId'])
export class SquadMember {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    userId: string;

    @ManyToOne(() => User, (user) => user.squadMemberships)
    @JoinColumn({ name: 'userId' })
    user: User;

    @Column()
    squadId: string;

    @ManyToOne(() => Squad, (squad) => squad.members)
    @JoinColumn({ name: 'squadId' })
    squad: Squad;

    @Column({
        type: 'enum',
        enum: SquadRole,
        default: SquadRole.MEMBER,
    })
    role: SquadRole;

    @CreateDateColumn()
    createdAt: Date;

    @UpdateDateColumn()
    updatedAt: Date;
}
