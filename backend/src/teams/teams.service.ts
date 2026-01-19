import {
  Injectable,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Team } from './entities/team.entity';
import { TeamMember, TeamRole } from './entities/team-member.entity';
// Simple random string generator for code
import { randomBytes } from 'crypto';

@Injectable()
export class TeamsService {
  constructor(
    @InjectRepository(Team)
    private readonly teamRepository: Repository<Team>,
    @InjectRepository(TeamMember)
    private readonly memberRepository: Repository<TeamMember>,
  ) { }

  private generateCode(): string {
    // Generate 6 character alphanumeric code (uppercase)
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    let code = '';
    for (let i = 0; i < 6; i++) {
      code += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return code;
  }

  async create(
    name: string,
    tournamentId: string,
    userId: string,
    isPublic: boolean = false,
  ): Promise<Team> {
    // TODO: explicit check if user already in a team for this tournament?

    let code = this.generateCode();
    // Ensure uniqueness (simple retry)
    while (await this.teamRepository.findOne({ where: { code } })) {
      code = this.generateCode();
    }

    const team = this.teamRepository.create({
      name,
      tournamentId,
      code,
      isPublic,
    });

    const savedTeam = await this.teamRepository.save(team);

    // Add creator as Captain
    const member = this.memberRepository.create({
      userId,
      teamId: savedTeam.id,
      role: TeamRole.CAPTAIN,
    });
    await this.memberRepository.save(member);

    return savedTeam;
  }

  async findPublicTeams(): Promise<Team[]> {
    return this.teamRepository.find({
      where: { isPublic: true },
      relations: ['members', 'members.user'], // Include members to show count
    });
  }

  async join(code: string, userId: string): Promise<Team> {
    const team = await this.teamRepository.findOne({ where: { code } });
    if (!team) {
      throw new NotFoundException('Team not found');
    }

    // Check if already in team (this part is tricky if we allow multiple teams in diff tournaments)
    // Check if user is already in a team for this tournament
    const existingMember = await this.memberRepository.findOne({
      where: {
        userId,
        team: { tournamentId: team.tournamentId }
      },
      relations: ['team']
    });
    if (existingMember) {
      return team; // Already joined
    }

    const count = await this.memberRepository.count({
      where: { teamId: team.id },
    });
    if (count >= 5) {
      throw new BadRequestException('Team is full');
    }

    const member = this.memberRepository.create({
      userId,
      teamId: team.id,
      role: TeamRole.MEMBER,
    });
    await this.memberRepository.save(member);

    return team;
  }

  async findOne(id: string): Promise<Team> {
    return this.teamRepository.findOne({
      where: { id },
      relations: ['members', 'members.user'],
    });
  }

  async findUserTeams(userId: string): Promise<Team[]> {
    const members = await this.memberRepository.find({
      where: { userId },
      relations: ['team'],
    });
    return members.map((m) => m.team);
  }
}
