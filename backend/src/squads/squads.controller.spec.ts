import { Test, TestingModule } from '@nestjs/testing';
import { SquadsController } from './squads.controller';
import { SquadsService } from './squads.service';

describe('SquadsController', () => {
    let controller: SquadsController;
    let service: SquadsService;

    const mockService = {
        create: jest.fn().mockResolvedValue({ id: '1' }),
        join: jest.fn().mockResolvedValue({ id: '1' }),
        findMySquads: jest.fn().mockResolvedValue([]),
        findOne: jest.fn().mockResolvedValue({ id: '1' }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [SquadsController],
            providers: [
                {
                    provide: SquadsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<SquadsController>(SquadsController);
        service = module.get<SquadsService>(SquadsService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('create', () => {
        it('should create squad', async () => {
            const req = { user: { userId: 'u1' } };
            const body = { name: 'Squad1', tournamentId: 't1' };
            await controller.create(req, body);
            expect(service.create).toHaveBeenCalledWith('Squad1', 't1', 'u1');
        });
    });

    describe('join', () => {
        it('should join squad', async () => {
            const req = { user: { userId: 'u1' } };
            const body = { code: '123456' };
            await controller.join(req, body);
            expect(service.join).toHaveBeenCalledWith('123456', 'u1');
        });
    });
});
