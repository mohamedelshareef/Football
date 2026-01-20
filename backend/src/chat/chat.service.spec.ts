import { Test, TestingModule } from '@nestjs/testing';
import { ChatService } from './chat.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { ChatMessage } from './entities/chat_message.entity';

describe('ChatService', () => {
    let service: ChatService;
    let repo: any;

    const mockRepository = {
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((msg) => Promise.resolve({ id: '1', ...msg })),
        find: jest.fn().mockResolvedValue([{ id: '1', content: 'hello' }]),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                ChatService,
                {
                    provide: getRepositoryToken(ChatMessage),
                    useValue: mockRepository,
                },
            ],
        }).compile();

        service = module.get<ChatService>(ChatService);
        repo = module.get(getRepositoryToken(ChatMessage));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('createMessage', () => {
        it('should create and save a message', async () => {
            const result = await service.createMessage('team-1', 'user-1', 'hello');
            expect(repo.create).toHaveBeenCalledWith({
                teamId: 'team-1',
                userId: 'user-1',
                content: 'hello',
            });
            expect(repo.save).toHaveBeenCalled();
            expect(result.content).toBe('hello');
        });
    });

    describe('getMessages', () => {
        it('should find messages with limit and relation', async () => {
            const result = await service.getMessages('team-1', 20);
            expect(repo.find).toHaveBeenCalledWith({
                where: { teamId: 'team-1' },
                order: { createdAt: 'DESC' },
                take: 20,
                relations: ['user'],
            });
            expect(result).toHaveLength(1);
        });
    });
});
