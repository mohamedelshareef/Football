import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Match, MatchStatus } from './entities/match.entity';
import { LeaderboardService } from '../leaderboard/leaderboard.service';

@Injectable()
export class MatchesService {
  constructor(
    @InjectRepository(Match)
    private readonly matchRepository: Repository<Match>,
    private readonly leaderboardService: LeaderboardService,
  ) { }

  async create(createMatchDto: any): Promise<Match> {
    // Handle potential string IDs for teams from legacy calls or seed scripts
    if (typeof createMatchDto.homeTeam === 'string') {
      createMatchDto.homeTeamId = createMatchDto.homeTeam;
      delete createMatchDto.homeTeam;
    }
    if (typeof createMatchDto.awayTeam === 'string') {
      createMatchDto.awayTeamId = createMatchDto.awayTeam;
      delete createMatchDto.awayTeam;
    }

    const match = this.matchRepository.create(createMatchDto as Partial<Match>);
    return this.matchRepository.save(match);
  }

  async findAll(tournamentId?: string): Promise<Match[]> {
    const where = tournamentId ? { tournamentId } : {};
    return this.matchRepository.find({
      where,
      order: { startTime: 'ASC' },
    });
  }

  async findOne(id: string): Promise<Match> {
    const match = await this.matchRepository.findOne({ where: { id } });
    if (!match) {
      throw new NotFoundException('Match not found');
    }
    return match;
  }

  async updateResult(
    id: string,
    homeScore: number,
    awayScore: number,
    status: MatchStatus,
  ): Promise<Match> {
    const match = await this.findOne(id);
    match.homeScore = homeScore;
    match.awayScore = awayScore;
    match.status = status;

    const savedMatch = await this.matchRepository.save(match);

    if (status === MatchStatus.FINISHED) {
      await this.leaderboardService.calculatePointsForMatch(
        id,
        homeScore,
        awayScore,
      );
    }

    return savedMatch;
  }

  async update(id: string, updateMatchDto: Partial<Match>): Promise<Match> {
    const match = await this.findOne(id);
    Object.assign(match, updateMatchDto);
    return this.matchRepository.save(match);
  }
}
