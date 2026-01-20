import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';

describe('Social & Notifications (Full E2E)', () => {
    let app: INestApplication;
    let userToken: string;
    let squadId: string;

    beforeAll(async () => {
        const moduleFixture: TestingModule = await Test.createTestingModule({
            imports: [AppModule],
        }).compile();

        app = moduleFixture.createNestApplication();
        await app.init();

        const userLogin = await request(app.getHttpServer())
            .post('/auth/verify')
            .send({ phone: '9100000001', code: '1234' });
        userToken = userLogin.body.accessToken;

        // Fetch squad for chat test
        const squads = await request(app.getHttpServer()).get('/squads/me').set('Authorization', `Bearer ${userToken}`);
        if (squads.body.length > 0) squadId = squads.body[0].id;
    });

    afterAll(async () => {
        await app.close();
    });

    describe('ChatController', () => {
        it('/chats/:teamId/messages (POST) - Send Message', async () => {
            if (!squadId) return;
            await request(app.getHttpServer())
                .post(`/chats/${squadId}/messages`)
                .set('Authorization', `Bearer ${userToken}`)
                .send({ content: 'Hello E2E Squad!' })
                .expect(201);
        });

        it('/chats/:teamId/messages (GET) - Get Messages', async () => {
            if (!squadId) return;
            const res = await request(app.getHttpServer())
                .get(`/chats/${squadId}/messages`)
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            expect(res.body.some(m => m.content === 'Hello E2E Squad!')).toBe(true);
        });
    });

    describe('NotificationsController', () => {
        it('/notifications (GET) - List Notifications', async () => {
            const res = await request(app.getHttpServer())
                .get('/notifications')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
        });
        // Assuming seed might create notifications or we trigger one. 
        // We can just verify the empty list or existing ones.
    });

    describe('SupportController', () => {
        it('/support (POST) - Create Ticket', async () => {
            await request(app.getHttpServer())
                .post('/support')
                .set('Authorization', `Bearer ${userToken}`)
                .send({ subject: 'E2E Issue', message: 'Help me!' })
                .expect(201);
        });

        it('/support/me (GET) - List My Tickets', async () => {
            const res = await request(app.getHttpServer())
                .get('/support/me')
                .set('Authorization', `Bearer ${userToken}`)
                .expect(200);
            expect(Array.isArray(res.body)).toBe(true);
            expect(res.body.length).toBeGreaterThan(0);
            expect(res.body[0].subject).toBe('E2E Issue');
        });
    });
});
