import { Test, TestingModule } from '@nestjs/testing';
import { TeamsService } from './teams.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Team } from './entities/team.entity';
import { TeamMember, TeamRole } from './entities/team-member.entity';
import { NotFoundException, BadRequestException } from '@nestjs/common';

describe('TeamsService', () => {
    let service: TeamsService;
    let teamRepo: any;
    let memberRepo: any;

    const mockTeamRepo = {
        findOne: jest.fn(),
        create: jest.fn().mockImplementation((dto) => dto),
        save: jest.fn().mockImplementation((t) => Promise.resolve({ id: '1', ...t })),
        find: jest.fn().mockResolvedValue([]),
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
                TeamsService,
                {
                    provide: getRepositoryToken(Team),
                    useValue: mockTeamRepo,
                },
                {
                    provide: getRepositoryToken(TeamMember),
                    useValue: mockMemberRepo,
                },
            ],
        }).compile();

        service = module.get<TeamsService>(TeamsService);
        teamRepo = module.get(getRepositoryToken(Team));
        memberRepo = module.get(getRepositoryToken(TeamMember));
    });

    it('should be defined', () => {
        expect(service).toBeDefined();
    });

    describe('create', () => {
        it('should create team and add captain', async () => {
            mockTeamRepo.findOne.mockResolvedValueOnce(null); // Code is unique
            const result = await service.create('T1', 'tourn1', 'u1');
            expect(result.name).toBe('T1');
            expect(memberRepo.save).toHaveBeenCalledWith(expect.objectContaining({ userId: 'u1', role: TeamRole.CAPTAIN }));
        });
    });

    describe('join', () => {
        it('should join team', async () => {
            mockTeamRepo.findOne.mockResolvedValueOnce({ id: '1', tournamentId: 'tourn1' });
            mockMemberRepo.findOne.mockResolvedValueOnce(null); // Not already member

            const result = await service.join('code', 'u1');
            expect(result.id).toBe('1');
            expect(memberRepo.save).toHaveBeenCalledWith(expect.objectContaining({ role: TeamRole.MEMBER }));
        });

        it('should throw if team full', async () => {
            mockTeamRepo.findOne.mockResolvedValueOnce({ id: '1' });
            mockMemberRepo.findOne.mockResolvedValueOnce(null);
            mockMemberRepo.count.mockResolvedValueOnce(5);

            await expect(service.join('code', 'u1')).rejects.toThrow(BadRequestException);
        });
    });
});
