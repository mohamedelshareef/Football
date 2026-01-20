import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';

describe('Tournaments & Matches (Full E2E)', () => {
    let app: INestApplication;
    let adminToken: string;
    let userToken: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        const adminLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9000000000', code: '1234' })
            .expect(200);
        adminToken = adminLogin.body.accessToken;

        const userLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9100000001', code: '1234' })
            .expect(200);
        userToken = userLogin.body.accessToken;
    });

    afterAll(async () => {
        await app.close();
    });

    let tournamentId: string;
    let teamAId: string;
    let teamBId: string;
    let matchId: string;

    describe('TournamentsController', () => {
        it('/tournaments (POST) - Create Tournament (Admin)', async () => {
            const res = await request(app.getHttpServer())
                .post('/tournaments')
                .set('Authorization', `Bearer ${adminToken}`)
                .send({
                    name: 'E2E Tournament',
                    startDate: '2026-06-01',
                    endDate: '2026-07-01',
                    isActive: true
                })
                .expect(201);
            tournamentId = res.body.id;
            expect(res.body.name).toBe('E2E Tournament');
        });

        it('/tournaments (GET) - List Tournaments', async () => {
            const res = await request(app.getHttpServer())
                .get('/tournaments')
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            expect(res.body.find(t => t.id === tournamentId)).toBeDefined();
        });
    });

    describe('TeamsController (National)', () => {
        it('/teams (POST) - Create National Team (Admin)', async () => {
            const resA = await request(app.getHttpServer())
                .post('/teams')
                .set('Authorization', `Bearer ${adminToken}`)
                .send({ name: 'Team A (E2E)', tournamentId, isPublic: true })
                .expect(201);
            teamAId = resA.body.id;

            const resB = await request(app.getHttpServer())
                .post('/teams')
                .set('Authorization', `Bearer ${adminToken}`)
                .send({ name: 'Team B (E2E)', tournamentId, isPublic: true })
                .expect(201);
            teamBId = resB.body.id;
        });
    });

    describe('MatchesController', () => {
        it('/matches (POST) - Create Match (Admin)', async () => {
            const res = await request(app.getHttpServer())
                .post('/matches')
                .set('Authorization', `Bearer ${adminToken}`)
                .send({
                    tournamentId,
                    homeTeamId: teamAId,
                    awayTeamId: teamBId,
                    startTime: new Date().toISOString(),
                    status: 'SCHEDULED'
                })
                .expect(201);
            matchId = res.body.id;
        });

        it('/matches (GET) - List Matches', async () => {
            const res = await request(app.getHttpServer())
                .get(`/matches?tournamentId=${tournamentId}`)
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            expect(res.body.length).toBeGreaterThan(0);
        });

        it('/matches/:id/result (PATCH) - Update Result (Admin)', async () => {
            await request(app.getHttpServer())
                .patch(`/matches/${matchId}/result`)
                .set('Authorization', `Bearer ${adminToken}`)
                .send({ homeScore: 2, awayScore: 1, status: 'FINISHED' })
                .expect(200);
        });
    });
});
