import { Test, TestingModule } from '@nestjs/testing';
import { SystemSettingsService } from './system_settings.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { SystemSetting } from './entities/system_setting.entity';

describe('SystemSettingsService', () => {
    let service: SystemSettingsService;
    let repo: any;

    const mockRepository = {
        find: jest.fn().mockResolvedValue([]),
        findOne: jest.fn(),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((s) => Promise.resolve({ id: '1', ...s })),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                SystemSettingsService,
                {
                    provide: getRepositoryToken(SystemSetting),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<SystemSettingsService>(SystemSettingsService);
        repo = module.get(getRepositoryToken(SystemSetting));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('update', () => {
        it('should create if not exists', async () => {
            mockRepository.findOne.mockResolvedValueOnce(null);
            await service.update('k', 'v');
            expect(repo.create).toHaveBeenCalledWith({ key: 'k', value: 'v' });
            expect(repo.save).toHaveBeenCalled();
        });

        it('should update if exists', async () => {
            mockRepository.findOne.mockResolvedValueOnce({ key: 'k', value: 'old' });
            const result = await service.update('k', 'new');
            expect(result.value).toBe('new');
        });
    });

    describe('getValue', () => {
        it('should return typed value', async () => {
            mockRepository.findOne.mockResolvedValueOnce({ key: 'b', value: 'true', type: 'boolean' });
            expect(await service.getValue('b')).toBe(true);

            mockRepository.findOne.mockResolvedValueOnce({ key: 'n', value: '123', type: 'number' });
            expect(await service.getValue('n')).toBe(123);
        });
    });
});
