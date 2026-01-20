import { Test, TestingModule } from '@nestjs/testing';
import { MatchesService } from './matches.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Match, MatchStatus } from './entities/match.entity';
import { LeaderboardService } from '../leaderboard/leaderboard.service';
import { NotFoundException } from '@nestjs/common';

describe('MatchesService', () => {
    let service: MatchesService;
    let matchRepo: any;
    let leaderboardService: any;

    const mockRepository = {
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((match) => Promise.resolve({ id: '1', ...match })),
        find: jest.fn().mockResolvedValue([{ id: '1' }]),
        findOne: jest.fn().mockResolvedValue({ id: '1', homeScore: 0, awayScore: 0 }),
    };

    const mockLeaderboardService = {
        calculatePointsForMatch: jest.fn().mockResolvedValue(undefined),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                MatchesService,
                {
                    provide: getRepositoryToken(Match),
                    useValue: mockRepository,
                },
                {
                    provide: LeaderboardService,
                    useValue: mockLeaderboardService,
                },
            ],
        }).compile();

        service = module.get<MatchesService>(MatchesService);
        matchRepo = module.get(getRepositoryToken(Match));
        leaderboardService = module.get(LeaderboardService);
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should handle legacy string IDs', async () => {
            const dto = { homeTeam: 'A', awayTeam: 'B' };
            const result = await service.create(dto);
            expect(matchRepo.create).toHaveBeenCalledWith({ homeTeamId: 'A', awayTeamId: 'B' });
        });
    });

    describe('updateResult', () => {
        it('should update scores and calculate points if finished', async () => {
            await service.updateResult('1', 2, 1, MatchStatus.FINISHED);
            expect(matchRepo.save).toHaveBeenCalled();
            expect(leaderboardService.calculatePointsForMatch).toHaveBeenCalledWith('1', 2, 1);
        });
    });

    describe('findOne', () => {
        it('should throw if not found', async () => {
            mockRepository.findOne.mockResolvedValueOnce(null);
            await expect(service.findOne('999')).rejects.toThrow(NotFoundException);
        });
    });
});
