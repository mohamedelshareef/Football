import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../users/entities/user.entity';
import { Tournament } from '../tournaments/entities/tournament.entity';
import { Match } from '../matches/entities/match.entity';

@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(User) private usersRepository: Repository<User>,
    @InjectRepository(Tournament)
    private tournamentsRepository: Repository<Tournament>,
    @InjectRepository(Match) private matchesRepository: Repository<Match>,
  ) { }

  async getStats() {
    const totalUsers = await this.usersRepository.count();
    const activeTournaments = await this.tournamentsRepository.count();
    const matchesCount = await this.matchesRepository.count();

    return {
      totalUsers,
      activeTournaments,
      matchesCount,
    };
  }

  async getAnalytics() {
    // Mock data for charts
    return {
      userGrowth: [
        { date: '2026-01-01', count: 10 },
        { date: '2026-01-02', count: 15 },
        { date: '2026-01-03', count: 25 },
        { date: '2026-01-04', count: 40 },
        { date: '2026-01-05', count: 60 },
        { date: '2026-01-06', count: 85 },
        { date: '2026-01-07', count: 120 },
      ],
      predictionVolume: [
        { matchId: '1', count: 45 },
        { matchId: '2', count: 30 },
        { matchId: '3', count: 55 },
        { matchId: '4', count: 80 },
      ],
      dailyActiveUsers: [
        { date: 'Mon', count: 40 },
        { date: 'Tue', count: 35 },
        { date: 'Wed', count: 50 },
        { date: 'Thu', count: 45 },
        { date: 'Fri', count: 60 },
        { date: 'Sat', count: 80 },
        { date: 'Sun', count: 75 },
      ],
    };
  }
}
