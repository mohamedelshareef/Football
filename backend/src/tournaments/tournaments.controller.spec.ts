import { Test, TestingModule } from '@nestjs/testing';
import { TournamentsController } from './tournaments.controller';
import { TournamentsService } from './tournaments.service';

describe('TournamentsController', () => {
    let controller: TournamentsController;
    let service: TournamentsService;

    const mockService = {
        findAll: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockResolvedValue({ id: '1' }),
        update: jest.fn().mockResolvedValue({ id: '1' }),
        remove: jest.fn().mockResolvedValue(undefined),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [TournamentsController],
            providers: [
                {
                    provide: TournamentsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<TournamentsController>(TournamentsController);
        service = module.get<TournamentsService>(TournamentsService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('findAll', () => {
        it('should return tournaments', async () => {
            await controller.findAll();
            expect(service.findAll).toHaveBeenCalled();
        });
    });

    describe('create', () => {
        it('should create tournament', async () => {
            await controller.create({ name: 'T1' });
            expect(service.create).toHaveBeenCalledWith({ name: 'T1' });
        });
    });
});
