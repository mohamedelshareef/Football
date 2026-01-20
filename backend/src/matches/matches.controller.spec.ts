import { Test, TestingModule } from '@nestjs/testing';
import { MatchesController } from './matches.controller';
import { MatchesService } from './matches.service';
import { MatchStatus } from './entities/match.entity';

describe('MatchesController', () => {
    let controller: MatchesController;
    let service: MatchesService;

    const mockMatchesService = {
        findAll: jest.fn().mockResolvedValue([
            { id: '1', homeTeamId: 'A', awayTeamId: 'B' },
        ]),
        create: jest.fn().mockImplementation((dto) => Promise.resolve({ id: '1', ...dto })),
        updateResult: jest.fn().mockResolvedValue({ id: '1', status: MatchStatus.FINISHED }),
        update: jest.fn().mockResolvedValue({ id: '1', venue: 'New Venue' }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [MatchesController],
            providers: [
                {
                    provide: MatchesService,
                    useValue: mockMatchesService,
                },
            ],
        }).compile();

        controller = module.get<MatchesController>(MatchesController);
        service = module.get<MatchesService>(MatchesService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('findAll', () => {
        it('should return matches', async () => {
            const result = await controller.findAll('tourn-1');
            expect(result).toHaveLength(1);
            expect(service.findAll).toHaveBeenCalledWith('tourn-1');
        });
    });

    describe('create', () => {
        it('should create a match', async () => {
            const dto = { homeTeamId: 'A', awayTeamId: 'B' };
            const result = await controller.create(dto);
            expect(result).toHaveProperty('id', '1');
            expect(service.create).toHaveBeenCalledWith(dto);
        });
    });

    describe('updateResult', () => {
        it('should update match result', async () => {
            const result = await controller.updateResult('1', { homeScore: 2, awayScore: 1, status: MatchStatus.FINISHED });
            expect(result.status).toBe(MatchStatus.FINISHED);
            expect(service.updateResult).toHaveBeenCalledWith('1', 2, 1, MatchStatus.FINISHED);
        });
    });
});
