import { Test, TestingModule } from '@nestjs/testing';
import { PredictionsService } from './predictions.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Prediction } from './entities/prediction.entity';
import { MatchesService } from '../matches/matches.service';
import { MatchStatus } from '../matches/entities/match.entity';
import { ForbiddenException, BadRequestException } from '@nestjs/common';

describe('PredictionsService', () => {
    let service: PredictionsService;
    let predictionRepo: any;
    let matchesService: any;

    const mockRepository = {
        findOne: jest.fn(),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((p) => Promise.resolve({ id: '1', ...p })),
        find: jest.fn().mockResolvedValue([]),
    };

    const mockMatchesService = {
        findOne: jest.fn().mockResolvedValue({
            id: 'm1',
            status: MatchStatus.SCHEDULED,
            startTime: new Date(Date.now() + 100000), // Future
            tournamentId: 't1',
        }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                PredictionsService,
                {
                    provide: getRepositoryToken(Prediction),
                    useValue: mockRepository,
                },
                {
                    provide: MatchesService,
                    useValue: mockMatchesService,
                },
            ],
        }).compile();

        service = module.get<PredictionsService>(PredictionsService);
        predictionRepo = module.get(getRepositoryToken(Prediction));
        matchesService = module.get(MatchesService);
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('submitPrediction', () => {
        it('should create new prediction if not exists', async () => {
            mockRepository.findOne.mockResolvedValueOnce(null); // Not used joker
            mockRepository.findOne.mockResolvedValueOnce(null); // No existing prediction

            const result = await service.submitPrediction('u1', 'm1', 2, 1);
            expect(result.homeScore).toBe(2);
            expect(predictionRepo.save).toHaveBeenCalled();
        });

        it('should throw if match started', async () => {
            mockMatchesService.findOne.mockResolvedValueOnce({
                status: MatchStatus.SCHEDULED,
                startTime: new Date(Date.now() - 1000), // Past
            });
            await expect(service.submitPrediction('u1', 'm1', 2, 1)).rejects.toThrow(ForbiddenException);
        });
    });

    describe('getMyPredictions', () => {
        it('should return user predictions', async () => {
            await service.getMyPredictions('u1');
            expect(predictionRepo.find).toHaveBeenCalledWith({
                where: { userId: 'u1' },
                relations: ['match'],
                order: { createdAt: 'DESC' },
            });
        });
    });
});
