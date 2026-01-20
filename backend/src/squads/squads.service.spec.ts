import { Test, TestingModule } from '@nestjs/testing';
import { SquadsService } from './squads.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Squad } from './entities/squad.entity';
import { SquadMember } from './entities/squad-member.entity';

describe('SquadsService', () => {
    let service: SquadsService;
    let squadRepo: any;
    let memberRepo: any;

    const mockSquadRepo = {
        findOne: jest.fn(),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((s) => Promise.resolve({ id: '1', ...s })),
    };

    const mockMemberRepo = {
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockResolvedValue({}),
        findOne: jest.fn(),
        count: jest.fn().mockResolvedValue(0),
        find: jest.fn().mockResolvedValue([]),
    };

    beforeEach(async () => {
        const module: TestingModule = await Test.createTestingModule({
            providers: [
                SquadsService,
                {
                    provide: getRepositoryToken(Squad),
                    useValue: mockSquadRepo,
                },
                {
                    provide: getRepositoryToken(SquadMember),
                    useValue: mockMemberRepo,
                },
            ],
        }).compile();

        service = module.get<SquadsService>(SquadsService);
        squadRepo = module.get(getRepositoryToken(Squad));
        memberRepo = module.get(getRepositoryToken(SquadMember));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should create squad', async () => {
            const result = await service.create('Squad1', 't1', 'u1');
            expect(result.name).toBe('Squad1');
            expect(squadRepo.save).toHaveBeenCalled();
            expect(memberRepo.save).toHaveBeenCalled(); // Captain added
        });

        it('should throw if name taken', async () => {
            mockSquadRepo.findOne.mockResolvedValueOnce({});
            await expect(service.create('Squad1', 't1', 'u1')).rejects.toThrow();
        });
    });

    describe('join', () => {
        it('should join squad', async () => {
            mockSquadRepo.findOne.mockResolvedValueOnce({ id: '1' }); // Squad found
            mockMemberRepo.findOne.mockResolvedValueOnce(null); // Not a member

            const result = await service.join('123', 'u1');
            expect(result.id).toBe('1');
            expect(memberRepo.save).toHaveBeenCalled();
        });
    });
});
