import { Test, TestingModule } from '@nestjs/testing';
import { LeaderboardService } from './leaderboard.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { User } from '../users/entities/user.entity';
import { Prediction } from '../predictions/entities/prediction.entity';

describe('LeaderboardService', () => {
    let service: LeaderboardService;
    let userRepo: any;
    let predictionRepo: any;

    const mockUserRepo = {
        find: jest.fn().mockResolvedValue([{ id: '1', totalPoints: 100 }]),
        increment: jest.fn().mockResolvedValue({ affected: 1 }),
    };

    const mockPredictionRepo = {
        find: jest.fn(),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                LeaderboardService,
                {
                    provide: getRepositoryToken(User),
                    useValue: mockUserRepo,
                },
                {
                    provide: getRepositoryToken(Prediction),
                    useValue: mockPredictionRepo,
                },
            ],
        }).compile();

        service = module.get<LeaderboardService>(LeaderboardService);
        userRepo = module.get(getRepositoryToken(User));
        predictionRepo = module.get(getRepositoryToken(Prediction));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('getGlobalStandings', () => {
        it('should return users ordered by totalPoints', async () => {
            const result = await service.getGlobalStandings();
            expect(userRepo.find).toHaveBeenCalledWith({
                order: { totalPoints: 'DESC' },
                take: 50,
            });
            expect(result).toHaveLength(1);
        });
    });

    describe('calculatePointsForMatch', () => {
        it('should calculate points correctly for predictions', async () => {
            const matchId = 'match-1';
            const resultHome = 2;
            const resultAway = 1;

            const predictions = [
                { userId: 'user-1', homeScore: 2, awayScore: 1 }, // Exact score: 3 points
                { userId: 'user-2', homeScore: 3, awayScore: 0 }, // Correct outcome: 1 point
                { userId: 'user-3', homeScore: 0, awayScore: 1 }, // Wrong: 0 points
            ];

            mockPredictionRepo.find.mockResolvedValue(predictions);

            await service.calculatePointsForMatch(matchId, resultHome, resultAway);

            // User 1 gets 3 pts
            expect(userRepo.increment).toHaveBeenCalledWith({ id: 'user-1' }, 'totalPoints', 3);
            // User 2 gets 1 pt
            expect(userRepo.increment).toHaveBeenCalledWith({ id: 'user-2' }, 'totalPoints', 1);
            // User 3 gets 0 pts - increment not called
            expect(userRepo.increment).not.toHaveBeenCalledWith({ id: 'user-3' }, 'totalPoints', expect.any(Number));
        });
    });
});
