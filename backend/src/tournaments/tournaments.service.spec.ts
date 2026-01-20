import { Test, TestingModule } from '@nestjs/testing';
import { TournamentsService } from './tournaments.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Tournament } from './entities/tournament.entity';

describe('TournamentsService', () => {
    let service: TournamentsService;
    let repo: any;

    const mockRepository = {
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((t) => Promise.resolve({ id: '1', ...t })),
        find: jest.fn().mockResolvedValue([]),
        findOne: jest.fn().mockResolvedValue({ id: '1' }),
        update: jest.fn().mockResolvedValue({ affected: 1 }),
        delete: jest.fn().mockResolvedValue({ affected: 1 }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                TournamentsService,
                {
                    provide: getRepositoryToken(Tournament),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<TournamentsService>(TournamentsService);
        repo = module.get(getRepositoryToken(Tournament));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should create tournament', async () => {
            const result = await service.create({ name: 'T1' });
            expect(result.name).toBe('T1');
            expect(repo.save).toHaveBeenCalled();
        });
    });

    describe('findAll', () => {
        it('should return active tournaments', async () => {
            await service.findAll();
            expect(repo.find).toHaveBeenCalledWith({ where: { isActive: true } });
        });
    });
});
