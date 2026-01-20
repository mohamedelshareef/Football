import { Test, TestingModule } from '@nestjs/testing';
import { NotificationsController } from './notifications.controller';
import { NotificationsService } from './notifications.service';

describe('NotificationsController', () => {
    let controller: NotificationsController;
    let service: NotificationsService;

    const mockService = {
        findAll: jest.fn().mockResolvedValue([]),
        markAsRead: jest.fn().mockResolvedValue(undefined),
        create: jest.fn().mockResolvedValue({ id: '1' }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [NotificationsController],
            providers: [
                {
                    provide: NotificationsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<NotificationsController>(NotificationsController);
        service = module.get<NotificationsService>(NotificationsService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('findAll', () => {
        it('should return user notifications', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.findAll(req);
            expect(service.findAll).toHaveBeenCalledWith('u1');
        });
    });

    describe('markAsRead', () => {
        it('should mark notification as read', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.markAsRead(req, 'n1');
            expect(service.markAsRead).toHaveBeenCalledWith('n1', 'u1');
        });
    });
});
