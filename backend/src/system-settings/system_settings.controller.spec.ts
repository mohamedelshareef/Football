import { Test, TestingModule } from '@nestjs/testing';
import { SystemSettingsController } from './system_settings.controller';
import { SystemSettingsService } from './system_settings.service';

describe('SystemSettingsController', () => {
    let controller: SystemSettingsController;
    let service: SystemSettingsService;

    const mockService = {
        findAll: jest.fn().mockResolvedValue([]),
        update: jest.fn().mockResolvedValue({ key: 'k', value: 'v' }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [SystemSettingsController],
            providers: [
                {
                    provide: SystemSettingsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<SystemSettingsController>(SystemSettingsController);
        service = module.get<SystemSettingsService>(SystemSettingsService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('findAll', () => {
        it('should return settings', async () => {
            await controller.findAll();
            expect(service.findAll).toHaveBeenCalled();
        });
    });

    describe('update', () => {
        it('should update setting', async () => {
            await controller.update('k', { value: 'v' });
            expect(service.update).toHaveBeenCalledWith('k', 'v');
        });
    });
});
