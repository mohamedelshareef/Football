import { Test, TestingModule } from '@nestjs/testing';
import { LeaderboardController } from './leaderboard.controller';
import { LeaderboardService } from './leaderboard.service';

describe('LeaderboardController', () => {
    let controller: LeaderboardController;
    let service: LeaderboardService;

    const mockLeaderboardService = {
        getGlobalStandings: jest.fn().mockResolvedValue([
            { id: '1', displayName: 'User1', totalPoints: 100 },
            { id: '2', displayName: 'User2', totalPoints: 90 },
        ]),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [LeaderboardController],
            providers: [
                {
                    provide: LeaderboardService,
                    useValue: mockLeaderboardService,
                },
            ],
        }).compile();

        controller = module.get<LeaderboardController>(LeaderboardController);
        service = module.get<LeaderboardService>(LeaderboardService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('getGlobalStandings', () => {
        it('should return global standings', async () => {
            const result = await controller.getGlobalStandings();
            expect(result).toHaveLength(2);
            expect(result[0].displayName).toBe('User1');
            expect(service.getGlobalStandings).toHaveBeenCalled();
        });
    });
});
