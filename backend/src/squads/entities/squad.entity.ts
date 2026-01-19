import {
    Entity,
    Column,
    PrimaryGeneratedColumn,
    OneToMany,
    CreateDateColumn,
    UpdateDateColumn,
} from 'typeorm';
import { SquadMember } from './squad-member.entity';

@Entity('squads')
export class Squad {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    name: string;

    @Column()
    tournamentId: string;

    @Column({ unique: true })
    code: string;

    @Column({ default: false })
    isPublic: boolean;

    @OneToMany(() => SquadMember, (member) => member.squad)
    members: SquadMember[];

    @CreateDateColumn()
    createdAt: Date;

    @UpdateDateColumn()
    updatedAt: Date;
}
