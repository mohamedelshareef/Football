import { Test, TestingModule } from '@nestjs/testing';
import { AdminService } from './admin.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { User } from '../users/entities/user.entity';
import { Tournament } from '../tournaments/entities/tournament.entity';
import { Match } from '../matches/entities/match.entity';

describe('AdminService', () => {
    let service: AdminService;

    const mockRepository = {
        count: jest.fn().mockResolvedValue(10),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                AdminService,
                {
                    provide: getRepositoryToken(User),
                    useValue: mockRepository,
                },
                {
                    provide: getRepositoryToken(Tournament),
                    useValue: mockRepository,
                },
                {
                    provide: getRepositoryToken(Match),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<AdminService>(AdminService);
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('getStats', () => {
        it('should return counts from all repositories', async () => {
            const result = await service.getStats();
            expect(result).toEqual({
                totalUsers: 10,
                activeTournaments: 10,
                matchesCount: 10,
            });
            expect(mockRepository.count).toHaveBeenCalledTimes(3);
        });
    });

    describe('getAnalytics', () => {
        it('should return mocked analytics data', async () => {
            const result = await service.getAnalytics();
            expect(result.userGrowth).toBeInstanceOf(Array);
            expect(result.predictionVolume).toBeInstanceOf(Array);
            expect(result.dailyActiveUsers).toBeInstanceOf(Array);
        });
    });
});
