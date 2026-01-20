import { Test, TestingModule } from '@nestjs/testing';
import { SupportController } from './support.controller';
import { SupportService } from './support.service';
import { TicketStatus } from './entities/support-ticket.entity';

describe('SupportController', () => {
    let controller: SupportController;
    let service: SupportService;

    const mockService = {
        create: jest.fn().mockResolvedValue({ id: '1' }),
        findMyTickets: jest.fn().mockResolvedValue([]),
        findAll: jest.fn().mockResolvedValue([]),
        updateStatus: jest.fn().mockResolvedValue({ id: '1', status: TicketStatus.RESOLVED }),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [SupportController],
            providers: [
                {
                    provide: SupportService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<SupportController>(SupportController);
        service = module.get<SupportService>(SupportService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('create', () => {
        it('should create ticket', async () => {
            const req = { user: { userId: 'u1' } };
            const body = { subject: 'Help', message: 'Error' };
            await controller.create(req, body);
            expect(service.create).toHaveBeenCalledWith('u1', 'Help', 'Error');
        });
    });

    describe('updateStatus', () => {
        it('should update status', async () => {
            await controller.updateStatus('1', { status: TicketStatus.RESOLVED });
            expect(service.updateStatus).toHaveBeenCalledWith('1', TicketStatus.RESOLVED);
        });
    });
});
