import { Test, TestingModule } from '@nestjs/testing';
import { SupportService } from './support.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { SupportTicket, TicketStatus } from './entities/support-ticket.entity';
import { NotFoundException } from '@nestjs/common';

describe('SupportService', () => {
    let service: SupportService;
    let repo: any;

    const mockRepository = {
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((t) => Promise.resolve({ id: '1', ...t })),
        find: jest.fn().mockResolvedValue([]),
        findOne: jest.fn().mockResolvedValue({ id: '1' }),
        update: jest.fn(),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                SupportService,
                {
                    provide: getRepositoryToken(SupportTicket),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<SupportService>(SupportService);
        repo = module.get(getRepositoryToken(SupportTicket));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should create ticket', async () => {
            const result = await service.create('u1', 'Sub', 'Msg');
            expect(result.subject).toBe('Sub');
            expect(repo.save).toHaveBeenCalled();
        });
    });

    describe('updateStatus', () => {
        it('should update status', async () => {
            const result = await service.updateStatus('1', TicketStatus.RESOLVED);
            expect(result.status).toBe(TicketStatus.RESOLVED);
        });

        it('should throw if not found', async () => {
            mockRepository.findOne.mockResolvedValueOnce(null);
            await expect(service.updateStatus('999', TicketStatus.RESOLVED)).rejects.toThrow(NotFoundException);
        });
    });
});
