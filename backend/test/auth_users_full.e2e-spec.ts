import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';

describe('Auth & Users (Full E2E)', () => {
    let app: INestApplication;
    let userToken: string;
    let adminToken: string;
    let userId: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        // 1. Admin Login (Seeded: 9000000000)
        const adminLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9000000000', code: '1234' })
            .expect(200);
        adminToken = adminLogin.body.accessToken;

        // 2. User Login (Seeded: 9100000001)
        const userLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9100000001', code: '1234' })
            .expect(200);
        userToken = userLogin.body.accessToken;

        // Fetch user ID
        const userProfile = await request(app.getHttpServer())
            .get('/users/me')
            .set('Authorization', `Bearer ${userToken}`)
            .expect(200);
        userId = userProfile.body.id;
    });

    afterAll(async () => {
        await app.close();
    });

    describe('AuthController', () => {
        it('/auth/otp (POST) - Request OTP', async () => {
            return request(app.getHttpServer())
                .post('/auth/otp')
                .send({ phone: '9999999999' })
                .expect(200)
                .expect({ message: 'OTP sent' });
        });

        it('/auth/verify (POST) - Verify OTP (Magic Code)', async () => {
            const res = await request(app.getHttpServer())
                .post('/auth/verify')
                .send({ phone: '9999999999', code: '1234' })
                .expect(200);
            expect(res.body).toHaveProperty('accessToken');
        });
    });

    describe('UsersController', () => {
        it('/users/me (GET) - Get Own Profile', async () => {
            const res = await request(app.getHttpServer())
                .get('/users/me')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(res.body.id).toBe(userId);
        });

        it('/users/me (PATCH) - Update Profile', async () => {
            const newName = 'Updated Name E2E';
            const res = await request(app.getHttpServer())
                .patch('/users/me')
                .set('Authorization', `Bearer ${userToken}`)
                .send({ displayName: newName })
                .expect(200);
            expect(res.body.displayName).toBe(newName);
        });

        it('/users (GET) - List Users (Authenticated)', async () => {
            const res = await request(app.getHttpServer())
                .get('/users')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            expect(res.body.length).toBeGreaterThan(10);
        });

        // Admin Only
        it('/users/:id/role (PATCH) - Promote to Admin (Admin Only)', async () => {
            // Promote self (just to test access, logically weird but functional permisison wise)
            // Or find another user.
            await request(app.getHttpServer())
                .patch(`/users/${userId}/role`) // Try to promote self
                .set('Authorization', `Bearer ${adminToken}`)
                .send({ role: 'ADMIN' })
                .expect(200);
        });

        it('/users/:id/role (PATCH) - Forbidden for Normal User', async () => {
            await request(app.getHttpServer())
                .patch(`/users/${userId}/role`)
                .set('Authorization', `Bearer ${userToken}`)
                .send({ role: 'ADMIN' })
                .expect(403);
        });
    });
});
