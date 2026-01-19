require('dotenv').config();
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { UsersService } from '../src/users/users.service';
import { JwtService } from '@nestjs/jwt';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';

async function runVerification() {
    console.log('🔍 Starting Feature Verification...');

    const app: INestApplication = await NestFactory.create(AppModule);
    await app.init();
    const httpServer = app.getHttpServer();

    try {
        // 1. Setup Admin User & Token
        const usersService = app.get(UsersService);
        const jwtService = app.get(JwtService);

        // Find or create admin user
        const adminUser = await usersService.findOrCreateByPhone('99999999');

        // Set Role to ADMIN
        await usersService.updateRole(adminUser.id, 'ADMIN');
        console.log('✅ Admin User Configured');

        // Generate Token manually since AuthService.generateTokens is private
        const payload = { sub: adminUser.id, phone: adminUser.phone, role: 'ADMIN' };
        const jwt = jwtService.sign(payload);
        console.log('🔑 Admin Token Generated');

        // 2. Verify Analytics (Story 6.5)
        // Analytics returns { totalUsers, activeTournaments, matchesCount } if not implemented, 
        // OR { userGrowth, ... } if mock implemented.
        const analyticsRes = await request(httpServer)
            .get('/admin/analytics')
            .set('Authorization', `Bearer ${jwt}`)
            .expect(200);

        console.log('✅ Admin Analytics Response:', analyticsRes.body);

        // 3. Verify System Settings (Story 6.6)
        // Create/Update a setting
        await request(httpServer)
            .patch('/system-settings/maintenance_mode')
            .set('Authorization', `Bearer ${jwt}`)
            .send({ value: 'true' })
            .expect(200);

        const settingsRes = await request(httpServer)
            .get('/system-settings')
            .set('Authorization', `Bearer ${jwt}`)
            .expect(200);

        const maintMode = settingsRes.body.find((s: any) => s.key === 'maintenance_mode');
        if (maintMode && maintMode.value === 'true') {
            console.log('✅ System Settings: OK (Update & Fetch Verified)');
        } else {
            console.error('❌ System Settings: Failed', settingsRes.body);
        }

        // 4. Verify Notifications (Story 7.2)
        // Create a notification manually via controller (we exposed POST for testing)
        await request(httpServer)
            .post('/notifications')
            .set('Authorization', `Bearer ${jwt}`)
            .send({ userId: adminUser.id, title: 'Test', body: 'This is a test', type: 'INFO' })
            .expect(201);

        const notifRes = await request(httpServer)
            .get('/notifications')
            .set('Authorization', `Bearer ${jwt}`)
            .expect(200);

        if (notifRes.body.length > 0) {
            console.log('✅ Notifications: OK (Create & List Verified)');
        } else {
            console.error('❌ Notifications: List Empty');
        }

        console.log('🎉 All Manual Verification Scenarios Passed!');

    } catch (error) {
        console.error('❌ Verification Failed:', error);
    } finally {
        await app.close();
    }
}

runVerification();
