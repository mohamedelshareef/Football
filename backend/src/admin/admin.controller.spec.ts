import { Test, TestingModule } from '@nestjs/testing';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';

describe('AdminController', () => {
    let controller: AdminController;
    let service: AdminService;

    const mockAdminService = {
        getStats: jest.fn().mockResolvedValue({
            totalUsers: 10,
            activeTournaments: 2,
            matchesCount: 50,
        }),
        getAnalytics: jest.fn().mockResolvedValue({
            userGrowth: [],
            predictionVolume: [],
            dailyActiveUsers: [],
        }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [AdminController],
            providers: [
                {
                    provide: AdminService,
                    useValue: mockAdminService,
                },
            ],
        }).compile();

        controller = module.get<AdminController>(AdminController);
        service = module.get<AdminService>(AdminService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('getStats', () => {
        it('should return stats', async () => {
            const result = await controller.getStats();
            expect(result).toEqual({
                totalUsers: 10,
                activeTournaments: 2,
                matchesCount: 50,
            });
            expect(service.getStats).toHaveBeenCalled();
        });
    });

    describe('getAnalytics', () => {
        it('should return analytics data', async () => {
            const result = await controller.getAnalytics();
            expect(result).toHaveProperty('userGrowth');
            expect(result).toHaveProperty('predictionVolume');
            expect(result).toHaveProperty('dailyActiveUsers');
            expect(service.getAnalytics).toHaveBeenCalled();
        });
    });
});
