import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../users/entities/user.entity';
import { Prediction } from '../predictions/entities/prediction.entity';

@Injectable()
export class LeaderboardService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    @InjectRepository(Prediction) // Need to inject Prediction repo
    private readonly predictionRepository: Repository<Prediction>,
  ) {}

  async getGlobalStandings(): Promise<User[]> {
    return this.userRepository.find({
      order: {
        totalPoints: 'DESC',
      },
      take: 50,
    });
  }

  async calculatePointsForMatch(
    matchId: string,
    resultHome: number,
    resultAway: number,
  ) {
    console.log(
      `Calculating points for match ${matchId} (Result: ${resultHome}-${resultAway})`,
    );

    // 1. Get all predictions for this match
    const predictions = await this.predictionRepository.find({
      where: { matchId },
    });
    console.log(`Found ${predictions.length} predictions`);

    for (const pred of predictions) {
      let points = 0;

      // Exact Score (3 pts)
      if (pred.homeScore === resultHome && pred.awayScore === resultAway) {
        points = 3;
      }
      // Correct Outcome (1 pt)
      else if (
        (pred.homeScore > pred.awayScore && resultHome > resultAway) || // Home Win
        (pred.homeScore < pred.awayScore && resultHome < resultAway) || // Away Win
        (pred.homeScore === pred.awayScore && resultHome === resultAway) // Draw
      ) {
        points = 1;
      }

      if (points > 0) {
        console.log(`User ${pred.userId} earned ${points} points`);
        // Update User Total Points
        // Note: In real app, we should use transactions and atomic increments
        await this.userRepository.increment(
          { id: pred.userId },
          'totalPoints',
          points,
        );
      }
    }
  }
}
