import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';

describe('Squads, Predictions & Leaderboards (Full E2E)', () => {
    let app: INestApplication;
    let userToken: string;
    let userId: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        // Use a fresh user to avoid conflicts? Or seed a specific one?
        // Let's use Captain Alpha (9100000001) again for consistency
        const userLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9100000001', code: '1234' });
        userToken = userLogin.body.accessToken;

        // Get ID
        const me = await request(app.getHttpServer())
            .get('/users/me')
            .set('Authorization', `Bearer ${userToken}`);
        userId = me.body.id;
    });

    afterAll(async () => {
        await app.close();
    });

    let squadId: string;

    describe('SquadsController', () => {
        it('/squads/me (GET) - Get My Squad', async () => {
            const res = await request(app.getHttpServer())
                .get('/squads/me')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            if (res.body.length > 0) {
                squadId = res.body[0].id;
                expect(res.body[0].name).toBeDefined();
            }
        });

        it('/squads/:id (GET) - Get Squad Details', async () => {
            if (!squadId) return; // Skip if no squad
            const res = await request(app.getHttpServer())
                .get(`/squads/${squadId}`)
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(res.body.id).toBe(squadId);
            expect(res.body.members).toBeDefined();
        });
    });

    describe('PredictionsController', () => {
        // Needs a match ID. Let's find one.
        let matchId: string;

        beforeAll(async () => {
            // 1. Get My Squad to find Tournament ID
            const squads = await request(app.getHttpServer())
                .get('/squads/me')
                .set('Authorization', `Bearer ${userToken}`);

            if (squads.body.length > 0) {
                const tournamentId = squads.body[0].tournamentId;
                // 2. Get Matches for this Tournament
                const matches = await request(app.getHttpServer())
                    .get(`/matches?tournamentId=${tournamentId}`)
                    .set('Authorization', `Bearer ${userToken}`);

                if (matches.body.length > 0) {
                    // Try to find a SCHEDULED match preferably
                    const scheduled = matches.body.find(m => m.status === 'SCHEDULED');
                    matchId = scheduled ? scheduled.id : matches.body[0].id;
                }
            }
        });

        it('/predictions (POST) - Make Prediction', async () => {
            if (!matchId) { console.log('No matches found for prediction test'); return; }

            await request(app.getHttpServer())
                .post('/predictions')
                .set('Authorization', `Bearer ${userToken}`)
                .send({
                    matchId,
                    homeScore: 1,
                    awayScore: 0,
                    isJoker: false
                })
                // Expect 201 or 200 depending on update logic (usually 201 created or 200 updated)
                .expect(res => {
                    if (res.status !== 200 && res.status !== 201) throw new Error(`Status ${res.status}`);
                });
        });

        it('/predictions/me (GET) - Get My Predictions', async () => {
            const res = await request(app.getHttpServer())
                .get('/predictions/me')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
        });
    });

    describe('LeaderboardController', () => {
        it('/leaderboards/users (GET) - Global Leaderboard', async () => {
            const res = await request(app.getHttpServer())
                .get('/leaderboards/users')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            // Expect at least one user (seeded)
            expect(res.body.length).toBeGreaterThan(0);
            expect(res.body[0]).toHaveProperty('totalPoints');
        });
    });
});
