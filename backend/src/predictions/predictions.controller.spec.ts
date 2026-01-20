import { Test, TestingModule } from '@nestjs/testing';
import { PredictionsController } from './predictions.controller';
import { PredictionsService } from './predictions.service';

describe('PredictionsController', () => {
    let controller: PredictionsController;
    let service: PredictionsService;

    const mockService = {
        submitPrediction: jest.fn().mockResolvedValue({ id: '1' }),
        getMyPredictions: jest.fn().mockResolvedValue([]),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [PredictionsController],
            providers: [
                {
                    provide: PredictionsService,
                    useValue: mockService,
                },
            ],
        }).compile();

        controller = module.get<PredictionsController>(PredictionsController);
        service = module.get<PredictionsService>(PredictionsService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('submitPrediction', () => {
        it('should submit prediction', async () => {
            const req = { user: { userId: 'u1' } };
            const body = { matchId: 'm1', homeScore: 2, awayScore: 1 };
            await controller.submitPrediction(req, body);
            expect(service.submitPrediction).toHaveBeenCalledWith('u1', 'm1', 2, 1);
        });
    });

    describe('getMyPredictions', () => {
        it('should return predictions', async () => {
            const req = { user: { userId: 'u1' } };
            await controller.getMyPredictions(req);
            expect(service.getMyPredictions).toHaveBeenCalledWith('u1');
        });
    });
});
