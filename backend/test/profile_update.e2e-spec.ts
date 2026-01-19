import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from './../src/app.module';

describe('Profile E2E', () => {
    let app: INestApplication;
    let authToken: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        // 1. Login/Create
        const phone = `+1${Date.now()}`;

        const loginRes = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone, code: '3588' }) // Magic Code
            .expect(200);

        authToken = loginRes.body.accessToken;
    });

    afterAll(async () => {
        await app.close();
    });

    it('should update profile with display name and avatar', async () => {
        const newName = 'Champion User';
        const newAvatar = 'assets/images/avatars/elite.png';

        return request(app.getHttpServer())
            .patch('/users/me')
            .set('Authorization', `Bearer ${authToken}`)
            .send({
                displayName: newName,
                avatarUrl: newAvatar
            })
            .expect(200)
            .expect((res) => {
                expect(res.body.displayName).toBe(newName);
                expect(res.body.avatarUrl).toBe(newAvatar);
            });
    });
});
