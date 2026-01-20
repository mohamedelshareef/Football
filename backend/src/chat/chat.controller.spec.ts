import { Test, TestingModule } from '@nestjs/testing';
import { ChatController } from './chat.controller';
import { ChatService } from './chat.service';

describe('ChatController', () => {
    let controller: ChatController;
    let service: ChatService;

    const mockChatService = {
        createMessage: jest.fn().mockImplementation((teamId, userId, content) => ({
            id: '1',
            teamId,
            userId,
            content,
            createdAt: new Date(),
        })),
        getMessages: jest.fn().mockImplementation((teamId, limit) => [
            { id: '1', teamId, content: 'test msg' }
        ]),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            controllers: [ChatController],
            providers: [
                {
                    provide: ChatService,
                    useValue: mockChatService,
                },
            ],
        }).compile();

        controller = module.get<ChatController>(ChatController);
        service = module.get<ChatService>(ChatService);
    });

    it('should be defined', () => {
        expect(controller).toBeDefined();
    });

    describe('sendMessage', () => {
        it('should create a message', async () => {
            const req = { user: { userId: 'user-1' } };
            const teamId = 'team-1';
            const content = 'Hello world';
            const result = await controller.sendMessage(req, teamId, content);

            expect(result.content).toEqual(content);
            expect(result.teamId).toEqual(teamId);
            expect(result.userId).toEqual(req.user.userId);
            expect(service.createMessage).toHaveBeenCalledWith(teamId, 'user-1', content);
        });
    });

    describe('getMessages', () => {
        it('should return messages', async () => {
            const result = await controller.getMessages('team-1', 50);
            expect(result).toHaveLength(1);
            expect(service.getMessages).toHaveBeenCalledWith('team-1', 50);
        });
    });
});
