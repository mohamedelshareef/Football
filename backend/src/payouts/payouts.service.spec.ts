import { Test, TestingModule } from '@nestjs/testing';
import { PayoutsService } from './payouts.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Payout, PayoutStatus } from './entities/payout.entity';
import { NotFoundException } from '@nestjs/common';

describe('PayoutsService', () => {
    let service: PayoutsService;
    let repo: any;

    const mockRepository = {
        find: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((p) => Promise.resolve({ id: '1', ...p })),
        findOne: jest.fn().mockResolvedValue({ id: '1', status: PayoutStatus.PENDING }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                PayoutsService,
                {
                    provide: getRepositoryToken(Payout),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<PayoutsService>(PayoutsService);
        repo = module.get(getRepositoryToken(Payout));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should create pending payout', async () => {
            const result = await service.create('u1', 50);
            expect(result.status).toBe(PayoutStatus.PENDING);
            expect(result.amount).toBe(50);
        });
    });

    describe('process', () => {
        it('should update status', async () => {
            const result = await service.process('1', PayoutStatus.PROCESSED);
            expect(result.status).toBe(PayoutStatus.PROCESSED);
        });

        it('should throw if not found', async () => {
            mockRepository.findOne.mockResolvedValueOnce(null);
            await expect(service.process('999', PayoutStatus.PROCESSED)).rejects.toThrow(NotFoundException);
        });
    });
});
