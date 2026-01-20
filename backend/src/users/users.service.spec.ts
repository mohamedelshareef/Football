import { Test, TestingModule } from '@nestjs/testing';
import { UsersService } from './users.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { User } from './entities/user.entity';

describe('UsersService', () => {
    let service: UsersService;
    let repo: any;

    const mockRepository = {
        findOne: jest.fn(),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((u) => Promise.resolve({ id: '1', ...u })),
        find: jest.fn().mockResolvedValue([]),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                UsersService,
                {
                    provide: getRepositoryToken(User),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<UsersService>(UsersService);
        repo = module.get(getRepositoryToken(User));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('findOrCreateByPhone', () => {
        it('should create if not exists', async () => {
            mockRepository.findOne.mockResolvedValueOnce(null);
            await service.findOrCreateByPhone('123');
            expect(repo.create).toHaveBeenCalledWith({ phone: '123' });
            expect(repo.save).toHaveBeenCalled();
        });

        it('should return existing', async () => {
            mockRepository.findOne.mockResolvedValueOnce({ id: '1', phone: '123' });
            const result = await service.findOrCreateByPhone('123');
            expect(result.id).toBe('1');
        });
    });

    describe('updateProfile', () => {
        it('should update profile', async () => {
            mockRepository.findOne.mockResolvedValueOnce({ id: '1' });
            const result = await service.updateProfile('1', 'John', 'url');
            expect(result.displayName).toBe('John');
            expect(repo.save).toHaveBeenCalled();
        });
    });
});
