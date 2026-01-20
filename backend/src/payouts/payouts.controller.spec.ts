import { Test, TestingModule } from '@nestjs/testing';
import { PayoutsController, UserPayoutsController } from './payouts.controller';
import { PayoutsService } from './payouts.service';
import { PayoutStatus } from './entities/payout.entity';

describe('PayoutsControllers', () => {
    let adminController: PayoutsController;
    let userController: UserPayoutsController;
    let service: PayoutsService;

    const mockService = {
        findAll: jest.fn().mockResolvedValue([]),
        process: jest.fn().mockResolvedValue({ id: '1', status: PayoutStatus.PROCESSED }),
        create: jest.fn().mockResolvedValue({ id: '1', amount: 100 }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [PayoutsController, UserPayoutsController],
            providers: [
                {
                    provide: PayoutsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        adminController = module.get<PayoutsController>(PayoutsController);
        userController = module.get<UserPayoutsController>(UserPayoutsController);
        service = module.get<PayoutsService>(PayoutsService);
    });

    it('should be defined', () => {
        expect(adminController).toBeDefined();
        expect(userController).toBeDefined();
    });

    describe('AdminController', () => {
        it('findAll should call service', async () => {
            await adminController.findAll();
            expect(service.findAll).toHaveBeenCalled();
        });

        it('process should update status', async () => {
            await adminController.process('1', PayoutStatus.PROCESSED);
            expect(service.process).toHaveBeenCalledWith('1', PayoutStatus.PROCESSED);
        });
    });

    describe('UserController', () => {
        it('requestPayout should create payout', async () => {
            const req = { user: { id: 'u1' } };
            await userController.requestPayout(req, 100);
            expect(service.create).toHaveBeenCalledWith('u1', 100);
        });
    });
});
