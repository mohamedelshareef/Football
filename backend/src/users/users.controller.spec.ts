import { Test, TestingModule } from '@nestjs/testing';
import { UsersController } from './users.controller';
import { UsersService } from './users.service';

describe('UsersController', () => {
    let controller: UsersController;
    let service: UsersService;

    const mockService = {
        findOne: jest.fn().mockResolvedValue({ id: '1' }),
        updateProfile: jest.fn().mockResolvedValue({ id: '1' }),
        findAll: jest.fn().mockResolvedValue([]),
        updateRole: jest.fn().mockResolvedValue({ id: '1' }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [UsersController],
            providers: [
                {
                    provide: UsersService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<UsersController>(UsersController);
        service = module.get<UsersService>(UsersService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('getProfile', () => {
        it('should return profile', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.getProfile(req);
            expect(service.findOne).toHaveBeenCalledWith('u1');
        });
    });

    describe('updateProfile', () => {
        it('should update profile', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.updateProfile(req, { displayName: 'John', avatarUrl: 'url' });
            expect(service.updateProfile).toHaveBeenCalledWith('u1', 'John', 'url');
        });
    });
});
