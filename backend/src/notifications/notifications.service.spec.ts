import { Test, TestingModule } from '@nestjs/testing';
import { NotificationsService } from './notifications.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Notification } from './entities/notification.entity';

describe('NotificationsService', () => {
    let service: NotificationsService;
    let repo: any;

    const mockRepository = {
        find: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((n) => Promise.resolve({ id: '1', ...n })),
        update: jest.fn().mockResolvedValue({ affected: 1 }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                NotificationsService,
                {
                    provide: getRepositoryToken(Notification),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<NotificationsService>(NotificationsService);
        repo = module.get(getRepositoryToken(Notification));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should create notification', async () => {
            const result = await service.create('u1', 'Title', 'Body');
            expect(result.userId).toBe('u1');
            expect(repo.save).toHaveBeenCalled();
        });
    });

    describe('markAsRead', () => {
        it('should update isRead field', async () => {
            await service.markAsRead('n1', 'u1');
            expect(repo.update).toHaveBeenCalledWith({ id: 'n1', userId: 'u1' }, { isRead: true });
        });
    });
});
