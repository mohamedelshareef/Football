import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from './../src/app.module';
import { TeamsService } from './../src/teams/teams.service';
import { MatchesService } from './../src/matches/matches.service';
import { TournamentsService } from './../src/tournaments/tournaments.service';

describe('Matches Relation E2E', () => {
    let app: INestApplication;
    let authToken: string;
    let tournamentId: string;
    let homeTeamId: string;
    let awayTeamId: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        // 1. Register & Login to get Token
        // 1. Login/Create via Verify (dev mode)
        const phone = `+1${Date.now()}`;

        const loginRes = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone, code: '3588' }) // Magic Code
            .expect(200);

        authToken = loginRes.body.accessToken;

        // 2. Create Tournament (using Service to bypass Admin guard)
        const tournamentsService = app.get<TournamentsService>(TournamentsService);
        // Assuming create method exists or using repository if service not exposed
        // Let's check service signature in a moment, but often strict typing might block.
        // For now try to use what we guess, or just raw repo if possible?
        // Safer to use Service if available.
        // Hack: cast to any if needed to access create.
        const tourny = await tournamentsService.create({
            name: 'Relation Cup',
            startDate: '2026-06-01',
            endDate: '2026-07-01'
        } as any);
        tournamentId = tourny.id;

        // 3. Create Teams
        const teamsService = app.get<TeamsService>(TeamsService);
        // Service create signature: name, tournamentId, captainId, isPublic
        // We need a userId for captain (we have one)
        // We need to decode token or just use a fake UUID if validation isn't strict on FK?
        // Actually we need valid user ID usually.
        // Let's use the profile endpoint to get our ID.
        const profile = await request(app.getHttpServer())
            .get('/users/me')
            .set('Authorization', `Bearer ${authToken}`);
        const userId = profile.body.id;

        const home = await teamsService.create('Home FC', tournamentId, userId, true);
        const away = await teamsService.create('Away United', tournamentId, userId, true);
        homeTeamId = home.id;
        awayTeamId = away.id;
    });

    afterAll(async () => {
        await app.close();
    });

    it('should create a match with team IDs and return team objects', async () => {
        const matchesService = app.get<MatchesService>(MatchesService);

        // Create match passing IDs (logic we added)
        await matchesService.create({
            homeTeam: homeTeamId, // Passing string ID as "homeTeam" to test compatibility
            awayTeam: awayTeamId,
            startTime: new Date(),
            status: 'SCHEDULED',
            tournamentId: tournamentId
        } as any);

        // Verify via API
        return request(app.getHttpServer())
            .get(`/matches?tournamentId=${tournamentId}`)
            .set('Authorization', `Bearer ${authToken}`)
            .expect(200)
            .expect((res) => {
                expect(Array.isArray(res.body)).toBe(true);
                expect(res.body.length).toBeGreaterThan(0);
                const match = res.body[0];
                // Check relations
                expect(match.homeTeam).toBeDefined();
                expect(match.homeTeam.id).toBe(homeTeamId);
                expect(match.homeTeam.name).toBe('Home FC');

                expect(match.awayTeam).toBeDefined();
                expect(match.awayTeam.id).toBe(awayTeamId);
                expect(match.awayTeam.name).toBe('Away United');
            });
    });
});
