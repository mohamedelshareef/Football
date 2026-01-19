import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';
import { DataSource } from 'typeorm';

describe('Recurring User Flow (E2E)', () => {
    let app: INestApplication;
    let authToken: string;
    let userId: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        // 1. Login as a known recurring user (from datafeed)
        // We'll use the 'Alpha Squad' captain: 910000001
        const loginResponse = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '910000001', code: '1234' }); // Assuming 1234 is the mock/magic OTP working in dev/test

        if (loginResponse.status !== 200) {
            // Fallback: If 1234 doesn't work, try to get OTP first (Simulating full flow if needed, but Verify usually works with magic code in dev)
            // Or check if user exists.
            console.error('Login failed:', loginResponse.body);
        }

        authToken = loginResponse.body.accessToken;
        // userId is not returned, but token is sufficient for following calls
    });

    afterAll(async () => {
        // Cleanup prediction to avoid unique constraint issues on re-runs if necessary
        // But for E2E we usually let DB persistence handle it or reuse seeded data
        await app.close();
    });

    it('/squads/me (GET) - Should return active squad for recurring user', async () => {
        // This endpoint determines if the frontend shows "Join Team" or "Lobby/Matches"
        const response = await request(app.getHttpServer())
            .get('/squads/me')
            .set('Authorization', `Bearer ${authToken}`)
            .expect(200);

        expect(Array.isArray(response.body)).toBe(true);
        expect(response.body.length).toBeGreaterThan(0);
        expect(response.body[0]).toHaveProperty('name');
        expect(response.body[0]).toHaveProperty('code');
        // Confirm it's Alpha Squad
        expect(response.body[0].name).toContain('Alpha');
    });

    it('/matches (GET) - Should return matches for tournament to predict', async () => {
        // Assuming we get the tournament ID from the squad or know it. 
        // Alpha Squad is in Euro 2024 (First tournament created).
        // Let's first fetch tournaments to get the ID.
        const tourneyResponse = await request(app.getHttpServer())
            .get('/tournaments')
            .expect(200);

        const euroTourney = tourneyResponse.body.find(t => t.name === 'Euro 2024');
        expect(euroTourney).toBeDefined();

        const matchesResponse = await request(app.getHttpServer())
            .get(`/matches?tournamentId=${euroTourney.id}`)
            .set('Authorization', `Bearer ${authToken}`)
            .expect(200);

        expect(Array.isArray(matchesResponse.body)).toBe(true);
        expect(matchesResponse.body.length).toBeGreaterThan(0);
        // Validate structure
        expect(matchesResponse.body[0]).toHaveProperty('homeTeam');
        expect(matchesResponse.body[0]).toHaveProperty('awayTeam');
    });
});
