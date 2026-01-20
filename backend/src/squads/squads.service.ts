import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { Squad } from './entities/squad.entity';
import { SquadMember, SquadRole } from './entities/squad-member.entity';

@Injectable()
export class SquadsService {
    constructor(
        @InjectRepository(Squad)
        private squadsRepository: Repository<Squad>,
        @InjectRepository(SquadMember)
        private membersRepository: Repository<SquadMember>,
    ) { }

    async create(name: string, tournamentId: string, userId: string): Promise<Squad> {
        // Validate unique name in tournament
        const existing = await this.squadsRepository.findOne({
            where: { name, tournamentId }
        });

        if (existing) {
            throw new Error('Squad name already taken in this tournament');
        }

        const code = Math.floor(100000 + Math.random() * 900000).toString();
        const squad = this.squadsRepository.create({
            name,
            tournamentId,
            code,
            isPublic: false,
        });
        const savedSquad = await this.squadsRepository.save(squad);

        const member = this.membersRepository.create({
            userId,
            squadId: savedSquad.id,
            role: SquadRole.CAPTAIN,
        });
        await this.membersRepository.save(member);

        return savedSquad;
    }

    async join(code: string, userId: string): Promise<Squad> {
        const squad = await this.squadsRepository.findOne({ where: { code } });
        if (!squad) {
            throw new Error('Squad not found');
        }

        const existing = await this.membersRepository.findOne({
            where: { userId, squadId: squad.id },
        });
        if (existing) {
            return squad;
        }

        const memberCount = await this.membersRepository.count({
            where: { squadId: squad.id },
        });

        if (memberCount >= 5) {
            throw new Error('Squad is full (Max 5 members)');
        }

        const member = this.membersRepository.create({
            userId,
            squadId: squad.id,
            role: SquadRole.MEMBER,
        });
        await this.membersRepository.save(member);

        return squad;
    }

    async findOne(id: string): Promise<Squad> {
        return this.squadsRepository.findOne({
            where: { id },
            relations: ['members', 'members.user'],
        });
    }

    async findMySquads(userId: string): Promise<Squad[]> {
        const memberships = await this.membersRepository.find({
            where: { userId },
            select: ['squadId'],
        });

        const squadIds = memberships.map(m => m.squadId);

        if (squadIds.length === 0) {
            return [];
        }

        return this.squadsRepository.find({
            where: { id: In(squadIds) },
            relations: ['members', 'members.user'],
        });
    }
}
