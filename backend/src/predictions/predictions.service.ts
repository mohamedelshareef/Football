import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Prediction } from './entities/prediction.entity';
import { MatchesService } from '../matches/matches.service';
import { MatchStatus } from '../matches/entities/match.entity';

@Injectable()
export class PredictionsService {
  constructor(
    @InjectRepository(Prediction)
    private readonly predictionRepository: Repository<Prediction>,
    private readonly matchesService: MatchesService,
  ) { }

  async submitPrediction(
    userId: string,
    matchId: string,
    homeScore: number,
    awayScore: number,
    isJoker: boolean = false,
  ): Promise<Prediction> {
    // 1. Check if match exists
    const match = await this.matchesService.findOne(matchId);

    // 2. Check if match is locked
    if (match.status !== MatchStatus.SCHEDULED) {
      throw new ForbiddenException('Match is already live or finished');
    }
    if (new Date() > match.startTime) {
      throw new ForbiddenException('Match has already started');
    }

    // 3. Joker Validation
    if (isJoker) {
      // Check if user already used joker in this tournament
      const existingJoker = await this.predictionRepository.findOne({
        where: {
          userId,
          isJoker: true,
          match: { tournamentId: match.tournamentId }, // Relation check needs join or careful query
        },
        relations: ['match'],
      });

      // If updating existing prediction to be joker, it's fine (if it's the same match)
      // If existingJoker found and it's NOT the current matchId, then block.
      if (existingJoker && existingJoker.matchId !== matchId) {
        throw new BadRequestException('Joker already used in this tournament');
      }
    }

    // 4. Create/Update
    let prediction = await this.predictionRepository.findOne({
      where: { userId, matchId },
    });

    if (prediction) {
      prediction.homeScore = homeScore;
      prediction.awayScore = awayScore;
      prediction.isJoker = isJoker;
    } else {
      prediction = this.predictionRepository.create({
        userId,
        matchId,
        homeScore,
        awayScore,
        isJoker,
      });
    }

    return this.predictionRepository.save(prediction);
  }

  async getMyPredictions(userId: string): Promise<Prediction[]> {
    return this.predictionRepository.find({
      where: { userId },
      relations: ['match'],
      order: { createdAt: 'DESC' },
    });
  }
}
