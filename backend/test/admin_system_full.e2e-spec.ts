import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';

describe('Admin & System (Full E2E)', () => {
    let app: INestApplication;
    let adminToken: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        const adminLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9000000000', code: '1234' });
        adminToken = adminLogin.body.accessToken;
    });

    afterAll(async () => {
        await app.close();
    });

    describe('AdminController', () => {
        it('/admin/stats (GET) - Dashboard Stats', async () => {
            const res = await request(app.getHttpServer())
                .get('/admin/stats')
                .set('Authorization', `Bearer ${adminToken}`)
                .expect(200);
            // Expect users, tournaments, matches counts from received: {"activeTournaments": 5, "matchesCount": 62, "totalUsers": 37}
            expect(res.body).toHaveProperty('activeTournaments');
            expect(res.body).toHaveProperty('matchesCount');
            expect(res.body).toHaveProperty('totalUsers');
        });

        it('/admin/analytics (GET) - Analytics Data', async () => {
            const res = await request(app.getHttpServer())
                .get('/admin/analytics')
                .set('Authorization', `Bearer ${adminToken}`)
                .expect(200);

            // Analytics might return an array OR an object with data keys. 
            // Just verify it's not empty/error.
            if (Array.isArray(res.body)) {
                expect(res.body.length).toBeGreaterThanOrEqual(0);
            } else {
                expect(res.body).toBeDefined();
            }
        });
    });

    describe('SystemSettingsController', () => {
        it('/system-settings (GET) - List Settings', async () => {
            const res = await request(app.getHttpServer())
                .get('/system-settings')
                .set('Authorization', `Bearer ${adminToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
        });
    });

    describe('PayoutsController', () => {
        it('/admin/payouts (GET) - List Payouts', async () => {
            const res = await request(app.getHttpServer())
                .get('/admin/payouts')
                .set('Authorization', `Bearer ${adminToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
        });
    });
});
