import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { AppModule } from './../src/app.module';

describe('Feature E2E Tests', () => {
  let app: INestApplication;
  let jwtToken: string;
  let userId: string;
  let publicTeamCode: string;
  let ticketId: string;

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

  it('should register/login via verify', async () => {
    const phone = `+1999999${Math.floor(Math.random() * 10000)}`;
    return request(app.getHttpServer())
      .post('/auth/verify')
      .send({ phone, code: '3588' })
      .expect(200)
      .then((res) => {
        expect(res.body.accessToken).toBeDefined();
      });
  });

  it('should flow user login', async () => {
    const uniquePhone = `+1555${Math.floor(Math.random() * 1000000)}`;

    // Login/Create
    const res = await request(app.getHttpServer())
      .post('/auth/verify')
      .send({ phone: uniquePhone, code: '3588' })
      .expect(200);

    expect(res.body.accessToken).toBeDefined();
  });
});
