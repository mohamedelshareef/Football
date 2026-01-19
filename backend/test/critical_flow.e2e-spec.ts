require('dotenv').config();
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from './../src/app.module';

describe('Critical Flow E2E', () => {
    let app: INestApplication;
    let authToken: string;
    const testPhone = `+1999${Math.floor(100000 + Math.random() * 900000)}`;
    const testName = 'E2E_Test_User';

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();
    });

    afterAll(async () => {
        await app.close();
    });

    it('1. Should Login/Register via Verify (Magic Code)', async () => {
        return request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: testPhone, code: '3588' }) // Magic Code for dev
            .expect(200)
            .expect((res) => {
                expect(res.body.accessToken).toBeDefined();
                authToken = res.body.accessToken;
            });
    });

    it('2. Should Request OTP (Mock - Optional Check)', async () => {
        return request(app.getHttpServer())
            .post('/auth/otp')
            .send({ phone: testPhone })
            .expect(200);
    });

    // Step 3 merged into Step 1 or can be skipped as we already have token.
    // Let's keep a profile check immediately after.

    it('3. Should Update Profile (Set Name)', async () => {
        return request(app.getHttpServer())
            .patch('/users/me')
            .set('Authorization', `Bearer ${authToken}`)
            .send({ displayName: testName, avatarUrl: 'assets/default.png' })
            .expect(200)
            .expect((res) => {
                expect(res.body.displayName).toBe(testName);
            });
    });

    it('4. Should Get User Profile (Protected)', async () => {
        return request(app.getHttpServer())
            .get('/users/me')
            .set('Authorization', `Bearer ${authToken}`)
            .expect(200)
            .expect((res) => {
                expect(res.body.phone).toBe(testPhone);
                expect(res.body.displayName).toBe(testName);
            });
    });
});
