import { Test, TestingModule } from '@nestjs/testing';
import { TeamsController } from './teams.controller';
import { TeamsService } from './teams.service';

describe('TeamsController', () => {
    let controller: TeamsController;
    let service: TeamsService;

    const mockService = {
        create: jest.fn().mockResolvedValue({ id: '1' }),
        findPublicTeams: jest.fn().mockResolvedValue([]),
        join: jest.fn().mockResolvedValue({ id: '1' }),
        findUserTeams: jest.fn().mockResolvedValue([]),
        findOne: jest.fn().mockResolvedValue({ id: '1' }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [TeamsController],
            providers: [
                {
                    provide: TeamsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<TeamsController>(TeamsController);
        service = module.get<TeamsService>(TeamsService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('create', () => {
        it('should create team', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.create(req, { name: 'T1', tournamentId: 't1' });
            expect(service.create).toHaveBeenCalledWith('T1', 't1', 'u1', undefined);
        });
    });

    describe('findPublic', () => {
        it('should find public teams', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.findPublic(req);
            expect(service.findPublicTeams).toHaveBeenCalled();
        });
    });
});
